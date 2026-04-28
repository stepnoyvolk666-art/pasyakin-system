class AddRegistryObjectFieldsToRegistryObjects < ActiveRecord::Migration[8.1]
  def change
    add_column :registry_objects, :description, :text
    add_column :registry_objects, :form, :string
    add_column :registry_objects, :published, :boolean, default: false
    add_column :registry_objects, :registry_date, :date
    add_column :registry_objects, :system_tag, :string, default: "VIA", null: false
    add_column :registry_objects, :verified, :boolean, default: true
  end
end
