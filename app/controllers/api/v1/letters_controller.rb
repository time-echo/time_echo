# frozen_string_literal: true

module Api
  module V1
    class LettersController < BaseController
      before_action :authenticate_user!, only: [ :index, :show, :update, :destroy, :open ]

      def index
        requested_status = params[:archived] == "true" ? "archived" : params[:status]
        scope = ::UserTimelineQuery.call(current_user_email, status: requested_status, box: params[:box])
        scope = scope.includes(:emotional_snapshot, :predictions, :special_date, :question_answers, stamp: :stamp_category)
        @letters = paginate(scope)

        ::Analytics::TrackEventService.call("dashboard_viewed", { email: current_user_email })
      end

      def show
        @letter = unwrap!(
          ::Letters::AccessService.call(params[:id], current_user_email, include_archived: true)
        )
      end

      def create
        @letter = unwrap!(
          ::Letters::CreateService.call(
            params: letter_params,
            current_user_email: current_user_email
          )
        )
        render :show, status: :created
      end

      def update
        @letter = Letter.find_signed(params[:id].to_s) || Letter.find_by(id: params[:id])
        policy = LetterPolicy.new(current_user_email, @letter)
        unless @letter && policy.show?
          raise Api::NotFoundError, I18n.t("flash.private_or_inaccessible", default: "Resource not found")
        end

        unless policy.update_note?
          raise Api::ForbiddenError, I18n.t("flash.unauthorized_action", default: "You are not authorized to perform this action")
        end

        if @letter.pending? || @letter.queued?
          raise Api::BusinessRuleError.new("Note cannot be added before the letter is delivered", code: "validation_failed")
        end

        @letter.update!(note: note_param.to_s.strip.presence)
        render :show, status: :ok
      end

      def open
        @letter = unwrap!(
          ::Letters::OpenService.call(params[:id], current_user_email)
        )
        render :show, status: :ok
      end

      def destroy
        unwrap!(::Letters::DestroyService.call(params[:id], current_user_email))
        render_no_content
      end

      private

      def note_param
        if params[:letter].is_a?(ActionController::Parameters)
          params[:letter][:note]
        else
          params[:note]
        end
      end

      def letter_params
        raw = params[:letter].present? ? params.require(:letter) : params
        raw.permit(
          :title, :email, :content, :deliver_at, :scheduled_at, :timezone, :language,
          :recipient_email, :recipient_name, :sender_name,
          :recipientEmail, :recipientName, :senderName,
          :stamp_slug, :stamp_id, :stampId,
          :special_date_slug, :specialDateSlug,
          :happiness_level, :anxiety_level, :motivation_level,
          :prediction_city, :prediction_salary, :prediction_relationship,
          :prediction_career, :prediction_achievement, :prediction_happiness,
          emotional_snapshot_attributes: [ :happiness_level, :anxiety_level, :motivation_level ],
          predictions_attributes: [ :category, :prediction ],
          question_answers_attributes: [ :question_slug, :questionSlug, :value, { value: [] } ]
        )
      end
    end
  end
end
