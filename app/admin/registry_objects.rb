ActiveAdmin.register RegistryObject do
  permit_params :name, :master_id, :origin, :material, :year, :series, :registry_index, :photo, :unique_code

  actions :all, except: []

  # Фильтры
  filter :registry_index
  filter :name
  filter :master
  filter :series
  filter :year
  filter :unique_code
  filter :created_at

  # Список записей
  index do
    selectable_column
    id_column
    column :registry_index
    column :name
    column :master
    column :series
    column :year
    column :unique_code do |obj|
      obj.formatted_unique_code
    end
    column :created_at
    column :updated_at
    actions
  end

  # Детальный просмотр
  show do
    attributes_table_for(resource) do
      row :id
      row :registry_index
      row :name
      row :master
      row :origin
      row :material
      row :year
      row :series
      row :unique_code do
        resource.formatted_unique_code
      end
      row :photo do
        image_tag resource.photo, width: 200 if resource.photo.present?
      end
      row :created_at
      row :updated_at
    end

    panel "Сертификат" do
      para "Скачайте PDF сертификат для этого объекта:"
      para link_to("Скачать сертификат", download_certificate_trace_path(resource.registry_index), class: "button")
    end

    panel "QR-код для верификации" do
      para "QR-код ссылается на: https://pasyakin-system.stepnoy-volk.ru/registry/#{resource.registry_index}"
    end
  end

  # Форма редактирования
  form do |f|
    f.semantic_errors(*f.object.errors.attribute_names)
    f.inputs "Информация об объекте" do
      f.input :registry_index
      f.input :name
      f.input :master
      f.input :origin
      f.input :material
      f.input :year
      f.input :series
      f.input :photo, as: :string
    end
    f.inputs "Уникальный код" do
      f.input :unique_code, hint: "Генерируется автоматически при создании"
    end
    f.actions
  end

  # Кнопка действия "Скачать сертификат"
  member_action :certificate, method: :get do
    @object = resource
    send_data CertificateGenerator.new(@object).generate_pdf.render,
              filename: "certificate-#{@object.registry_index}.pdf",
              type: "application/pdf",
              disposition: "attachment"
  end

  action_item :certificate, only: :show do
    link_to "Скачать сертификат", certificate_admin_registry_object_path(resource)
  end
end
