class CreateParks < ActiveRecord::Migration[8.1]
  def change
    create_table :parks do |t|
      t.string :code
      t.string :name
      t.string :full_name
      t.string :states
      t.string :designation
      t.decimal :latitude, precision: 10, scale: 6
      t.decimal :longitude, precision: 10, scale: 6
      t.text :description
      t.date :established_date
      t.json :properties

      t.timestamps
    end
    add_index :parks, :code, unique: true
    add_index :parks, :states
    add_index :parks, :designation
  end
end
