# frozen_string_literal: true

class User < ApplicationRecord
  # Include default devise modules
  devise :database_authenticatable, :registerable,
         :recoverable, :validatable,
         :jwt_authenticatable, jwt_revocation_strategy: JwtDenylist

  # Associations
  belongs_to :school
  has_many :enrollments, dependent: :destroy
  has_many :enrolled_courses, through: :enrollments, source: :course

  # Role enum
  enum :role, { user: 0, instructor: 1, admin: 2 }

  # Validations
  validates :email, presence: true, uniqueness: { scope: :school_id, case_sensitive: false }
  validates :password, length: { minimum: 8 }, if: -> { password.present? }
  validates :role, presence: true, inclusion: { in: roles.keys }

  # Default scope to current school
  default_scope { where(school_id: Current.school&.id) if Current.school }

  # Scopes
  scope :unscoped_all, -> { unscope(:where) }

  def admin?
    role == "admin"
  end

  def instructor?
    role == "instructor"
  end

  def basic_user?
    role == "user"
  end
end
