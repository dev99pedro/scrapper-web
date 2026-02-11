# Lê ALLOWED_HOSTS do .env e adiciona ao Rails
ENV.fetch("ALLOWED_HOSTS", "").split(",").each do |host|
  Rails.application.config.hosts << host.strip
end
