class Trace < ApplicationRecord
  belongs_to :registry_object

  validates :registry_index, presence: true, uniqueness: true
  validates :status, inclusion: { in: %w[APPROVED PENDING REJECTED] }

  before_validation :set_registry_index_from_object

  private

  def set_registry_index_from_object
    self.registry_index ||= registry_object&.registry_index
  end

  # Ransack searchable attributes
  def self.ransackable_attributes(auth_object = nil)
    ["created_at", "id", "id_value", "registry_index", "registry_object_id", "status", "updated_at", "verified_at"]
  end

  def self.ransackable_associations(auth_object = nil)
    ["registry_object"]
  end
end
