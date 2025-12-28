# frozen_string_literal: true

# Thread-safe storage for current tenant context
class Current < ActiveSupport::CurrentAttributes
  attribute :school
  attribute :user
end
