class CreateVehicles < ActiveRecord::Migration[8.0]
  def change
    create_table :vehicles do |t|
      t.references :user, null: false, foreign_key: true
      t.string :make
      t.string :model
      t.integer :year
      t.string :license_plate
      t.integer :current_mileage
      t.string :vin
      t.date :purchase_date
      t.text :notes

      t.timestamps
    end
  end
end
