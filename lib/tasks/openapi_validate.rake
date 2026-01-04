namespace :openapi do
  desc "Generate OpenAPI spec and validate against wallabag.openapi.json"
  task validate: :environment do
    require "json"
    require "fileutils"

    puts "Generating OpenAPI spec..."
    Rake::Task["rswag:specs:swaggerize"].invoke

    generated_path = Rails.root.join("swagger/v1/swagger.json")
    reference_path = Rails.root.join("wallabag.openapi.json")

    unless File.exist?(generated_path)
      puts "ERROR: Generated spec not found at #{generated_path}"
      exit 1
    end

    unless File.exist?(reference_path)
      puts "ERROR: Reference spec not found at #{reference_path}"
      exit 1
    end

    generated = JSON.parse(File.read(generated_path))
    reference = JSON.parse(File.read(reference_path))

    puts "\nValidating OpenAPI spec..."

    errors = []

    if generated["openapi"] != reference["openapi"]
      errors << "OpenAPI version mismatch: #{generated['openapi']} != #{reference['openapi']}"
    end

    if generated["info"]["title"] != reference["info"]["title"]
      errors << "Title mismatch: #{generated['info']['title']} != #{reference['info']['title']}"
    end

    reference_paths = reference["paths"].keys.sort
    generated_paths = generated["paths"].keys.sort

    missing_paths = reference_paths - generated_paths
    extra_paths = generated_paths - reference_paths

    if missing_paths.any?
      errors << "Missing paths: #{missing_paths.join(', ')}"
    end

    if extra_paths.any?
      errors << "Extra paths: #{extra_paths.join(', ')}"
    end

    reference_paths.each do |path|
      next unless generated["paths"][path]

      ref_methods = reference["paths"][path].keys.sort
      gen_methods = generated["paths"][path].keys.sort

      missing_methods = ref_methods - gen_methods
      if missing_methods.any?
        errors << "Path #{path}: Missing methods #{missing_methods.join(', ')}"
      end
    end

    if errors.any?
      puts "\nVALIDATION ERRORS:"
      errors.each { |error| puts "  - #{error}" }
      puts "\nSpecs do not match!"
      exit 1
    else
      puts "\n✓ OpenAPI spec matches reference!"
      puts "  - OpenAPI version: #{generated['openapi']}"
      puts "  - Paths: #{generated_paths.length}"
      puts "  - All paths and methods match"
    end
  end

  desc "Generate OpenAPI spec"
  task generate: :environment do
    Rake::Task["rswag:specs:swaggerize"].invoke
    puts "OpenAPI spec generated at swagger/v1/swagger.json"
  end
end
