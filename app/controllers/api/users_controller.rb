require "json"

module Api
  class UsersController < BaseController
    def show
      render json: {
        id: current_user.id,
        username: current_user.username,
        email: current_user.email,
        name: current_user.name,
        created_at: current_user.created_at.iso8601,
        updated_at: current_user.updated_at.iso8601
      }
    end

    def create
      allowed_registration = Rails.application.config.respond_to?(:allow_registration) ? Rails.application.config.allow_registration != false : true

      unless allowed_registration
        return render json: { error: "Registration is not allowed" }, status: :forbidden
      end

      params.expect(:username, :password, :email)
      result = UserRegistrationService.new(params).call

      render json: {
        id: result[:user].id,
        username: result[:user].username,
        email: result[:user].email,
        name: result[:user].name,
        created_at: result[:user].created_at.iso8601,
        updated_at: result[:user].updated_at.iso8601,
        default_client: {
          client_id: result[:client_id],
          client_secret: result[:client_secret],
          name: result[:client_name]
        }
      }, status: :created
    end
  end
end
