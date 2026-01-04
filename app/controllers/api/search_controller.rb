module Api
  class SearchController < BaseController
    def index
      term = params[:term]
      page = params[:page]&.to_i || 1
      per_page = params[:perPage]&.to_i || 30

      entries = current_user.entries
      entries = entries.where("title ILIKE ? OR content ILIKE ?", "%#{term}%", "%#{term}%") if term.present?

      total = entries.count
      entries = entries.offset((page - 1) * per_page).limit(per_page)

      pages = per_page > 0 ? (total.to_f / per_page).ceil : 1
      render json: {
        page: page,
        limit: per_page,
        pages: pages,
        total: total,
        _links: build_pagination_links(page, pages, params),
        _embedded: {
          items: entries.map { |entry| EntrySerializerService.serialize(entry, true) }
        }
      }
    end

    private

    def build_pagination_links(current_page, total_pages, query_params)
      base_url = request.base_url
      path = "/api/search"
      query_string = build_query_string(query_params)

      links = {
        self: {
          href: "#{base_url}#{path}#{query_string}"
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
