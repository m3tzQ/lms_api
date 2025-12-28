# frozen_string_literal: true

class Enrollment < ApplicationRecord
  # Associations
  belongs_to :school
  belongs_to :user
  belongs_to :course

  # Validations
  validates :user_id, uniqueness: { scope: :course_id, message: "is already enrolled in this course" }

  # Default scope to current school
  default_scope { where(school_id: Current.school&.id) if Current.school }

  # Scopes
  scope :unscoped_all, -> { unscope(:where) }
end
