class Master < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  has_many :registry_objects, dependent: :destroy
  has_many :traces, through: :registry_objects

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true
end
