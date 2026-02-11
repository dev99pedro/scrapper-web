class ScrapeTaskJob < ApplicationJob
  queue_as :scraper

  def perform(task_id)
    task = ScrapeTask.find(task_id)
    task.update!(status: :processing, error_message: nil)

    result = WebmotorsScraper.new(task.url).call

    task.update!(
      status: :completed,
      brand: result[:brand],
      vehicle_model: result[:model],
      price: result[:price],
      completed_at: Time.current
    )

    NotificationClient.new.notify(event_type: "task_completed", task: task, scraped_data: result)
  rescue StandardError => e
    task.update!(status: :failed, error_message: e.message, completed_at: Time.current) if task
    NotificationClient.new.notify(event_type: "task_failed", task: task, scraped_data: {}) if task
  end
end
