module ApiHelpers
  def auth_headers
    { "Authorization" => "Bearer test-token" }
  end

  def json_response
    JSON.parse(response.body)
  end
end

RSpec.configure do |config|
  config.include ApiHelpers, type: :request
end
