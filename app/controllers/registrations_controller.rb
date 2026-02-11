class RegistrationsController < ApplicationController
  def new
  end

  def create
    response = AuthClient.new.register(
      email: params[:email],
      password: params[:password],
      password_confirmation: params[:password_confirmation]
    )

    if response[:status] == 201
      session[:jwt] = response.dig(:body, "token")
      sync_user(response.dig(:body, "user"))
      redirect_to tasks_path, notice: "Conta criada com sucesso."
    else
      flash.now[:alert] = response.dig(:body, "error") || "Nao foi possivel registrar."
      render :new, status: :unprocessable_entity
    end
  end

  private

  def sync_user(user_data)
    return if user_data.blank?

    user = User.find_or_initialize_by(id: user_data["id"])
    user.email = user_data["email"]
    user.save!
  end
end
