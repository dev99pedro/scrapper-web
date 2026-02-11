class AuthClient
  def initialize(base_url: nil)
    @base_url = base_url.presence || ENV["AUTH_BASE_URL"].presence || "http://localhost:3001/api/v1"
  end

  def register(email:, password:, password_confirmation:)
    post("register", { email: email, password: password, password_confirmation: password_confirmation })
  end

  def login(email:, password:)
    post("login", { email: email, password: password })
  end

  private

  attr_reader :base_url

  def post(path, payload)
    response = client.post(path) do |req|
      req.headers["Content-Type"] = "application/json"
      req.body = payload.to_json
    end

    { status: response.status, body: safe_json(response.body) }
  end

  def client
    @client ||= Faraday.new(url: base_url)
  end

  def safe_json(body)
    JSON.parse(body)
  rescue JSON::ParserError
    {}
  end
end
