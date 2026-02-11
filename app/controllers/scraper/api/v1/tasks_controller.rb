module Scraper
  module Api
    module V1
      class TasksController < ::Api::BaseController
        def process_task
          ScrapeTaskJob.perform_later(params[:id])
          render json: { status: "queued" }, status: :accepted
        end
      end
    end
  end
end
