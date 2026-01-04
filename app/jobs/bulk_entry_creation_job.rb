class BulkEntryCreationJob < ApplicationJob
  queue_as :default

  def perform(user_id, entries_data)
    user = User.find(user_id)
    return unless user

    entries_data.each do |item|
      entry = user.entries.find_or_initialize_by(url: item["url"])

      if entry.new_record?
        entry.assign_attributes(
          title: item["title"],
          content: item["content"]
        )
        entry.save!
      end
    end
  end
end
