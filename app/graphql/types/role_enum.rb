# frozen_string_literal: true

module Types
  class RoleEnum < Types::BaseEnum
    value "USER", "Basic user role", value: "user"
    value "INSTRUCTOR", "Instructor role", value: "instructor"
    value "ADMIN", "Admin role", value: "admin"
  end
end
