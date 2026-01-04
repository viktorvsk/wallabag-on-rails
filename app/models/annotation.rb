class Annotation < ApplicationRecord
  has_many :entry_annotations, dependent: :destroy
  has_many :entries, through: :entry_annotations

  serialize :text, coder: JSON, type: Array
  serialize :quote, coder: JSON, type: Array
  serialize :ranges, coder: JSON, type: Array

  validates :text, presence: true
end
