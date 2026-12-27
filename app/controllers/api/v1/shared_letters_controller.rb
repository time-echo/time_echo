# frozen_string_literal: true

module Api
  module V1
    class SharedLettersController < BaseController
      def show
        @letter = unwrap!(::Letters::SharedAccessService.call(params[:token]))
      end

      def open
        @letter = unwrap!(::Letters::OpenSharedService.call(params[:token]))
        render :show, status: :ok
      end
    end
  end
end
