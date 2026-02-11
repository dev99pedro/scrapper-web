class NotificationClient
  def initialize(base_url: nil)
    @base_url = base_url.presence || ENV["NOTIFICATIONS_BASE_URL"].presence || "http://localhost:3002/api/v1"
  end

  def notify(event_type:, task:, user:, scraped_data: {})
    payload = {
      event_type: event_type,
      task_id: task.id,
      user_data: { id: user.id, email: user.email },
      scraped_data: scraped_data
    }

    client.post("events") do |req|
      req.headers["Content-Type"] = "application/json"
      req.body = payload.to_json
    end
  end

  private

  attr_reader :base_url

  def client
    @client ||= Faraday.new(url: base_url)
  end
end
