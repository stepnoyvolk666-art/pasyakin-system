class CreateMasters < ActiveRecord::Migration[8.1]
  def change
    create_table :masters do |t|
      t.string :name
      t.string :email
      t.string :company

      t.timestamps
    end
  end
end
