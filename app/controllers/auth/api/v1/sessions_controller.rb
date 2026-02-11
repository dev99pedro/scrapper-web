module Auth
  module Api
    module V1
      class SessionsController < ::Api::BaseController
        def create
          user = User.find_by(email: params[:email])

          if user&.authenticate(params[:password])
            token = AuthToken.encode({ user_id: user.id })
            render json: { token: token, user: { id: user.id, email: user.email } }, status: :ok
          else
            render json: { error: "Credenciais invalidas." }, status: :unauthorized
          end
        end
      end
    end
  end
end
