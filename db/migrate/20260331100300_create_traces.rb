class CreateTraces < ActiveRecord::Migration[8.1]
  def change
    create_table :traces do |t|
      t.string :registry_index
      t.string :status
      t.references :registry_object, null: false, foreign_key: { to_table: :registry_objects }
      t.datetime :verified_at

      t.timestamps
    end
  end
end
