require "json"

module Api
  class EntriesController < BaseController
    def index
      entries = EntryFilterService.new(current_user.entries, params).call

      page = params[:page]&.to_i || 1
      per_page = params[:perPage]&.to_i || 30
      total = entries.count
      entries = entries.offset((page - 1) * per_page).limit(per_page)

      detail = params[:detail] || "full"
      include_content = detail == "full"

      pages = per_page > 0 ? (total.to_f / per_page).ceil : 1
      render json: {
        page: page,
        limit: per_page,
        total: total,
        pages: pages,
        _embedded: {
          items: entries.map { |entry| EntrySerializerService.serialize(entry, include_content) }
        }
      }
    end

    def show
      entry = current_user.entries.find(params[:id])
      render json: EntrySerializerService.serialize(entry, true)
    end

    def create
      params.expect(:url)
      entry = EntryCreationService.new(current_user, params).call
      render json: EntrySerializerService.serialize(entry, true), status: :created
    end

    def update
      entry = current_user.entries.find(params[:id])
      EntryUpdateService.new(entry, params).call
      render json: EntrySerializerService.serialize(entry, true)
    end

    def destroy
      entry = current_user.entries.find(params[:id])
      expect_param = params[:expect] || "entry"

      if expect_param == "id"
        entry_id = entry.id
        entry.destroy
        render json: { id: entry_id }
      else
        entry_data = EntrySerializerService.serialize(entry, true)
        entry.destroy
        render json: entry_data
      end
    end

    def exists
      return_id = params[:return_id] == "1"

      if params[:hashed_url].present?
        entry = current_user.entries.find_by(hashed_url: params[:hashed_url])
        render json: entry ? (return_id ? entry.id : true) : false
      elsif params[:hashed_urls].present?
        hashed_urls = Array(params[:hashed_urls])
        entries = current_user.entries.where(hashed_url: hashed_urls)
        render json: return_id ? entries.pluck(:hashed_url, :id).to_h : entries.pluck(:hashed_url).map { |hu| [ hu, true ] }.to_h
      elsif params[:url].present?
        entry = current_user.entries.find_by(url: params[:url])
        render json: entry ? (return_id ? entry.id : true) : false
      elsif params[:urls].present?
        urls = Array(params[:urls])
        entries = current_user.entries.where(url: urls)
        render json: return_id ? entries.pluck(:url, :id).to_h : entries.pluck(:url).map { |u| [ u, true ] }.to_h
      else
        render json: false
      end
    end

    def delete_list
      urls_data = JSON.parse(params[:urls])
      urls = urls_data.map { |item| item["url"] }
      entries = current_user.entries.where(url: urls)
      deleted_count = entries.count
      entries.destroy_all
      render json: { deleted: deleted_count }
    end

    def create_list
      urls_data = JSON.parse(params[:urls])
      created_entries = []

      urls_data.each do |item|
        entry = current_user.entries.create!(
          url: item["url"],
          title: item["title"],
          content: item["content"]
        )
        created_entries << EntrySerializerService.serialize(entry, true)
      end

      render json: { created: created_entries.count, entries: created_entries }
    end

    def delete_tags_list
      list_data = JSON.parse(params[:list])
      deleted_count = TagManagementService.delete_tags_from_entries_list(current_user, list_data)
      render json: { deleted: deleted_count }
    end

    def add_tags_list
      list_data = JSON.parse(params[:list])
      added_count = TagManagementService.add_tags_to_entries_list(current_user, list_data)
      render json: { added: added_count }
    end

    def export
      entry = current_user.entries.find(params[:id])
      format = params[:format]

      result = EntryExportService.export(entry, format)

      case format
      when "json"
        render json: result
      when "xml"
        render xml: result
      when "txt", "csv"
        render plain: result
      else
        render json: { error: "Format not supported" }, status: :bad_request
      end
    end

    def reload
      current_user.entries.find(params[:id])
      head :not_modified
    end

    def tags
      entry = current_user.entries.find(params[:id])
      render json: entry.tags.map { |tag| { id: tag.id, label: tag.label, slug: tag.label.parameterize } }
    end

    def add_tags
      entry = current_user.entries.find(params[:id])
      TagManagementService.add_tags_to_entry(entry, params[:tags])
      render json: entry.tags.map { |tag| { id: tag.id, label: tag.label, slug: tag.label.parameterize } }
    end

    def remove_tag
      entry = current_user.entries.find(params[:id])
      tag = Tag.find(params[:tag])
      TagManagementService.remove_tag_from_entry(entry, tag)
      render json: { success: true }
    end
  end
end
