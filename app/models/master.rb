class Master < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  has_many :registry_objects, dependent: :destroy
  has_many :traces, through: :registry_objects
  has_many :reviewed_objects, class_name: 'RegistryObject', foreign_key: 'reviewed_by', dependent: :nullify

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true

  # Роль администратора
  def admin?
    role == 'admin'
  end

  # Скоупы
  scope :admin, -> { where(role: 'admin') }
  scope :masters, -> { where(role: 'master') }

  # Ransack searchable attributes
  def self.ransackable_attributes(auth_object = nil)
    ["company", "created_at", "email", "id", "id_value", "name", "updated_at", "workshop_name", "role"]
  end

  def self.ransackable_associations(auth_object = nil)
    ["registry_objects", "traces", "reviewed_objects"]
  end
end
