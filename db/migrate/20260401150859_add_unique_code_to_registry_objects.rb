class AddUniqueCodeToRegistryObjects < ActiveRecord::Migration[8.1]
  def change
    add_column :registry_objects, :unique_code, :string
    add_index :registry_objects, :unique_code, unique: true
  end
end
