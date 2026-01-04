module ApiAuthentication
  extend ActiveSupport::Concern

  included do
    before_action :authenticate_request
  end

  private

  def authenticate_request
    token = extract_token_from_header
    return if token.present?

    render json: { error: "Unauthorized" }, status: :unauthorized
  end

  def extract_token_from_header
    auth_header = request.headers["Authorization"]
    return nil unless auth_header

    auth_header.gsub(/^Bearer /, "")
  end

  def current_user
    @current_user ||= find_or_create_default_user
  end

  def find_or_create_default_user
    User.first || User.create!(
      username: "default",
      email: "default@example.com",
      password: "password",
      name: "Default User"
    )
  end
end
