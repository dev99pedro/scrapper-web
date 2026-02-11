module Notifications
  module Api
    module V1
      class EventsController < ::Api::BaseController
        def create
          notification = Notification.new(notification_params)

          if notification.save
            render json: { id: notification.id }, status: :created
          else
            render json: { error: notification.errors.full_messages.join(", ") }, status: :unprocessable_entity
          end
        end

        private

        def notification_params
          params.permit(:event_type, :task_id, user_data: {}, scraped_data: {})
        end
      end
    end
  end
end
