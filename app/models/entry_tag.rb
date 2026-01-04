class EntryTag < ApplicationRecord
  belongs_to :entry
  belongs_to :tag

  validates :entry_id, uniqueness: { scope: :tag_id }
end
