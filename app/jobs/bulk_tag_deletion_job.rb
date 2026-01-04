class BulkTagDeletionJob < ApplicationJob
  queue_as :default

  def perform(user_id, entries_data)
    user = User.find(user_id)
    return unless user

    entries_data.each do |item|
      entry = user.entries.find_by(url: item["url"])
      next unless entry

      if item["tags"].present?
        tag_labels = item["tags"].split(",").map(&:strip)
        tags = Tag.where(label: tag_labels)
        entry.tags.delete(tags)
      end
    end
  end
end
