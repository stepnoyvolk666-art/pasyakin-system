class AddModerationToRegistryObjects < ActiveRecord::Migration[8.1]
  def change
    add_column :registry_objects, :moderation_status, :string, default: 'pending_review'
    add_column :registry_objects, :admin_comment, :text
    add_column :registry_objects, :reviewed_by, :integer
    add_column :registry_objects, :reviewed_at, :datetime

    add_index :registry_objects, :moderation_status
  end
end
