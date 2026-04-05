ActiveAdmin.register Master do
  permit_params :name, :email, :company, :password, :password_confirmation

  actions :all, except: []

  # Фильтры
  filter :email
  filter :name
  filter :company
  filter :created_at

  # Список записей
  index do
    selectable_column
    id_column
    column :name
    column :email
    column :company
    column :created_at
    column :registry_objects_count do |master|
      master.registry_objects.count
    end
    actions
  end

  # Детальный просмотр
  show do
    attributes_table_for(resource) do
      row :id
      row :name
      row :email
      row :company
      row :created_at
      row :updated_at
    end

    panel "Объекты в реестре" do
      table_for resource.registry_objects do
        column :id
        column :registry_index
        column :name
        column :series
        column :year
        column :unique_code do |obj|
          obj.formatted_unique_code
        end
        column "" do |obj|
          link_to "Просмотр", admin_registry_object_path(obj)
        end
      end
    end
  end

  # Форма редактирования
  form do |f|
    f.semantic_errors(*f.object.errors.attribute_names)
    f.inputs "Информация о мастере" do
      f.input :name
      f.input :email
      f.input :company
    end
    f.inputs "Пароль" do
      f.input :password, required: false, hint: "Оставьте пустым, чтобы не менять"
      f.input :password_confirmation
    end
    f.actions
  end
end
