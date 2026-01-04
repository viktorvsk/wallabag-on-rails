class TagManagementService
  def self.add_tags_to_entry(entry, tag_labels_string)
    tag_labels = tag_labels_string.split(",").map(&:strip)
    tag_labels.each do |label|
      tag = Tag.find_or_create_by!(label: label)
      EntryTag.find_or_create_by!(entry: entry, tag: tag)
    end
  end

  def self.remove_tag_from_entry(entry, tag)
    EntryTag.where(entry: entry, tag: tag).destroy_all
  end

  def self.delete_tags_from_entries_list(user, entries_data)
    deleted_count = 0
    entries_data.each do |item|
      entry = user.entries.find_by(url: item["url"])
      next unless entry

      if item["tags"].present?
        tag_labels = item["tags"].split(",").map(&:strip)
        tags = Tag.where(label: tag_labels)
        entry.tags.delete(tags)
        deleted_count += tags.count
      end
    end
    deleted_count
  end

  def self.add_tags_to_entries_list(user, entries_data)
    added_count = 0
    entries_data.each do |item|
      entry = user.entries.find_by(url: item["url"])
      next unless entry

      if item["tags"].present?
        tag_labels = item["tags"].split(",").map(&:strip)
        tag_labels.each do |label|
          tag = Tag.find_or_create_by!(label: label)
          EntryTag.find_or_create_by!(entry: entry, tag: tag)
          added_count += 1
        end
      end
    end
    added_count
  end
end
