# frozen_string_literal: true

module Api
  module V1
    class LetterNotesController < BaseController
      before_action :authenticate_user!

      def update
        @letter = unwrap!(
          ::Letters::UpdateNoteService.call(
            id_or_signed_id: params[:letter_id],
            current_user_email: current_user_email,
            note: note_param
          )
        )
        render "api/v1/letters/show", status: :ok
      end

      private

      def note_param
        if params[:letter].is_a?(ActionController::Parameters)
          params[:letter][:note_from_today] || params[:letter][:noteFromToday]
        else
          params[:note_from_today] || params[:noteFromToday] || params[:note]
        end
      end
    end
  end
end
