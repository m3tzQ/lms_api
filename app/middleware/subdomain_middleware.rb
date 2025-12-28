# frozen_string_literal: true

# Rack middleware to extract subdomain from request and set current school context
class SubdomainMiddleware
  def initialize(app)
    @app = app
  end

  def call(env)
    request = ActionDispatch::Request.new(env)
    subdomain = extract_subdomain(request.host)

    if subdomain.present?
      school = School.find_by(subdomain: subdomain)

      if school.nil?
        return [404, { "Content-Type" => "application/json" }, [{ error: "School not found" }.to_json]]
      end

      unless school.active?
        return [403, { "Content-Type" => "application/json" }, [{ error: "School is inactive" }.to_json]]
      end

      Current.school = school
    end

    @app.call(env)
  ensure
    Current.reset
  end

  private

  def extract_subdomain(host)
    return nil if host.blank?

    # Handle localhost with subdomain (e.g., school1.localhost)
    parts = host.split(".")

    # For development: school1.localhost or school1.localhost:3000
    if parts.length >= 2 && (parts.last == "localhost" || parts.last.start_with?("localhost:"))
      return parts.first if parts.first != "www" && parts.first != "api"
    end

    # For production: school1.lms.com
    if parts.length >= 3
      return parts.first if parts.first != "www" && parts.first != "api"
    end

    nil
  end
end
