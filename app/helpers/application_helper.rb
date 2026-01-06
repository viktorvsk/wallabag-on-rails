module ApplicationHelper
  def sanitize_entry_content(html)
    return "" if html.blank?

    sanitize(html, tags: %w[p div span h1 h2 h3 h4 h5 h6 ul ol li blockquote pre code a img table thead tbody tr td th strong em b i u br hr], attributes: %w[href src alt title class style])
  end

  def format_reading_time(minutes)
    return "0 min" if minutes.blank? || minutes.zero?

    if minutes == 1
      "1 min"
    elsif minutes < 60
      "#{minutes} min"
    else
      hours = minutes / 60
      mins = minutes % 60
      if mins.zero?
        "#{hours} #{'hour'.pluralize(hours)}"
      else
        "#{hours} #{'hour'.pluralize(hours)} #{mins} min"
      end
    end
  end

  def entry_status_badge(entry)
    badges = []
    badges << content_tag(:span, "⭐ Starred", class: "px-2.5 py-1 text-xs font-medium text-amber-700 bg-amber-50 rounded-lg") if entry.starred?
    badges << content_tag(:span, "Archived", class: "px-2.5 py-1 text-xs font-medium text-gray-600 bg-gray-100 rounded-lg") if entry.archived?
    safe_join(badges, " ")
  end

  def entry_metadata(entry)
    metadata = []
    metadata << "By #{entry.authors}" if entry.authors.present?
    metadata << "Published #{time_ago_in_words(entry.published_at)} ago" if entry.published_at.present?
    metadata << entry.domain_name if entry.domain_name.present?
    metadata << "Saved #{time_ago_in_words(entry.created_at)} ago"
    safe_join(metadata.map { |m| content_tag(:span, m, class: "text-sm text-gray-500") }, content_tag(:span, "•", class: "text-gray-300 mx-2"))
  end

  def highlight_entry_content(entry)
    content = sanitize_entry_content(entry.content)
    return "" if content.blank?

    # Clone content to avoid modifying the original string in place if it were mutable (though sanitize returns new string)
    highlighted = content.dup

    entry.annotations.each do |annotation|
      # quote is serialized as Array
      quotes = annotation.quote
      next unless quotes.is_a?(Array)

      quotes.each do |q|
        next if q.blank?

        # Simple substitution.
        # We use a specific mark class for styling.
        # This approach assumes the quote text matches exactly what's in the HTML (newlines/spaces might vary).
        # ideally we would normalize spaces.
        highlighted.gsub!(q, "<mark class=\"bg-yellow-200 text-gray-900 rounded-sm px-0.5 mx-0.5\">#{q}</mark>")
      end
    end

    highlighted.html_safe
  end
end
