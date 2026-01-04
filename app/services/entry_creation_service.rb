require "digest"
require "securerandom"

class EntryCreationService
  def initialize(user, params)
    @user = user
    @params = params
  end

  def call
    entry = @user.entries.find_or_initialize_by(url: @params[:url])

    if entry.new_record?
      entry.assign_attributes(entry_attributes.except(:url))
      entry.published_at = parse_datetime(@params[:published_at]) if @params[:published_at].present?
      entry.save!
    else
      entry.published_at = parse_datetime(@params[:published_at]) if @params[:published_at].present? && entry.published_at.blank?
      entry.save! if entry.changed?
    end

    if @params[:tags].present?
      TagManagementService.add_tags_to_entry(entry, @params[:tags])
    end

    if entry.content.blank?
      EntryEnrichmentJob.perform_later(entry.id)
    end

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

  def parse_datetime(value)
    if value.is_a?(Integer) || value.match?(/^\d+$/)
      Time.at(value.to_i)
    else
      Time.parse(value) rescue Time.current
    end
  end
end
