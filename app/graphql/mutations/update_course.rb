# frozen_string_literal: true

module Mutations
  class UpdateCourse < BaseMutation
    description "Update an existing course (admin or instructor)"

    argument :id, ID, required: true
    argument :title, String, required: false
    argument :description, String, required: false

    field :course, Types::CourseType, null: true
    field :errors, [String], null: false

    def resolve(id:, title: nil, description: nil)
      user = context[:current_user]

      unless user
        return { course: nil, errors: ["Not authenticated."] }
      end

      course = Course.find_by(id: id)

      unless course
        return { course: nil, errors: ["Course not found."] }
      end

      ability = Ability.new(user)
      unless ability.can?(:update, course)
        return { course: nil, errors: ["Not authorized to update this course."] }
      end

      course.title = title if title.present?
      course.description = description if description.present?

      if course.save
        { course: course, errors: [] }
      else
        { course: nil, errors: course.errors.full_messages }
      end
    end
  end
end
