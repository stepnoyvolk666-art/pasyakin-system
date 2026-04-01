class Trace < ApplicationRecord
  belongs_to :registry_object

  validates :registry_index, presence: true, uniqueness: true
  validates :status, inclusion: { in: %w[APPROVED PENDING REJECTED] }

  before_validation :set_registry_index_from_object

  private

  def set_registry_index_from_object
    self.registry_index ||= registry_object&.registry_index
  end
end
