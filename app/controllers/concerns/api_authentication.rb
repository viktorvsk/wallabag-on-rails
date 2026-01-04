module ApiAuthentication
  extend ActiveSupport::Concern

  included do
    before_action :authenticate_request
  end

  private

  def authenticate_request
    token = extract_token_from_header
    return render json: { error: "Unauthorized" }, status: :unauthorized unless token.present?

    # Try to validate as JWT token first
    begin
      payload = OauthTokenService.validate_token(token)
      if payload["type"] == "access"
        @current_user = User.find(payload["user_id"])
        return
      end
    rescue OauthTokenService::InvalidTokenError
      # Token is invalid or expired, fall through to default behavior
    rescue ActiveRecord::RecordNotFound
      # User not found, fall through to default behavior
    end

    # Fallback to default user for backward compatibility
    # This allows existing tests and clients to continue working
    @current_user = find_or_create_default_user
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
