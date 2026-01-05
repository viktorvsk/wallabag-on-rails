class EntryImportJob < ApplicationJob
  queue_as :default

  discard_on ActiveRecord::RecordNotFound
  discard_on ActiveRecord::RecordInvalid

  def perform(user_id, entry_data)
    user = User.find(user_id)
    return unless user

    url = entry_data["url"] || entry_data["given_url"] || entry_data[:url] || entry_data[:given_url]
    return unless url.present?

    entry = user.entries.find_or_initialize_by(url: url.to_s)

    entry_params = map_entry_params(entry_data)

    if entry.new_record?
      entry.assign_attributes(entry_params.except(:url))
      entry.published_at = parse_datetime(entry_data["published_at"] || entry_data[:published_at]) if entry_data["published_at"].present? || entry_data[:published_at].present?
      entry.created_at = parse_datetime(entry_data["created_at"] || entry_data[:created_at]) if entry_data["created_at"].present? || entry_data[:created_at].present?
      entry.updated_at = parse_datetime(entry_data["updated_at"] || entry_data[:updated_at]) if entry_data["updated_at"].present? || entry_data[:updated_at].present?
      entry.save!
    else
      entry.published_at = parse_datetime(entry_data["published_at"] || entry_data[:published_at]) if (entry_data["published_at"].present? || entry_data[:published_at].present?) && entry.published_at.blank?
      entry.assign_attributes(entry_params.except(:url))
      entry.save! if entry.changed?
    end

    tags = entry_data["tags"] || entry_data[:tags] || []
    if tags.is_a?(Array) && tags.any?
      tag_labels = tags.map(&:to_s).reject(&:empty?).join(",")
      TagManagementService.add_tags_to_entry(entry, tag_labels) if tag_labels.present?
    end

    annotations = entry_data["annotations"] || entry_data[:annotations] || []
    if annotations.is_a?(Array) && annotations.any?
      annotations.each do |annotation_data|
        next unless annotation_data.is_a?(Hash)

        AnnotationService.create_for_entry(entry, annotation_data)
      end
    end

    if entry.content.blank?
      EntryEnrichmentJob.perform_later(entry.id)
    end
  rescue ActiveRecord::RecordNotFound
    Rails.logger.error("EntryImportJob: User #{user_id} not found")
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error("EntryImportJob: Invalid entry for user #{user_id}, URL #{url}: #{e.message}")
  rescue StandardError => e
    Rails.logger.error("EntryImportJob failed for user #{user_id}, URL #{url}: #{e.message}")
    Rails.logger.error(e.backtrace.join("\n"))
  end

  private

  def map_entry_params(entry_data)
    {
      url: entry_data["url"] || entry_data["given_url"] || entry_data[:url] || entry_data[:given_url],
      title: entry_data["title"] || entry_data[:title],
      content: entry_data["content"] || entry_data[:content],
      language: entry_data["language"] || entry_data[:language],
      preview_picture: entry_data["preview_picture"] || entry_data[:preview_picture],
      authors: entry_data["authors"] || entry_data[:authors],
      origin_url: entry_data["origin_url"] || entry_data[:origin_url],
      archived: convert_boolean(entry_data["is_archived"] || entry_data[:is_archived] || entry_data["archived"] || entry_data[:archived]),
      starred: convert_boolean(entry_data["is_starred"] || entry_data[:is_starred] || entry_data["starred"] || entry_data[:starred]),
      public: convert_boolean(entry_data["is_public"] || entry_data[:is_public] || entry_data["public"] || entry_data[:public]),
      reading_time: entry_data["reading_time"] || entry_data[:reading_time] || 0
    }
  end

  def convert_boolean(value)
    return false if value.nil?

    case value
    when true, "true", 1, "1"
      true
    when false, "false", 0, "0"
      false
    else
      false
    end
  end

  def parse_datetime(value)
    return nil if value.blank?

    if value.is_a?(Integer) || value.to_s.match?(/^\d+$/)
      Time.at(value.to_i)
    else
      Time.parse(value.to_s) rescue Time.current
    end
  end
end
