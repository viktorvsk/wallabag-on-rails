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

    client_id = SecureRandom.hex(16)
    client_secret = SecureRandom.hex(32)

    {
      user: user,
      client_id: client_id,
      client_secret: client_secret,
      client_name: @params[:client_name] || "Default Client"
    }
  end
end
