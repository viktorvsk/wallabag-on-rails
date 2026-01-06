class EntryFilterService
  def initialize(entries, params)
    @entries = entries
    @params = params
  end

  def call
    entries = apply_filters
    entries = apply_sorting(entries)
    entries
  end

  private

  def apply_filters
    entries = @entries

    # Handle multiple statuses
    if @params[:status].present?
      statuses = @params[:status].is_a?(Array) ? @params[:status] : @params[:status].split(",")
      statuses = statuses.map(&:strip).reject(&:empty?)

      statuses.each do |status|
        case status
        when "starred"
          entries = entries.starred
        when "unstarred"
          entries = entries.unstarred
        when "archived"
          entries = entries.archived
        when "unarchived"
          entries = entries.unarchived
        end
      end
    end

    # Legacy params support (if still used)
    entries = entries.archived if @params[:archive] == "1"
    entries = entries.unarchived if @params[:archive] == "0"
    entries = entries.starred if @params[:starred] == "1"
    entries = entries.unstarred if @params[:starred] == "0"

    entries = entries.public_entries if @params[:public] == "1"
    entries = entries.private_entries if @params[:public] == "0"

    if @params[:tags].present?
      tag_labels = @params[:tags].split(",").map(&:strip)
      entries = entries.with_tags(tag_labels)
    end

    if @params[:exclude_tags].present?
      exclude_tag_labels = @params[:exclude_tags].split(",").map(&:strip)
      entries = entries.with_exclude_tags(exclude_tag_labels)
    end

    entries = entries.since(@params[:since].to_i) if @params[:since].present?

    if @params[:domain_name].present?
      domains = @params[:domain_name].is_a?(Array) ? @params[:domain_name] : @params[:domain_name].split(",")
      domains = domains.map(&:strip).reject(&:empty?)
      entries = entries.where(id: entries.select { |e| domains.include?(e.domain_name) }) if domains.any?
    end

    if @params[:min_reading_time].present?
      min_time = @params[:min_reading_time].to_i
      entries = entries.where("reading_time >= ?", min_time) if min_time > 0
    end

    if @params[:max_reading_time].present?
      max_time = @params[:max_reading_time].to_i
      entries = entries.where("reading_time <= ?", max_time) if max_time > 0
    end

    if @params[:search].present?
      search_term = "%#{@params[:search]}%"
      entries = entries.where("title ILIKE ? OR content ILIKE ?", search_term, search_term)
    end

    entries
  end

  def apply_sorting(entries)
    sort_field = @params[:sort] || "created"
    order_direction = @params[:order] || "desc"

    case sort_field
    when "created"
      entries.order(created_at: order_direction.to_sym)
    when "updated"
      entries.order(updated_at: order_direction.to_sym)
    when "archived"
      entries.order(archived: order_direction.to_sym, created_at: :desc)
    when "reading_time"
      entries.order(reading_time: order_direction.to_sym, created_at: :desc)
    when "title"
      entries.order(title: order_direction.to_sym, created_at: :desc)
    else
      entries.order(created_at: :desc)
    end
  end
end
