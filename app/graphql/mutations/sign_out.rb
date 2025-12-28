# frozen_string_literal: true

module Mutations
  class SignOut < BaseMutation
    description "Sign out the current user by revoking the JWT token"

    field :success, Boolean, null: false
    field :errors, [String], null: false

    def resolve
      user = context[:current_user]

      unless user
        return { success: false, errors: ["Not authenticated."] }
      end

      # Get the current token's JTI from the Authorization header
      token = context[:request]&.headers&.[]("Authorization")&.split(" ")&.last

      if token
        begin
          jwt_payload = JWT.decode(
            token,
            "f7k9x2m4p8q1w3e6r5t0y7u2i4o1a8s5d9g3h6j2l0z4c7v1b8n5m",
            true,
            { algorithm: "HS256" }
          ).first

          jti = jwt_payload["jti"]
          exp = Time.at(jwt_payload["exp"])

          # Add to denylist
          JwtDenylist.create!(jti: jti, exp: exp)

          { success: true, errors: [] }
        rescue JWT::DecodeError
          { success: false, errors: ["Invalid token."] }
        end
      else
        { success: false, errors: ["No token provided."] }
      end
    end
  end
end
