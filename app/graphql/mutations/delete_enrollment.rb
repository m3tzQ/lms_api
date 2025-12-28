# frozen_string_literal: true

module Mutations
  class DeleteEnrollment < BaseMutation
    description "Delete an enrollment (admin only)"

    argument :id, ID, required: true

    field :success, Boolean, null: false
    field :errors, [String], null: false

    def resolve(id:)
      user = context[:current_user]

      unless user
        return { success: false, errors: ["Not authenticated."] }
      end

      enrollment = Enrollment.find_by(id: id)

      unless enrollment
        return { success: false, errors: ["Enrollment not found."] }
      end

      ability = Ability.new(user)
      unless ability.can?(:destroy, enrollment)
        return { success: false, errors: ["Not authorized to delete this enrollment."] }
      end

      if enrollment.destroy
        { success: true, errors: [] }
      else
        { success: false, errors: enrollment.errors.full_messages }
      end
    end
  end
end
