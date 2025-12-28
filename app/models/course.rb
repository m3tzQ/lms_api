# frozen_string_literal: true

class Course < ApplicationRecord
  # Associations
  belongs_to :school
  has_many :enrollments, dependent: :destroy
  has_many :enrolled_users, through: :enrollments, source: :user

  # Validations
  validates :title, presence: true, length: { minimum: 3 }

  # Default scope to current school
  default_scope { where(school_id: Current.school&.id) if Current.school }

  # Scopes
  scope :unscoped_all, -> { unscope(:where) }
end
