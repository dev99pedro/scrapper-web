class RenameModelNameToVehicleModelOnScrapingTasks < ActiveRecord::Migration[8.1]
  def change
    rename_column :scraping_tasks, :model_name, :vehicle_model
  end
end
