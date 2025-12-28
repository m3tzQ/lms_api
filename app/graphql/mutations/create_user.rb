# frozen_string_literal: true

module Mutations
  class CreateUser < BaseMutation
    description "Create a new user (admin only)"

    argument :email, String, required: true
    argument :password, String, required: true
    argument :name, String, required: true
    argument :role, Types::RoleEnum, required: false

    field :user, Types::UserType, null: true
    field :errors, [String], null: false

    def resolve(email:, password:, name:, role: "user")
      current_user = context[:current_user]
      school = context[:current_school]

      unless current_user
        return { user: nil, errors: ["Not authenticated."] }
      end

      ability = Ability.new(current_user)
      unless ability.can?(:create, User)
        return { user: nil, errors: ["Not authorized to create users."] }
      end

      user = User.new(
        email: email,
        password: password,
        name: name,
        role: role,
        school: school,
        active: true
      )

      if user.save
        { user: user, errors: [] }
      else
        { user: nil, errors: user.errors.full_messages }
      end
    end
  end
end
