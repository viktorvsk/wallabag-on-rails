class BulkTagAdditionJob < ApplicationJob
  queue_as :default

  def perform(user_id, entries_data)
    user = User.find(user_id)
    return unless user

    entries_data.each do |item|
      entry = user.entries.find_by(url: item["url"])
      next unless entry

      if item["tags"].present?
        tag_labels = item["tags"].split(",").map(&:strip)
        tag_labels.each do |label|
          tag = Tag.find_or_create_by!(label: label)
          EntryTag.find_or_create_by!(entry: entry, tag: tag)
        end
      end
    end
  end
end
