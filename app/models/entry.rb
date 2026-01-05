require "digest"
require "securerandom"
require "uri"

class Entry < ApplicationRecord
  belongs_to :user
  has_many :entry_tags, dependent: :destroy
  has_many :tags, through: :entry_tags
  has_many :entry_annotations, dependent: :destroy
  has_many :annotations, through: :entry_annotations

  validates :url, presence: true, uniqueness: { scope: :user_id }
  validates :hashed_url, uniqueness: { scope: :user_id }, allow_nil: true

  before_validation :set_hashed_url, if: :url_changed?
  before_create :generate_public_uid, if: -> { public? && public_uid.blank? }
  before_save :calculate_reading_time, if: :content_changed?

  scope :archived, -> { where(archived: true) }
  scope :unarchived, -> { where(archived: false) }
  scope :starred, -> { where(starred: true) }
  scope :unstarred, -> { where(starred: false) }
  scope :public_entries, -> { where(public: true) }
  scope :private_entries, -> { where(public: false) }
  scope :by_domain, ->(domain) { where("url LIKE ?", "%#{domain}%") }
  scope :with_tags, ->(tag_labels) {
    joins(:tags).where(tags: { label: tag_labels }).distinct
  }
  scope :with_exclude_tags, ->(tag_labels) {
      where.not(
        id: joins(:tags).where(tags: { label: tag_labels }).select(:id)
      )
      .distinct
  }
  scope :since, ->(timestamp) { where("updated_at >= ?", Time.at(timestamp)) }
  scope :sorted_by, ->(field, direction = :desc) {
    order(field => direction)
  }

  def hash_url
    return hashed_url if hashed_url.present?

    self.hashed_url = Digest::SHA1.hexdigest(url)
    hashed_url
  end

  def domain_name
    return nil unless url.present?

    URI.parse(url).host rescue nil
  end

  def generate_public_uid
    self.public_uid = SecureRandom.hex(16) while public_uid.blank? || Entry.exists?(public_uid: public_uid)
  end

  private

  def set_hashed_url
    self.hashed_url = Digest::SHA1.hexdigest(url) if url.present?
  end

  def calculate_reading_time
    self.reading_time = compute_reading_time(content)
  end

  def compute_reading_time(content)
    return 0 if content.blank?

    text = strip_html_tags(content)
    word_count = count_words(text)
    return 0 if word_count.zero?

    reading_time = (word_count / 200.0).ceil
    [ reading_time, 1 ].max
  end

  def strip_html_tags(html)
    return "" if html.blank?

    html.gsub(/<[^>]*>/, " ").gsub(/\s+/, " ").strip
  end

  def count_words(text)
    return 0 if text.blank?

    text.split(/\s+/).reject(&:empty?).count
  end
end
