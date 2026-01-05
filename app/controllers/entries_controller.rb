class EntriesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_entry, only: [ :show, :update, :destroy, :add_tags, :remove_tag, :create_annotation, :update_annotation, :destroy_annotation ]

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
    annotation = AnnotationService.create_for_entry(@entry, annotation_data)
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

    entry_ids = if entry_ids_param.is_a?(Array)
      entry_ids_param.map(&:to_i)
    else
      entry_ids_param.split(",").map(&:strip).reject(&:empty?).map(&:to_i)
    end

    entries = current_user.entries.where(id: entry_ids)

    entries.each do |entry|
      TagManagementService.add_tags_to_entry(entry, tag_labels)
    end

    respond_to do |format|
      format.html { redirect_to entries_path, notice: "Tags added to #{entries.count} entries" }
      format.turbo_stream { redirect_to entries_path }
    end
  end

  def bulk_remove_tags
    entry_ids_param = params[:entry_ids] || ""
    tag_labels = params[:tags] || ""

    entry_ids = if entry_ids_param.is_a?(Array)
      entry_ids_param.map(&:to_i)
    else
      entry_ids_param.split(",").map(&:strip).reject(&:empty?).map(&:to_i)
    end

    entries = current_user.entries.where(id: entry_ids)
    tag_labels_array = tag_labels.split(",").map(&:strip).reject(&:empty?)

    entries.each do |entry|
      tags = Tag.where(label: tag_labels_array)
      entry.tags.delete(tags)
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

  private

  def set_entry
    @entry = current_user.entries.find(params[:id])
  end
end
