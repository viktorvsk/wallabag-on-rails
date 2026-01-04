class EntrySerializerService
  def self.serialize(entry, include_content = true)
    data = {
      id: entry.id,
      user_id: entry.user_id,
      title: entry.title,
      url: entry.url,
      is_archived: entry.archived ? 1 : 0,
      is_starred: entry.starred ? 1 : 0,
      content: include_content ? entry.content : nil,
      language: entry.language,
      preview_picture: entry.preview_picture,
      created_at: entry.created_at.to_i,
      updated_at: entry.updated_at.to_i,
      published_at: entry.published_at&.to_i,
      published_by: entry.authors&.split(","),
      reading_time: 0,
      domain_name: entry.domain_name,
      is_public: entry.public ? 1 : 0,
      origin_url: entry.origin_url
    }

    data[:public_uid] = entry.public_uid if entry.public?

    if entry.tags.any?
      data[:_links] = {
        tags: entry.tags.map { |tag| { id: tag.id, label: tag.label, slug: tag.label.parameterize } }
      }
    end

    data
  end
end
