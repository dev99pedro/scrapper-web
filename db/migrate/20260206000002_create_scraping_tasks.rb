class CreateScrapingTasks < ActiveRecord::Migration[8.1]
  def change
    create_table :scraping_tasks do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.text :description
      t.integer :status, null: false, default: 0
      t.string :url, null: false
      t.string :brand
      t.string :model_name
      t.string :price
      t.text :error_message
      t.datetime :completed_at

      t.timestamps
    end
  end
end
