class AddIndicesToRegistryObjectsAndTraces < ActiveRecord::Migration[8.1]
  def change
    # Индексы для registry_objects
    add_index :registry_objects, :master_id unless index_exists?(:registry_objects, :master_id)
    add_index :registry_objects, :year unless index_exists?(:registry_objects, :year)
    add_index :registry_objects, :series unless index_exists?(:registry_objects, :series)
    add_index :registry_objects, :created_at unless index_exists?(:registry_objects, :created_at)

    # Индексы для traces
    add_index :traces, :registry_object_id unless index_exists?(:traces, :registry_object_id)
    add_index :traces, :status unless index_exists?(:traces, :status)
    add_index :traces, :verified_at unless index_exists?(:traces, :verified_at)

    # Индексы для masters
    add_index :masters, :email unless index_exists?(:masters, :email)
    add_index :masters, :company unless index_exists?(:masters, :company)
  end
end
