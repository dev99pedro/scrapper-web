class RenameModelNameToVehicleModelOnScrapeTasks < ActiveRecord::Migration[8.1]
  def change
    rename_column :scrape_tasks, :model_name, :vehicle_model
  end
end
