require "playwright"

class WebmotorsScraper
  DEFAULT_USER_AGENT = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0 Safari/537.36"

  def initialize(url)
    @url = url
  end

  def call
    html = fetch_html(url)
    parse_html(html)
  end

  private

  attr_reader :url

  def fetch_html(target_url, max_redirects: 3)
    return fetch_html_with_playwright(target_url) if use_playwright?

    current_url = target_url
    redirects_left = max_redirects

    cookies = ENV.fetch("WEBMOTORS_COOKIES", "").strip
    user_agent = ENV.fetch("WEBMOTORS_USER_AGENT", DEFAULT_USER_AGENT)

    loop do
      response = Faraday.get(current_url) do |req|
        req.headers["User-Agent"] = user_agent
        req.headers["Accept"] = "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8"
        req.headers["Accept-Language"] = "pt-BR,pt;q=0.9,en;q=0.8"
        req.headers["Referer"] = "https://www.webmotors.com.br/"
        req.headers["Cache-Control"] = "no-cache"
        req.headers["Upgrade-Insecure-Requests"] = "1"
        req.headers["Sec-Fetch-Dest"] = "document"
        req.headers["Sec-Fetch-Mode"] = "navigate"
        req.headers["Sec-Fetch-Site"] = "same-origin"
        req.headers["DNT"] = "1"
        req.headers["Cookie"] = cookies unless cookies.empty?
      end

      if response.status.between?(300, 399)
        location = response.headers["location"]
        raise "HTTP #{response.status}" if location.nil? || redirects_left <= 0

        redirects_left -= 1
        current_url = location
        next
      end

      raise "HTTP #{response.status}" unless response.success?

      html = response.body
      raise "Blocked by anti-bot" if blocked_page?(html)

      return html
    end
  rescue StandardError
    raise unless use_playwright?

    fetch_html_with_playwright(target_url)
  end

  def fetch_html_with_playwright(target_url)
    cookies = ENV.fetch("WEBMOTORS_COOKIES", "").strip
    user_agent = ENV.fetch("WEBMOTORS_USER_AGENT", DEFAULT_USER_AGENT)

    Playwright.create(playwright_cli_executable_path: playwright_cli_executable_path) do |playwright|
      browser = playwright.chromium.launch(
        headless: true,
        args: ["--disable-blink-features=AutomationControlled"]
      )
      context = browser.new_context(locale: "pt-BR")
      context.set_extra_http_headers({
        "Accept" => "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8",
        "Accept-Language" => "pt-BR,pt;q=0.9,en;q=0.8",
        "Referer" => "https://www.webmotors.com.br/",
        "DNT" => "1",
        "Upgrade-Insecure-Requests" => "1"
      })

      unless cookies.empty?
        cookie_list = cookies.split(";").map(&:strip).filter_map do |pair|
          key, value = pair.split("=", 2)
          next if key.nil? || value.nil?

          { name: key, value: value, domain: ".webmotors.com.br", path: "/" }
        end
        context.add_cookies(cookie_list) unless cookie_list.empty?
      end

      page = context.new_page
      page.set_extra_http_headers({ "User-Agent" => user_agent })
      page.goto("https://www.webmotors.com.br/")
      page.wait_for_timeout(1200)
      page.goto(target_url)
      page.wait_for_timeout(1500)
      html = page.content
      browser.close
      raise "Blocked by anti-bot" if blocked_page?(html)

      html
    end
  end

  def use_playwright?
    ENV.fetch("WEBMOTORS_USE_PLAYWRIGHT", "true") == "true"
  end

  def playwright_cli_executable_path
    value = ENV.fetch("PLAYWRIGHT_CLI_EXECUTABLE_PATH", "playwright").to_s.strip
    value.empty? ? "playwright" : value
  end

  def parse_html(html)
    raise "Blocked by anti-bot" if blocked_page?(html)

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

  def blocked_page?(html)
    text = html.to_s
    return false if text.empty?

    text.match?(/access to this page has been denied/i) ||
      text.match?(/access denied/i) ||
      text.match?(/request blocked/i) ||
      text.match?(/perimeterx/i)
  end
end
