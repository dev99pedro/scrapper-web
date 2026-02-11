module Auth
  module Api
    module V1
      class RegistrationsController < ::Api::BaseController
        def create
          user = User.new(user_params)

          if user.save
            token = AuthToken.encode({ user_id: user.id })
            render json: { token: token, user: { id: user.id, email: user.email } }, status: :created
          else
            render json: { error: user.errors.full_messages.join(", ") }, status: :unprocessable_entity
          end
        end

        private

        def user_params
          params.permit(:email, :password, :password_confirmation)
        end
      end
    end
  end
end
