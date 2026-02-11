class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  helper_method :current_user

  private

  def require_auth
    return if current_user.present?

    reset_session
    redirect_to login_path, alert: "Voce precisa entrar para continuar."
  end

  def current_user
    return @current_user if defined?(@current_user)

    token = session[:jwt]
    @current_user = nil
    return @current_user if token.blank?

    payload = AuthToken.decode(token)
    @current_user = User.find_by(id: payload["user_id"])
  rescue JWT::DecodeError, JWT::ExpiredSignature
    session.delete(:jwt)
    @current_user = nil
  end
end
