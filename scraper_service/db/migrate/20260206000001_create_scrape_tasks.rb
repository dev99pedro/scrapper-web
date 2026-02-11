class CreateScrapeTasks < ActiveRecord::Migration[8.1]
  def change
    create_table :scrape_tasks do |t|
      t.bigint :external_task_id, null: false
      t.string :url, null: false
      t.integer :status, null: false, default: 0
      t.string :brand
      t.string :model_name
      t.string :price
      t.text :error_message
      t.datetime :completed_at
      t.jsonb :user_data, null: false, default: {}

      t.timestamps
    end

    add_index :scrape_tasks, :external_task_id, unique: true
  end
end
