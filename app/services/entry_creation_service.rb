require "digest"
require "securerandom"

class EntryCreationService
  def initialize(user, params)
    @user = user
    @params = params
  end

  def call
    entry = @user.entries.build(entry_attributes)
    entry.published_at = parse_datetime(@params[:published_at]) if @params[:published_at].present?
    entry.save!

    add_tags(entry) if @params[:tags].present?

    entry
  end

  private

  def entry_attributes
    {
      url: @params[:url],
      title: @params[:title],
      content: @params[:content],
      language: @params[:language],
      preview_picture: @params[:preview_picture],
      authors: @params[:authors],
      origin_url: @params[:origin_url],
      archived: @params[:archive] == "1",
      starred: @params[:starred] == "1",
      public: @params[:public] == "1"
    }
  end

  def add_tags(entry)
    tag_labels = @params[:tags].split(",").map(&:strip)
    tag_labels.each do |label|
      tag = Tag.find_or_create_by!(label: label)
      EntryTag.find_or_create_by!(entry: entry, tag: tag)
    end
  end

  def parse_datetime(value)
    if value.is_a?(Integer) || value.match?(/^\d+$/)
      Time.at(value.to_i)
    else
      Time.parse(value) rescue Time.current
    end
  end
end
