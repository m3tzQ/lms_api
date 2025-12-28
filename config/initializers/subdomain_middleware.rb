# frozen_string_literal: true

# Require the middleware before using it
require_relative "../../app/middleware/subdomain_middleware"

# Register subdomain middleware for multi-tenancy
Rails.application.config.middleware.use SubdomainMiddleware
