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

      render json: {
        page: page,
        limit: per_page,
        total: total,
        pages: (total.to_f / per_page).ceil,
        _embedded: {
          items: entries.map { |entry| EntrySerializerService.serialize(entry, true) }
        }
      }
    end
  end
end
