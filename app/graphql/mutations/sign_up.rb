# frozen_string_literal: true

module Mutations
  class SignUp < BaseMutation
    description "Sign up a new user"

    argument :email, String, required: true
    argument :password, String, required: true
    argument :name, String, required: true
    argument :role, Types::RoleEnum, required: false

    field :user, Types::UserType, null: true
    field :token, String, null: true
    field :errors, [String], null: false

    def resolve(email:, password:, name:, role: "user")
      school = context[:current_school]

      unless school
        return { user: nil, token: nil, errors: ["School not found. Please access via subdomain."] }
      end

      unless school.active?
        return { user: nil, token: nil, errors: ["School is inactive."] }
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
        token = generate_jwt_token(user)
        { user: user, token: token, errors: [] }
      else
        { user: nil, token: nil, errors: user.errors.full_messages }
      end
    end

    private

    def generate_jwt_token(user)
      payload = {
        sub: user.id,
        jti: SecureRandom.uuid,
        exp: 24.hours.from_now.to_i,
        iat: Time.current.to_i,
        school_id: user.school_id
      }

      JWT.encode(
        payload,
        "f7k9x2m4p8q1w3e6r5t0y7u2i4o1a8s5d9g3h6j2l0z4c7v1b8n5m",
        "HS256"
      )
    end
  end
end
