# frozen_string_literal: true

module Types
  class CourseType < Types::BaseObject
    description "A course in the LMS system"

    field :id, ID, null: false
    field :title, String, null: false
    field :description, String, null: true
    field :school, Types::SchoolType, null: false
    field :enrollments, [Types::EnrollmentType], null: false
    field :enrolled_users, [Types::UserType], null: false
    field :created_at, GraphQL::Types::ISO8601DateTime, null: false
    field :updated_at, GraphQL::Types::ISO8601DateTime, null: false

    def enrollments
      # Only show enrollments for this course within the same school
      Enrollment.unscoped.where(course_id: object.id, school_id: object.school_id)
    end

    def enrolled_users
      # Get users enrolled in this course, scoped to the same school
      user_ids = Enrollment.unscoped.where(course_id: object.id, school_id: object.school_id).pluck(:user_id)
      User.unscoped.where(id: user_ids, school_id: object.school_id)
    end
  end
end
