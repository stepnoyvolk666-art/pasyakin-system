# frozen_string_literal: true
ActiveAdmin.register_page "Dashboard" do
  menu priority: 1, label: proc { I18n.t("active_admin.dashboard") }

  content title: proc { I18n.t("active_admin.dashboard") } do
    # Статистика
    div class: "dashboard-stats" do
      div class: "stat-card" do
        h3 "Объекты в реестре"
        div RegistryObject.count, class: "stat-number"
      end
      div class: "stat-card" do
        h3 "Мастера"
        div Master.count, class: "stat-number"
      end
      div class: "stat-card" do
        h3 "Верификации"
        div Trace.count, class: "stat-number"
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
end
