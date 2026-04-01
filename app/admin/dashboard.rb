# frozen_string_literal: true
ActiveAdmin.register_page "Dashboard" do
  menu priority: 1, label: proc { I18n.t("active_admin.dashboard") }

  content title: proc { I18n.t("active_admin.dashboard") } do
    # Статистика
    columns do
      column do
        panel "Объекты в реестре", class: "text-center" do
          stat_number RegistryObject.count, class: "text-4xl font-bold text-indigo-600"
        end
      end
      column do
        panel "Мастера", class: "text-center" do
          stat_number Master.count, class: "text-4xl font-bold text-indigo-600"
        end
      end
      column do
        panel "Верификации", class: "text-center" do
          stat_number Trace.count, class: "text-4xl font-bold text-indigo-600"
        end
      end
    end

    # Последние объекты
    panel "Последние объекты в реестре" do
      table_for RegistryObject.order(created_at: :desc).limit(10) do
        column :registry_index
        column :name
        column :master
        column :series
        column :year
        column :unique_code do |obj|
          obj.formatted_unique_code
        end
        column :created_at
        column "" do |obj|
          link_to "Просмотр", admin_registry_object_path(obj)
        end
      end
    end

    # Последние мастера
    panel "Последние мастера" do
      table_for Master.order(created_at: :desc).limit(5) do
        column :name
        column :email
        column :company
        column :created_at
        column "" do |master|
          link_to "Просмотр", admin_master_path(master)
        end
      end
    end
  end

  # Helper для отображения чисел
  def stat_number(number, options = {})
    content_tag(:div, options.merge(class: "text-4xl font-bold text-indigo-600")) do
      number.to_s
    end
  end
end
