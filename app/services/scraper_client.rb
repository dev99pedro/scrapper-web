class ScraperClient
  def initialize(base_url: nil)
    @base_url = base_url.presence || ENV["SCRAPER_BASE_URL"].presence || "http://localhost:3003/api/v1"
  end

  def enqueue(task)
    payload = {
      url: task.url,
      user_data: { id: task.user.id, email: task.user.email }
    }

    client.post("tasks/#{task.id}/process") do |req|
      req.headers["Content-Type"] = "application/json"
      req.body = payload.to_json
    end
  end

  def fetch(task)
    response = client.get("tasks/#{task.id}")
    return nil unless response.success?

    JSON.parse(response.body)
  rescue JSON::ParserError
    nil
  end

  private

  attr_reader :base_url

  def client
    @client ||= Faraday.new(url: base_url)
  end
end
