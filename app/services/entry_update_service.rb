class EntryUpdateService
  def initialize(entry, params)
    @entry = entry
    @params = params
  end

  def call
    @entry.assign_attributes(update_attributes)
    @entry.published_at = parse_datetime(@params[:published_at]) if @params[:published_at].present?
    @entry.save!

    update_tags if @params[:tags].present?

    @entry
  end

  private

  def update_attributes
    attributes = {}
    attributes[:title] = @params[:title] if @params[:title].present?
    attributes[:content] = @params[:content] if @params[:content].present?
    attributes[:language] = @params[:language] if @params[:language].present?
    attributes[:preview_picture] = @params[:preview_picture] if @params[:preview_picture].present?
    attributes[:authors] = @params[:authors] if @params[:authors].present?
    attributes[:origin_url] = @params[:origin_url] if @params[:origin_url].present?
    attributes[:archived] = @params[:archive] == "1" if @params[:archive].present?
    attributes[:starred] = @params[:starred] == "1" if @params[:starred].present?
    attributes[:public] = @params[:public] == "1" if @params[:public].present?
    attributes
  end

  def update_tags
    tag_labels = @params[:tags].split(",").map(&:strip)
    @entry.tags = tag_labels.map { |label| Tag.find_or_create_by!(label: label) }
  end

  def parse_datetime(value)
    if value.is_a?(Integer) || value.match?(/^\d+$/)
      Time.at(value.to_i)
    else
      Time.parse(value) rescue Time.current
    end
  end
end
