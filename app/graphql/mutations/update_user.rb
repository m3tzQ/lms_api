# frozen_string_literal: true

module Mutations
  class UpdateUser < BaseMutation
    description "Update a user (admin for all, users can update themselves)"

    argument :id, ID, required: true
    argument :name, String, required: false
    argument :password, String, required: false
    argument :active, Boolean, required: false
    argument :role, Types::RoleEnum, required: false

    field :user, Types::UserType, null: true
    field :errors, [String], null: false

    def resolve(id:, name: nil, password: nil, active: nil, role: nil)
      current_user = context[:current_user]

      unless current_user
        return { user: nil, errors: ["Not authenticated."] }
      end

      user = User.find_by(id: id)

      unless user
        return { user: nil, errors: ["User not found."] }
      end

      ability = Ability.new(current_user)
      unless ability.can?(:update, user)
        return { user: nil, errors: ["Not authorized to update this user."] }
      end

      # Regular users can only update name and password
      if current_user.basic_user? && current_user.id == user.id
        user.name = name if name.present?
        user.password = password if password.present?
      else
        # Admins can update everything
        user.name = name if name.present?
        user.password = password if password.present?
        user.active = active unless active.nil?
        user.role = role if role.present?
      end

      if user.save
        { user: user, errors: [] }
      else
        { user: nil, errors: user.errors.full_messages }
      end
    end
  end
end
