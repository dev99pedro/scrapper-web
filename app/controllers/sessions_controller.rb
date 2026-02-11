class SessionsController < ApplicationController
  def new
  end

  def create
    response = AuthClient.new.login(email: params[:email], password: params[:password])

    if response[:status] == 200
      session[:jwt] = response.dig(:body, "token")
      sync_user(response.dig(:body, "user"))
      redirect_to tasks_path, notice: "Login realizado com sucesso."
    else
      flash.now[:alert] = response.dig(:body, "error") || "Nao foi possivel entrar."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session
    redirect_to login_path, notice: "Voce saiu da conta."
  end

  private

  def sync_user(user_data)
    return if user_data.blank?

    user = User.find_or_initialize_by(id: user_data["id"])
    user.email = user_data["email"]
    user.save!
  end
end
