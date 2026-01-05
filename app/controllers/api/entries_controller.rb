require "json"

module Api
  class EntriesController < BaseController
    def index
      entries = EntryFilterService.new(current_user.entries, params).call

      page = params[:page]&.to_i || 1
      per_page = params[:perPage]&.to_i || 30
      per_page = [ [ per_page, 1 ].max, 100 ].min

      total = entries.count
      pages = total > 0 ? (total.to_f / per_page).ceil : 1

      if page < 1
        page = 1
      elsif page > pages && pages > 0
        render json: {
          type: "https://tools.ietf.org/html/rfc2616#section-10",
          title: "An error occurred",
          status: 404,
          detail: "Not Found"
        }, status: :not_found
        return
      end

      entries = entries.includes(:tags).offset((page - 1) * per_page).limit(per_page)

      detail = params[:detail] || "full"
      include_content = detail == "full"

      render json: {
        page: page,
        limit: per_page,
        pages: pages,
        total: total,
        _links: build_pagination_links(page, pages, params),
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
      job = BulkEntryDeletionJob.perform_later(current_user.id, urls)
      render json: { job_id: job.job_id, status: "enqueued", message: "Deletion job queued" }
    end

    def create_list
      urls_data = JSON.parse(params[:urls])
      job = BulkEntryCreationJob.perform_later(current_user.id, urls_data)
      render json: { job_id: job.job_id, status: "enqueued", message: "Creation job queued", count: urls_data.count }
    end

    def delete_tags_list
      list_data = JSON.parse(params[:list])
      job = BulkTagDeletionJob.perform_later(current_user.id, list_data)
      render json: { job_id: job.job_id, status: "enqueued", message: "Tag deletion job queued" }
    end

    def add_tags_list
      list_data = JSON.parse(params[:list])
      job = BulkTagAdditionJob.perform_later(current_user.id, list_data)
      render json: { job_id: job.job_id, status: "enqueued", message: "Tag addition job queued" }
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
      entry = current_user.entries.find(params[:id])


      render json: EntrySerializerService.serialize(entry)
    end

    def tags
      entry = current_user.entries.find(params[:id])

      render json: entry.tags.map { |tag| { id: tag.id, label: tag.label, slug: tag.label.parameterize } }
    end

    def add_tags
      entry = current_user.entries.find(params[:id])
      TagManagementService.add_tags_to_entry(entry, params[:tags])

      respond_to do |format|
        format.json { render json: entry.reload.tags.map { |tag| { id: tag.id, label: tag.label, slug: tag.label.parameterize } } }
        format.turbo_stream
        format.html { redirect_to entry_path(entry) }
      end
    end

    def remove_tag
      entry = current_user.entries.find(params[:id])
      tag = Tag.find(params[:tag_id])
      TagManagementService.remove_tag_from_entry(entry, tag)
      respond_to do |format|
        format.json { render json: entry.reload.tags.map { |tag| { id: tag.id, label: tag.label, slug: tag.label.parameterize } } }
        format.turbo_stream
        format.html { redirect_to entry_path(entry) }
      end
    end

    private

    def build_pagination_links(current_page, total_pages, query_params)
      base_url = request.base_url
      path = "/api/entries"

      links = {
        self: {
          href: "#{base_url}#{path}#{build_query_string(query_params, page: current_page)}"
        },
        first: {
          href: "#{base_url}#{path}#{build_query_string(query_params, page: 1)}"
        },
        last: {
          href: "#{base_url}#{path}#{build_query_string(query_params, page: total_pages)}"
        }
      }

      if current_page < total_pages
        links[:next] = {
          href: "#{base_url}#{path}#{build_query_string(query_params, page: current_page + 1)}"
        }
      end

      links
    end

    def build_query_string(params, overrides = {})
      query_params = request.query_parameters.merge(overrides.stringify_keys)
      query_params = query_params.reject { |_k, v| v.blank? }
      return "" if query_params.empty?

      "?" + query_params.map { |k, v| "#{CGI.escape(k.to_s)}=#{CGI.escape(v.to_s)}" }.join("&")
    end
  end
end
