class RegistryObject < ApplicationRecord
  belongs_to :master
  has_one :trace, dependent: :destroy
  
  # Active Storage для загрузки фото в MinIO
  has_one_attached :photo_file

  validates :name, presence: true
  validates :registry_index, presence: true, uniqueness: true
  validates :unique_code, uniqueness: true, allow_nil: true

  before_create :generate_unique_code

  scope :by_master, ->(master_id) { where(master_id: master_id) }
  scope :by_year, ->(year) { where(year: year) }
  scope :by_series, ->(series) { where(series: series) }

  # Ransack searchable attributes
  def self.ransackable_attributes(auth_object = nil)
    ["created_at", "id", "id_value", "master_id", "material", "name", "origin", "photo", "registry_index", "series", "unique_code", "updated_at", "year"]
  end

  def self.ransackable_associations(auth_object = nil)
    ["master", "trace"]
  end

  # Форматированный уникальный код с префиксом
  def formatted_unique_code
    unique_code ? "PSY-#{unique_code}" : nil
  end
  
  # URL фото (либо из photo_file, либо из photo URL)
  def photo_url
    if photo_file.attached?
      Rails.application.routes.url_helpers.rails_blob_url(photo_file, only_path: true)
    elsif photo.present?
      photo
    else
      nil
    end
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
