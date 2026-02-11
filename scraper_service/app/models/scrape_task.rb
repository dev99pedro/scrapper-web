class ScrapeTask < ApplicationRecord
  enum :status, {
    pending: 0,
    processing: 1,
    completed: 2,
    failed: 3
  }

  validates :external_task_id, presence: true
  validates :url, presence: true
end
