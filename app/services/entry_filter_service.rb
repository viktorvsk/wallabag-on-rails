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

    entries = entries.since(@params[:since].to_i) if @params[:since].present?

    entries = entries.by_domain(@params[:domain_name]) if @params[:domain_name].present?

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
    else
      entries.order(created_at: :desc)
    end
  end
end
