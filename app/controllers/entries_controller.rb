class EntriesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_entry, only: [ :show, :update, :destroy ]

  def index
    entries = EntryFilterService.new(current_user.entries, params).call

    @page = params[:page]&.to_i || 1
    @per_page = 20
    @total = entries.count
    @total_pages = (@total.to_f / @per_page).ceil
    @entries = entries.offset((@page - 1) * @per_page).limit(@per_page)

    @all_tags = current_user.entries.joins(:tags).select("tags.label").distinct.pluck("tags.label").sort
    @all_domains = current_user.entries
      .where.not(url: nil)
      .pluck(:url)
      .map { |url| URI.parse(url).host rescue nil }
      .compact
      .uniq
      .sort
    @max_reading_time = current_user.entries.maximum(:reading_time) || 0
  end

  def show
  end

  def update
    EntryUpdateService.new(@entry, params).call
    @entry.reload

    respond_to do |format|
      format.html { redirect_to @entry, notice: "Entry updated successfully" }
      format.turbo_stream
    end
  end

  def destroy
    @entry.destroy

    respond_to do |format|
      format.html { redirect_to entries_path, notice: "Entry deleted successfully" }
      format.turbo_stream
    end
  end

  private

  def set_entry
    @entry = current_user.entries.find(params[:id])
  end
end
