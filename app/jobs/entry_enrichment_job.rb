class EntryEnrichmentJob < ApplicationJob
  queue_as :default

  discard_on ActiveRecord::RecordNotFound

  def perform(entry_id)
    entry = Entry.find(entry_id)
    return if entry.content.present?

    enrichment_data = EntryEnrichmentService.new(entry.url).call

    entry.update!(
      title: enrichment_data[:title],
      content: enrichment_data[:content],
      language: enrichment_data[:language],
      published_at: enrichment_data[:published_at],
      authors: enrichment_data[:authors],
      origin_url: enrichment_data[:origin_url],
      reading_time: enrichment_data[:reading_time]
    )
  rescue ActiveRecord::RecordNotFound
  rescue EntryEnrichmentService::EnrichmentError => e
    Rails.logger.error("EntryEnrichmentJob failed for entry #{entry_id}: #{e.message}")
  end
end
