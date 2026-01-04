require "securerandom"

class UserRegistrationService
  def initialize(params)
    @params = params
  end

  def call
    user = User.create!(
      username: @params[:username],
      email: @params[:email],
      password: @params[:password],
      name: @params[:username]
    )

    oauth_client = OauthClient.create!(
      user: user,
      name: @params[:client_name] || "Default Client"
    )

    {
      user: user,
      client_id: oauth_client.client_id,
      client_secret: oauth_client.client_secret,
      client_name: oauth_client.name
    }
  end
end
