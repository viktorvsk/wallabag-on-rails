require "builder"

class EntryExportService
  def self.export(entry, format)
    case format
    when "json"
      EntrySerializerService.serialize(entry, true)
    when "xml"
      serialize_xml(entry)
    when "txt"
      entry.content || entry.title || ""
    when "csv"
      "#{entry.title},#{entry.url},#{entry.created_at}"
    else
      raise ArgumentError, "Format not supported: #{format}"
    end
  end

  private

  def self.serialize_xml(entry)
    xml = Builder::XmlMarkup.new(indent: 2)
    xml.entry do
      xml.id entry.id
      xml.title entry.title
      xml.url entry.url
      xml.content entry.content
    end
    xml.target!
  end
end
