# frozen_string_literal: true

module Types
  class SchoolType < Types::BaseObject
    description "A school (tenant) in the LMS system"

    field :id, ID, null: false
    field :name, String, null: false
    field :subdomain, String, null: false
    field :active, Boolean, null: false
    field :created_at, GraphQL::Types::ISO8601DateTime, null: false
    field :updated_at, GraphQL::Types::ISO8601DateTime, null: false
  end
end
