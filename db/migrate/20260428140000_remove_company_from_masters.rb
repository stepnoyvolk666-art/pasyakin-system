class RemoveCompanyFromMasters < ActiveRecord::Migration[8.1]
  def change
    remove_column :masters, :company, :string
  end
end
