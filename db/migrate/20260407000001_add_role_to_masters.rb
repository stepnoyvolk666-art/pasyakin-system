class AddRoleToMasters < ActiveRecord::Migration[8.1]
  def change
    add_column :masters, :role, :string, default: 'master'
    add_index :masters, :role
  end
end
