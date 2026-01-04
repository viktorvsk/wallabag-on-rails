module Api
  class InformationController < BaseController
    skip_before_action :authenticate_request, only: [ :version, :info ]

    def version
      render plain: "2.x"
    end

    def info
      allowed_registration = Rails.application.config.respond_to?(:allow_registration) ? Rails.application.config.allow_registration != false : true
      render json: {
        appname: "wallabag",
        version: "2.x",
        allowed_registration: allowed_registration
      }
    end
  end
end
