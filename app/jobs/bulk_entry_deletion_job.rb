class BulkEntryDeletionJob < ApplicationJob
  queue_as :default

  def perform(user_id, urls)
    user = User.find(user_id)
    return unless user

    entries = user.entries.where(url: urls)
    entries.destroy_all
  end
end
