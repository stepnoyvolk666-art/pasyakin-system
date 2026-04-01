class RegistryObject < ApplicationRecord
  belongs_to :master
  has_one :trace, dependent: :destroy

  validates :name, presence: true
  validates :registry_index, presence: true, uniqueness: true
  validates :unique_code, uniqueness: true, allow_nil: true

  before_create :generate_unique_code

  scope :by_master, ->(master_id) { where(master_id: master_id) }
  scope :by_year, ->(year) { where(year: year) }
  scope :by_series, ->(series) { where(series: series) }

  # Форматированный уникальный код с префиксом
  def formatted_unique_code
    unique_code ? "PSY-#{unique_code}" : nil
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
