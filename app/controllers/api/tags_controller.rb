module Api
  class TagsController < BaseController
    def index
      tags = Tag.all.order(:label)
      render json: tags.map { |tag| { id: tag.id, label: tag.label, slug: tag.label.parameterize } }
    end

    def destroy
      tag = Tag.find(params[:id])
      tag.destroy
      render json: { success: true }
    end

    def delete_by_label
      label = params[:tag]
      tag = Tag.find_by!(label: label)
      tag.destroy
      render json: { success: true }
    end

    def delete_by_labels
      labels = params[:tags].split(",").map(&:strip)
      tags = Tag.where(label: labels)
      tags.destroy_all
      render json: { success: true }
    end
  end
end
