module Api
  module V1
    class TasksController < ApplicationController
      def process_task
        task = ScrapeTask.find_or_initialize_by(external_task_id: params[:id])
        task.assign_attributes(url: params[:url], user_data: params[:user_data] || {}, status: :pending)
        task.save!

        ScrapeTaskJob.perform_later(task.id)
        render json: { status: "queued" }, status: :accepted
      rescue StandardError => e
        render json: { error: e.message }, status: :unprocessable_entity
      end

      def show
        task = ScrapeTask.find_by(external_task_id: params[:id])
        return render json: { error: "Not found" }, status: :not_found if task.nil?

        render json: {
          external_task_id: task.external_task_id,
          status: task.status,
          brand: task.brand,
          model: task.vehicle_model,
          price: task.price,
          error_message: task.error_message,
          completed_at: task.completed_at
        }
      end
    end
  end
end
