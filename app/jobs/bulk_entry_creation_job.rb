class BulkEntryCreationJob < ApplicationJob
  queue_as :default

  def perform(user_id, entries_data)
    user = User.find(user_id)
    return unless user

    entries_data.each do |item|
      user.entries.create!(
        url: item["url"],
        title: item["title"],
        content: item["content"]
      )
    end
  end
end
