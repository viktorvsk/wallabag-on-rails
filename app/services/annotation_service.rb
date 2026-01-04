require "json"

class AnnotationService
  def self.create_for_entry(entry, annotation_data)
    annotation = Annotation.create!(
      text: Array(annotation_data["text"] || annotation_data[:text]),
      quote: Array(annotation_data["quote"] || annotation_data[:quote]),
      ranges: Array(annotation_data["ranges"] || annotation_data[:ranges])
    )

    EntryAnnotation.create!(entry: entry, annotation: annotation)
    annotation
  end

  def self.update(annotation, annotation_data)
    annotation.update!(
      text: annotation_data["text"] || annotation_data[:text] || annotation.text,
      quote: annotation_data["quote"] || annotation_data[:quote] || annotation.quote,
      ranges: annotation_data["ranges"] || annotation_data[:ranges] || annotation.ranges
    )
    annotation
  end

  def self.serialize(annotation)
    {
      id: annotation.id,
      text: annotation.text,
      quote: annotation.quote,
      ranges: annotation.ranges,
      created_at: annotation.created_at.to_i,
      updated_at: annotation.updated_at.to_i
    }
  end
end
