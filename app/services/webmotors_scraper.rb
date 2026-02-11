class WebmotorsScraper
  USER_AGENT = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0 Safari/537.36"

  def initialize(url)
    @url = url
  end

  def call
    response = Faraday.get(url) do |req|
      req.headers["User-Agent"] = USER_AGENT
      req.headers["Accept"] = "text/html"
    end

    raise "HTTP #{response.status}" unless response.success?

    parse_html(response.body)
  end

  private

  attr_reader :url

  def parse_html(html)
    doc = Nokogiri::HTML(html)

    structured = extract_ld_json(doc)
    brand = structured&.dig("brand", "name") || meta_content(doc, "product:brand")
    model = structured&.dig("model") || meta_content(doc, "product:model")
    price = structured&.dig("offers", "price") || meta_content(doc, "product:price:amount")

    title = meta_content(doc, "og:title") || doc.title.to_s
    brand ||= title.split.first
    model ||= title.split(" ")[1..].to_a.join(" ")

    price ||= find_price_text(doc)

    {
      brand: brand&.strip,
      model: model&.strip,
      price: price&.to_s&.strip
    }
  end

  def extract_ld_json(doc)
    doc.css("script[type='application/ld+json']").each do |node|
      json = JSON.parse(node.text)
      return json if json.is_a?(Hash) && json["@type"].to_s.match?(/Vehicle|Product/i)
    rescue JSON::ParserError
      next
    end

    nil
  end

  def meta_content(doc, property)
    doc.at_css("meta[property='#{property}']")&.[]("content")
  end

  def find_price_text(doc)
    text = doc.text
    match = text.match(/R\$\s?\d{1,3}(\.\d{3})*(,\d{2})?/) || text.match(/\d{2,3}\.\d{3},\d{2}/)
    match&.to_s
  end
end
