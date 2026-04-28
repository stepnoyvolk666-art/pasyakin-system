class RegistryObject < ApplicationRecord
  belongs_to :master
  has_one :trace, dependent: :destroy

  # Active Storage для загрузки фото в MinIO
  has_many_attached :photo_files
  has_one_attached :certificate_pdf

  validates :name, presence: true
  validates :registry_index, presence: true, uniqueness: true
  validates :unique_code, uniqueness: true, allow_nil: true

  before_create :generate_unique_code

  # Статусы модерации
  MODERATION_STATUSES = %w[pending_review approved rejected].freeze

  enum :moderation_status, {
    pending_review: 'pending_review',
    approved: 'approved',
    rejected: 'rejected'
  }

  belongs_to :reviewed_by_master, class_name: 'Master', optional: true, foreign_key: :reviewed_by

  # Скоупы для фильтрации
  scope :pending_review, -> { where(moderation_status: 'pending_review') }
  scope :approved, -> { where(moderation_status: 'approved') }
  scope :rejected, -> { where(moderation_status: 'rejected') }

  # Ransack searchable attributes
  def self.ransackable_attributes(auth_object = nil)
    ["created_at", "id", "id_value", "master_id", "material", "name", "origin", "photo", "registry_index", "series", "unique_code", "updated_at", "year", "moderation_status", "admin_comment", "reviewed_by", "reviewed_at"]
  end

  def self.ransackable_associations(auth_object = nil)
    ["master", "trace", "reviewed_by_master", "photo_files_attachments"]
  end

  # Форматированный уникальный код с префиксом
  def formatted_unique_code
    unique_code ? "PSY-#{unique_code}" : nil
  end

  # URL первого фото (для обратной совместимости)
  def photo_url
    if photo_files.attached?
      Rails.application.routes.url_helpers.rails_storage_proxy_url(photo_files.first, only_path: true)
    else
      nil
    end
  end

  # URL фото с ресайзом для паспорта (165x170)
  def photo_url_passport
    return nil unless photo_files.attached?
    Rails.application.routes.url_helpers.rails_storage_proxy_url(
      photo_files.first,
      only_path: true,
      variant: { resize_to_fill: [165, 170] }
    )
  end

  # URL фото с ресайзом
  def photo_url_variant(variant = :thumb)
    return nil unless photo_files.attached?
    file = photo_files.first
    case variant
    when :thumb
      Rails.application.routes.url_helpers.rails_storage_proxy_url(file, only_path: true, variant: { resize_to_fill: [400, 300] })
    when :medium
      Rails.application.routes.url_helpers.rails_storage_proxy_url(file, only_path: true, variant: { resize_to_limit: [800, 600] })
    when :large
      Rails.application.routes.url_helpers.rails_storage_proxy_url(file, only_path: true, variant: { resize_to_limit: [1200, 900] })
    else
      Rails.application.routes.url_helpers.rails_storage_proxy_url(file, only_path: true)
    end
  end

  # Все URL фото с ресайзом
  def photo_urls(variant = :thumb)
    urls = []
    return urls unless photo_files.attached?
    photo_files.each do |file|
      case variant
      when :thumb
        urls << Rails.application.routes.url_helpers.rails_storage_proxy_url(file, only_path: true, variant: { resize_to_fill: [400, 300] })
      when :medium
        urls << Rails.application.routes.url_helpers.rails_storage_proxy_url(file, only_path: true, variant: { resize_to_limit: [800, 600] })
      when :large
        urls << Rails.application.routes.url_helpers.rails_storage_proxy_url(file, only_path: true, variant: { resize_to_limit: [1200, 900] })
      else
        urls << Rails.application.routes.url_helpers.rails_storage_proxy_url(file, only_path: true)
      end
    end
    urls
  end

  def has_photos?
    photo_files.attached?
  end

  # Методы для модерации
  def approve!(admin_master = nil)
    transaction do
      update!(
        moderation_status: 'approved',
        reviewed_by: admin_master&.id,
        reviewed_at: Time.current
      )
      # Создаем или обновляем TRACE запись
      if trace.present?
        trace.update!(status: 'APPROVED', verified_at: Time.current)
      else
        create_trace(status: 'APPROVED', verified_at: Time.current)
      end
      # Не генерируем PDF автоматически — Prawn не поддерживает кириллицу без внешних шрифтов
      # PDF генерируется on-demand при скачивании
    end
  end

  def reject!(admin_master = nil, comment = nil)
    transaction do
      update!(
        moderation_status: 'rejected',
        reviewed_by: admin_master&.id,
        reviewed_at: Time.current,
        admin_comment: comment
      )
      # Удаляем TRACE запись если была
      trace&.destroy
    end
  end

  def pending_review!
    update!(
      moderation_status: 'pending_review',
      reviewed_by: nil,
      reviewed_at: nil,
      admin_comment: nil
    )
    trace&.destroy
  end

  def approved_for_registry?
    approved?
  end

  # Генерация и сохранение PDF сертификата
  def generate_and_store_certificate
    return unless approved?

    generator = CertificateGenerator.new(self)
    pdf_data = generator.generate_pdf.render

    # Удаляем старый если есть
    certificate_pdf.purge if certificate_pdf.attached?

    # Прикрепляем новый PDF — явно указываем сервис minio
    certificate_pdf.attach(
      io: StringIO.new(pdf_data),
      filename: "certificate-#{registry_index}.pdf",
      content_type: 'application/pdf',
      identify: false,
      service_name: :minio
    )
  end

  # Перегенерация сертификата для старых объектов
  def regenerate_certificate!
    # Удаляем старый сертификат независимо от сервиса
    certificate_pdf.purge if certificate_pdf.attached?

    # Генерируем новый с правильным сервисом
    generate_and_store_certificate
  end

  private

  def generate_unique_code
    return if unique_code.present?

    self.unique_code = generate_code
    while RegistryObject.exists?(unique_code: unique_code)
      self.unique_code = generate_code
    end
  end

  def generate_code
    # Формат: YYYY + 8 символов (буквы + цифры)
    year_part = Time.current.year
    random_part = SecureRandom.alphanumeric(8).upcase
    "#{year_part}#{random_part}"
  end
end
