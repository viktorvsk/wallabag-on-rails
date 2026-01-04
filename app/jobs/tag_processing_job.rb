class TagProcessingJob < ApplicationJob
  queue_as :default

  def perform(entry_id, tag_labels)
    entry = Entry.find(entry_id)
    return unless entry

    tag_labels = Array(tag_labels).map(&:strip).reject(&:blank?)
    return if tag_labels.empty?

    tag_labels.each do |label|
      tag = Tag.find_or_create_by!(label: label)
      EntryTag.find_or_create_by!(entry: entry, tag: tag)
    end
  end
end
