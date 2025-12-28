# frozen_string_literal: true

module Mutations
  class SignIn < BaseMutation
    description "Sign in an existing user"

    argument :email, String, required: true
    argument :password, String, required: true

    field :user, Types::UserType, null: true
    field :token, String, null: true
    field :errors, [String], null: false

    def resolve(email:, password:)
      school = context[:current_school]

      unless school
        return { user: nil, token: nil, errors: ["School not found. Please access via subdomain."] }
      end

      unless school.active?
        return { user: nil, token: nil, errors: ["School is inactive."] }
      end

      user = User.unscoped.find_by(email: email.downcase, school_id: school.id)

      unless user
        return { user: nil, token: nil, errors: ["Invalid email or password."] }
      end

      unless user.active?
        return { user: nil, token: nil, errors: ["Your account is inactive."] }
      end

      unless user.valid_password?(password)
        return { user: nil, token: nil, errors: ["Invalid email or password."] }
      end

      token = generate_jwt_token(user)
      { user: user, token: token, errors: [] }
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
