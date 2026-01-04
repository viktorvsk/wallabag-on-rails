# frozen_string_literal: true

require 'rails_helper'

RSpec.configure do |config|
  # Specify a root folder where Swagger JSON files are generated
  # NOTE: If you're using the rswag-api to serve API descriptions, you'll need
  # to ensure that it's configured to serve Swagger from the same folder
  config.openapi_root = Rails.root.join('swagger').to_s

  # Define one or more Swagger documents and provide global metadata for each one
  # When you run the 'rswag:specs:swaggerize' rake task, the complete Swagger will
  # be generated at the provided relative path under openapi_root
  # By default, the operations defined in spec files are added to the first
  # document below. You can override this behavior by adding a openapi_spec tag to the
  # the root example_group in your specs, e.g. describe '...', openapi_spec: 'v2/swagger.json'
  config.openapi_specs = {
    'v1/swagger.json' => {
      openapi: '3.0.0',
      info: {
        title: 'wallabag API documentation',
        description: 'This is the API documentation of wallabag',
        version: '2.x'
      },
      paths: {},
      components: {
        securitySchemes: {
          Bearer: {
          type: 'apiKey',
          description: 'Value: Bearer {jwt}',
          name: 'Authorization',
          in: 'header'
          }
        }
      },
      security: [
        {
          Bearer: []
        }
      ],
      tags: [
        { name: 'Annotations', description: 'Annotations' },
        { name: 'Config', description: 'Config' },
        { name: 'Entries', description: 'Entries' },
        { name: 'Search', description: 'Search' },
        { name: 'Tags', description: 'Tags' },
        { name: 'TaggingRule', description: 'TaggingRule' },
        { name: 'User', description: 'User' },
        { name: 'Information', description: 'Information' }
      ]
    }
  }

  config.openapi_format = :json
end
