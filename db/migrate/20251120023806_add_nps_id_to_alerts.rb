class AddNpsIdToAlerts < ActiveRecord::Migration[8.1]
  def change
    add_column :alerts, :nps_id, :string
    add_index :alerts, :nps_id, unique: true
  end
end
