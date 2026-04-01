class CreateRegistryObjects < ActiveRecord::Migration[8.1]
  def change
    create_table :registry_objects do |t|
      t.string :name
      t.references :master, null: false, foreign_key: true
      t.string :origin
      t.string :material
      t.integer :year
      t.string :series
      t.string :registry_index
      t.text :photo

      t.timestamps
    end
    add_index :registry_objects, :registry_index, unique: true
  end
end
