ActiveAdmin.register Trace do
  permit_params :registry_index, :status, :registry_object_id, :verified_at

  actions :all, except: []

  # Фильтры
  filter :registry_index
  filter :status
  filter :registry_object
  filter :verified_at
  filter :created_at

  # Список записей
  index do
    selectable_column
    id_column
    column :registry_index
    column :status do |trace|
      status_tag trace.status, class: trace.status&.downcase
    end
    column :registry_object
    column :verified_at
    column :created_at
    actions
  end

  # Детальный просмотр
  show do
    attributes_table_for(resource) do
      row :id
      row :registry_index
      row :status
      row :registry_object
      row :verified_at
      row :created_at
      row :updated_at
    end
  end

  # Форма редактирования
  form do |f|
    f.semantic_errors(*f.object.errors.attribute_names)
    f.inputs do
      f.input :registry_index
      f.input :status, as: :select, collection: %w[APPROVED PENDING REJECTED]
      f.input :registry_object
      f.input :verified_at
    end
    f.actions
  end
end
