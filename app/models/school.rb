# frozen_string_literal: true

class School < ApplicationRecord
  has_many :users, dependent: :destroy
  has_many :courses, dependent: :destroy
  has_many :enrollments, dependent: :destroy

  validates :name, presence: true, length: { minimum: 2 }
  validates :subdomain,
            presence: true,
            uniqueness: { case_sensitive: false },
            length: { minimum: 3, maximum: 20 },
            format: { with: /\A[a-z0-9]+\z/, message: "must be lowercase alphanumeric only" }

  before_validation :normalize_subdomain

  private

  def normalize_subdomain
    self.subdomain = subdomain.to_s.downcase.strip if subdomain.present?
  end
end
