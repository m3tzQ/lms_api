# frozen_string_literal: true

module Mutations
  class DeleteCourse < BaseMutation
    description "Delete a course (admin only)"

    argument :id, ID, required: true

    field :success, Boolean, null: false
    field :errors, [String], null: false

    def resolve(id:)
      user = context[:current_user]

      unless user
        return { success: false, errors: ["Not authenticated."] }
      end

      course = Course.find_by(id: id)

      unless course
        return { success: false, errors: ["Course not found."] }
      end

      ability = Ability.new(user)
      unless ability.can?(:destroy, course)
        return { success: false, errors: ["Not authorized to delete this course."] }
      end

      if course.destroy
        { success: true, errors: [] }
      else
        { success: false, errors: course.errors.full_messages }
      end
    end
  end
end
