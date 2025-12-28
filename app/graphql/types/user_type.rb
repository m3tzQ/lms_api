# frozen_string_literal: true

module Types
  class UserType < Types::BaseObject
    description "A user in the LMS system"

    field :id, ID, null: false
    field :email, String, null: false
    field :name, String, null: true
    field :role, Types::RoleEnum, null: false
    field :active, Boolean, null: false
    field :school, Types::SchoolType, null: false
    field :enrollments, [Types::EnrollmentType], null: false
    field :enrolled_courses, [Types::CourseType], null: false
    field :created_at, GraphQL::Types::ISO8601DateTime, null: false
    field :updated_at, GraphQL::Types::ISO8601DateTime, null: false

    def enrollments
      # Only show enrollments for this user within the same school
      Enrollment.unscoped.where(user_id: object.id, school_id: object.school_id)
    end

    def enrolled_courses
      # Get courses this user is enrolled in, scoped to the same school
      course_ids = Enrollment.unscoped.where(user_id: object.id, school_id: object.school_id).pluck(:course_id)
      Course.unscoped.where(id: course_ids, school_id: object.school_id)
    end
  end
end
