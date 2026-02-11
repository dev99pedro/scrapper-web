class CreateNotifications < ActiveRecord::Migration[8.1]
  def change
    create_table :notifications do |t|
      t.string :event_type, null: false
      t.bigint :task_id, null: false
      t.jsonb :user_data, null: false, default: {}
      t.jsonb :scraped_data, null: false, default: {}

      t.timestamps
    end

    add_index :notifications, :task_id
  end
end
