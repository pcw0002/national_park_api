class CreateAlerts < ActiveRecord::Migration[8.1]
  def change
    create_table :alerts do |t|
      t.references :park, null: false, foreign_key: true
      t.string :park_code
      t.string :title
      t.string :category
      t.string :url
      t.text :description
      t.datetime :last_indexed_date
      t.json :properties

      t.timestamps
    end
    add_index :alerts, :park_code
    add_index :alerts, :category
    add_index :alerts, :last_indexed_date
  end
end
