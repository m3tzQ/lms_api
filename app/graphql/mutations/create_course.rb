# frozen_string_literal: true

module Mutations
  class CreateCourse < BaseMutation
    description "Create a new course (admin only)"

    argument :title, String, required: true
    argument :description, String, required: false

    field :course, Types::CourseType, null: true
    field :errors, [String], null: false

    def resolve(title:, description: nil)
      user = context[:current_user]
      school = context[:current_school]

      unless user
        return { course: nil, errors: ["Not authenticated."] }
      end

      ability = Ability.new(user)
      unless ability.can?(:create, Course)
        return { course: nil, errors: ["Not authorized to create courses."] }
      end

      course = Course.new(
        title: title,
        description: description,
        school: school
      )

      if course.save
        { course: course, errors: [] }
      else
        { course: nil, errors: course.errors.full_messages }
      end
    end
  end
end
