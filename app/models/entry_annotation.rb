class EntryAnnotation < ApplicationRecord
  belongs_to :entry
  belongs_to :annotation

  validates :entry_id, uniqueness: { scope: :annotation_id }
end
