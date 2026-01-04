require "json"

module Api
  class AnnotationsController < BaseController
    def index
      entry = current_user.entries.find(params[:entry])
      annotations = entry.annotations
      render json: annotations.map { |annotation| AnnotationService.serialize(annotation) }
    end

    def create
      entry = current_user.entries.find(params[:entry])
      annotation_data = request.content_type == "application/json" ? JSON.parse(request.body.read) : params
      request.body.rewind if request.body.respond_to?(:rewind)

      annotation = AnnotationService.create_for_entry(entry, annotation_data)
      render json: AnnotationService.serialize(annotation)
    end

    def update
      annotation = Annotation.find(params[:annotation])
      annotation_data = params.to_unsafe_h
      AnnotationService.update(annotation, annotation_data)
      render json: AnnotationService.serialize(annotation)
    end

    def destroy
      annotation = Annotation.find(params[:annotation])
      annotation.destroy
      render json: { success: true }
    end
  end
end
