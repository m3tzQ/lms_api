# frozen_string_literal: true

module Types
  class EnrollmentType < Types::BaseObject
    description "An enrollment linking a user to a course"

    field :id, ID, null: false
    field :user, Types::UserType, null: false
    field :course, Types::CourseType, null: false
    field :school, Types::SchoolType, null: false
    field :created_at, GraphQL::Types::ISO8601DateTime, null: false
    field :updated_at, GraphQL::Types::ISO8601DateTime, null: false

    def user
      # Get the user, ensuring they belong to the same school
      User.unscoped.find_by(id: object.user_id, school_id: object.school_id)
    end

    def course
      # Get the course, ensuring it belongs to the same school
      Course.unscoped.find_by(id: object.course_id, school_id: object.school_id)
    end
  end
end
