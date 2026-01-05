module Api
  class SearchController < BaseController
    def index
      term = params[:term]
      page = params[:page]&.to_i || 1
      per_page = params[:perPage]&.to_i || 30
      per_page = [ [ per_page, 1 ].max, 100 ].min

      entries = current_user.entries
      entries = entries.where("title ILIKE ? OR content ILIKE ?", "%#{term}%", "%#{term}%") if term.present?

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
