class AddMasterFieldsToMasters < ActiveRecord::Migration[8.1]
  def change
    add_column :masters, :location, :string
    add_column :masters, :workshop_name, :string
    add_column :masters, :bio, :text
    add_column :masters, :active, :boolean, default: true
    add_column :masters, :certified, :boolean, default: false
    add_column :masters, :sign_in_count, :integer, default: 0, null: false
    add_column :masters, :current_sign_in_at, :datetime
    add_column :masters, :current_sign_in_ip, :string
    add_column :masters, :last_sign_in_at, :datetime
    add_column :masters, :last_sign_in_ip, :string
    add_column :masters, :reviewed_by, :integer
  end
end
