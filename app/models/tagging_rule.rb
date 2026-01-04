class TaggingRule < ApplicationRecord
  belongs_to :user

  serialize :rule, coder: JSON, type: Hash
end
