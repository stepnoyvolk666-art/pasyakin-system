ActiveAdmin.register RegistryObject do
  permit_params :name, :master_id, :origin, :material, :year, :series, :registry_index, :photo, :unique_code, :moderation_status, :admin_comment

  actions :all, except: []

  # Фильтры
  filter :registry_index
  filter :name
  filter :master
  filter :series
  filter :year
  filter :unique_code
  filter :moderation_status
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
    column :moderation_status do |obj|
      status_tag(obj.moderation_status, class: obj.moderation_status)
    end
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
      row :moderation_status do
        status_tag(resource.moderation_status, class: resource.moderation_status)
      end
      row :admin_comment
      row :reviewed_by_master
      row :reviewed_at
      row :unique_code do
        resource.formatted_unique_code
      end
      row :photo do
        image_tag resource.photo, width: 200 if resource.photo.present?
      end
      row :created_at
      row :updated_at
    end

    panel "Модерация" do
      if resource.pending_review?
        div do
          para "Объект ожидает модерации"
          para link_to("✅ Одобрить и разместить в реестре", approve_admin_registry_object_path(resource), method: :post, class: "button")
          para link_to("❌ Отклонить с комментарием", reject_admin_registry_object_path(resource), method: :post, class: "button")
        end
      elsif resource.approved?
        para "✅ Объект размещен в реестре"
        if resource.certificate_pdf.attached?
          para "Сертификат сгенерирован и хранится в S3/MinIO"
          para link_to("📄 Скачать сертификат (из хранилища)", Rails.application.routes.url_helpers.rails_blob_url(resource.certificate_pdf, only_path: true), class: "button", target: "_blank")
        else
          para link_to("📄 Скачать сертификат", download_certificate_trace_path(resource.registry_index), class: "button")
        end
        # Кнопка перегенерации
        para link_to("🔄 Перегенерировать сертификат", regenerate_certificate_admin_registry_object_path(resource), method: :post, class: "button")
      elsif resource.rejected?
        para "❌ Объект отклонен"
        para "Комментарий администратора: #{resource.admin_comment}" if resource.admin_comment.present?
        para link_to("Вернуть на модерацию", reset_moderation_admin_registry_object_path(resource), method: :post, class: "button")
      end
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
    f.inputs "Модерация" do
      f.input :moderation_status, as: :select, collection: RegistryObject::MODERATION_STATUSES
      f.input :admin_comment, as: :text
    end
    f.actions
  end

  # Действия модерации
  member_action :approve, method: :post do
    # Находим admin master или используем первого админа
    admin_user = Master.admin.first || Master.first
    resource.approve!(admin_user)
    redirect_to admin_registry_object_path(resource), notice: "Объект одобрен и размещен в реестре"
  end

  member_action :reject, method: :post do
    comment = params[:admin_comment] || "Объект отклонен администратором"
    admin_user = Master.admin.first || Master.first
    resource.reject!(admin_user, comment)
    redirect_to admin_registry_object_path(resource), notice: "Объект отклонен"
  end

  member_action :reset_moderation, method: :post do
    resource.pending_review!
    redirect_to admin_registry_object_path(resource), notice: "Модерация сброшена"
  end

  member_action :regenerate_certificate, method: :post do
    resource.generate_and_store_certificate
    redirect_to admin_registry_object_path(resource), notice: "Сертификат перегенерирован"
  end

  action_item :approve, only: :show, if: -> { resource.pending_review? } do
    link_to "✅ Одобрить", approve_admin_registry_object_path(resource), method: :post
  end

  action_item :reject, only: :show, if: -> { resource.pending_review? } do
    link_to "❌ Отклонить", reject_admin_registry_object_path(resource), method: :post
  end

  action_item :reset, only: :show, if: -> { resource.rejected? } do
    link_to "🔄 Сбросить модерацию", reset_moderation_admin_registry_object_path(resource), method: :post
  end

  action_item :regenerate_cert, only: :show, if: -> { resource.approved? } do
    link_to "🔄 Перегенерировать сертификат", regenerate_certificate_admin_registry_object_path(resource), method: :post
  end

  # Кнопка действия "Скачать сертификат"
  member_action :certificate, method: :get do
    @object = resource
    send_data CertificateGenerator.new(@object).generate_pdf.render,
              filename: "certificate-#{@object.registry_index}.pdf",
              type: "application/pdf",
              disposition: "attachment"
  end

  action_item :certificate, only: :show, if: -> { resource.approved? } do
    link_to "Скачать сертификат", certificate_admin_registry_object_path(resource)
  end
end
