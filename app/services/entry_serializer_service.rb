class EntrySerializerService
  def self.serialize(entry, include_content = true)
    data = {
      is_archived: entry.archived ? 1 : 0,
      is_starred: entry.starred ? 1 : 0,
      user_name: entry.user.username,
      user_email: entry.user.email,
      user_id: entry.user_id,
      tags: entry.tags.map { |tag| tag.label },
      is_public: entry.public,
      id: entry.id,
      uid: entry.public_uid,
      title: entry.title,
      url: entry.url,
      hashed_url: entry.hashed_url,
      origin_url: entry.origin_url,
      given_url: entry.url,
      hashed_given_url: entry.hashed_url,
      archived_at: nil,
      content: include_content ? entry.content : nil,
      created_at: format_timestamp(entry.created_at),
      updated_at: format_timestamp(entry.updated_at),
      published_at: entry.published_at ? format_timestamp(entry.published_at) : nil,
      published_by: nil,
      starred_at: nil,
      annotations: [],
      mimetype: entry.content.present? ? "text/html" : nil,
      language: entry.language,
      reading_time: entry.reading_time || 0,
      domain_name: entry.domain_name,
      preview_picture: entry.preview_picture,
      http_status: nil,
      headers: entry.content.present? ? { "content-type" => "text/html" } : {}
    }

    data[:_links] = {
      self: {
        href: "/api/entries/#{entry.id}"
      }
    }

    if entry.tags.any?
      data[:_links][:tags] = entry.tags.map { |tag| { id: tag.id, label: tag.label, slug: tag.label.parameterize } }
    end

    data
  end

  def self.format_timestamp(timestamp)
    return nil unless timestamp

    timestamp.strftime("%Y-%m-%dT%H:%M:%S%z")
  end
end
