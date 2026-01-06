require "json"

class EntriesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_entry, only: [ :show, :update, :destroy, :add_tags, :remove_tag, :create_annotation, :update_annotation, :destroy_annotation ]

  def index
    entries = EntryFilterService.new(current_user.entries, params).call

    @page = params[:page]&.to_i || 1
    @per_page = params[:per_page]&.to_i || 20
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
    @annotations = @entry.annotations.order(created_at: :desc)
  end

  def add_tags
    TagManagementService.add_tags_to_entry(@entry, params[:tags])
    @entry.reload

    respond_to do |format|
      format.html { redirect_to @entry, notice: "Tags added successfully" }
      format.turbo_stream
    end
  end

  def remove_tag
    tag = Tag.find(params[:tag_id])
    TagManagementService.remove_tag_from_entry(@entry, tag)
    @entry.reload

    respond_to do |format|
      format.html { redirect_to @entry, notice: "Tag removed successfully" }
      format.turbo_stream
    end
  end

  def create_annotation
    annotation_data = {
      "text" => params[:text].present? ? [ params[:text] ] : [],
      "quote" => params[:quote].present? ? [ params[:quote] ] : [],
      "ranges" => []
    }
    AnnotationService.create_for_entry(@entry, annotation_data)
    @entry.reload
    @annotations = @entry.annotations.order(created_at: :desc)

    respond_to do |format|
      format.html { redirect_to @entry, notice: "Annotation created successfully" }
      format.turbo_stream
    end
  end

  def update_annotation
    annotation = Annotation.find(params[:annotation_id])
    AnnotationService.update(annotation, params)
    @entry.reload
    @annotations = @entry.annotations.order(created_at: :desc)

    respond_to do |format|
      format.html { redirect_to @entry, notice: "Annotation updated successfully" }
      format.turbo_stream
    end
  end

  def destroy_annotation
    annotation = Annotation.find(params[:annotation_id])
    annotation.destroy
    @entry.reload
    @annotations = @entry.annotations.order(created_at: :desc)

    respond_to do |format|
      format.html { redirect_to @entry, notice: "Annotation deleted successfully" }
      format.turbo_stream
    end
  end

  def bulk_add_tags
    entry_ids_param = params[:entry_ids] || ""
    tag_labels = params[:tags] || ""
    params.delete(:tags)

    if tag_labels

      entry_ids = if entry_ids_param.is_a?(Array)
        entry_ids_param.map(&:to_i)
      else
        entry_ids_param.split(",").map(&:strip).reject(&:empty?).map(&:to_i)
      end

      entries = if params[:select_all_matching] == "true"
        EntryFilterService.new(current_user.entries, params).call
      else
        current_user.entries.where(id: entry_ids)
      end

      entries.each do |entry|
        TagManagementService.add_tags_to_entry(entry, tag_labels)
      end

    end

    respond_to do |format|
      format.html { redirect_to entries_path, notice: "Tags added to #{entries.count} entries" }
      format.turbo_stream { redirect_to entries_path }
    end
  end

  def bulk_remove_tags
    entry_ids_param = params[:entry_ids] || ""
    tag_labels = params[:tags] || ""
    params.delete(:tags)

    if tag_labels
      entry_ids = if entry_ids_param.is_a?(Array)
        entry_ids_param.map(&:to_i)
      else
        entry_ids_param.split(",").map(&:strip).reject(&:empty?).map(&:to_i)
      end

      entries = if params[:select_all_matching] == "true"
        EntryFilterService.new(current_user.entries, params).call
      else
        current_user.entries.where(id: entry_ids)
      end
      tag_labels_array = tag_labels.split(",").map(&:strip).reject(&:empty?)

      entries.each do |entry|
        tags = Tag.where(label: tag_labels_array)
        entry.tags.delete(tags)
      end
    end

    respond_to do |format|
      format.html { redirect_to entries_path, notice: "Tags removed from #{entries.count} entries" }
      format.turbo_stream { redirect_to entries_path }
    end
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

  def import
    unless params[:file].present?
      respond_to do |format|
        format.json { render json: { error: "No file provided" }, status: :bad_request }
        format.html { redirect_to entries_path, alert: "No file provided" }
      end
      return
    end

    file_content = params[:file].read
    params[:file].rewind

    begin
      entries_data = JSON.parse(file_content)
    rescue JSON::ParserError => e
      Rails.logger.error("JSON parse error: #{e.message}")
      respond_to do |format|
        format.json { render json: { error: "Invalid JSON file: #{e.message}" }, status: :bad_request }
        format.html { redirect_to entries_path, alert: "Invalid JSON file" }
      end
      return
    end

    unless entries_data.is_a?(Array)
      respond_to do |format|
        format.json { render json: { error: "JSON file must contain an array of entries" }, status: :bad_request }
        format.html { redirect_to entries_path, alert: "JSON file must contain an array of entries" }
      end
      return
    end

    valid_count = 0
    invalid_count = 0
    invalid_entries = []

    entries_data.each_with_index do |entry_data, index|
      if valid_entry?(entry_data)
        EntryImportJob.perform_later(current_user.id, entry_data)
        valid_count += 1
      else
        invalid_count += 1
        invalid_entries << { index: index + 1, entry: entry_data, errors: validate_entry_errors(entry_data) }
        Rails.logger.warn("Invalid entry at index #{index + 1}: #{validate_entry_errors(entry_data).join(', ')}")
      end
    end

    respond_to do |format|
      format.json do
        render json: {
          valid_count: valid_count,
          invalid_count: invalid_count,
          message: invalid_count > 0 ? "Imported #{valid_count} entries. #{invalid_count} entries were invalid." : "Successfully imported #{valid_count} entries."
        }
      end
      format.html { redirect_to entries_path, notice: invalid_count > 0 ? "Imported #{valid_count} entries. #{invalid_count} entries were invalid." : "Successfully imported #{valid_count} entries." }
    end
  end

  private

  def set_entry
    @entry = current_user.entries.find(params[:id])
  end

  def valid_entry?(entry_data)
    return false unless entry_data.is_a?(Hash)

    content = entry_data["content"] || entry_data[:content]
    url = entry_data["url"] || entry_data["given_url"] || entry_data[:url] || entry_data[:given_url]

    content.present? && content.to_s.strip.present? && url.present? && url.to_s.strip.present?
  end

  def validate_entry_errors(entry_data)
    errors = []

    unless entry_data.is_a?(Hash)
      errors << "Entry must be a hash/object"
      return errors
    end

    content = entry_data["content"] || entry_data[:content]
    url = entry_data["url"] || entry_data["given_url"] || entry_data[:url] || entry_data[:given_url]

    errors << "Content field is required and cannot be empty" if content.blank? || content.to_s.strip.empty?
    errors << "URL field is required" if url.blank? || url.to_s.strip.empty?

    errors
  end
end
