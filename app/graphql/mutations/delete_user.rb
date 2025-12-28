# frozen_string_literal: true

module Mutations
  class DeleteUser < BaseMutation
    description "Delete a user (admin only)"

    argument :id, ID, required: true

    field :success, Boolean, null: false
    field :errors, [String], null: false

    def resolve(id:)
      current_user = context[:current_user]

      unless current_user
        return { success: false, errors: ["Not authenticated."] }
      end

      user = User.find_by(id: id)

      unless user
        return { success: false, errors: ["User not found."] }
      end

      ability = Ability.new(current_user)
      unless ability.can?(:destroy, user)
        return { success: false, errors: ["Not authorized to delete this user."] }
      end

      if user.destroy
        { success: true, errors: [] }
      else
        { success: false, errors: user.errors.full_messages }
      end
    end
  end
end
