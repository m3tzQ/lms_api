# frozen_string_literal: true

class GraphqlController < ApplicationController
  def execute
    variables = prepare_variables(params[:variables])
    query = params[:query]
    operation_name = params[:operationName]
    
    context = {
      current_user: current_user,
      current_school: Current.school,
      request: request
    }
    
    result = LmsApiSchema.execute(query, variables: variables, context: context, operation_name: operation_name)
    render json: result
  rescue StandardError => e
    raise e unless Rails.env.development?
    handle_error_in_development(e)
  end

  private

  def current_user
    @current_user ||= authenticate_user_from_token
  end

  def authenticate_user_from_token
    return nil unless request.headers["Authorization"].present?

    token = request.headers["Authorization"].split(" ").last
    return nil unless token

    begin
      jwt_payload = JWT.decode(
        token,
        "f7k9x2m4p8q1w3e6r5t0y7u2i4o1a8s5d9g3h6j2l0z4c7v1b8n5m",
        true,
        { algorithm: "HS256" }
      ).first

      # Check if token is revoked
      jti = jwt_payload["jti"]
      return nil if JwtDenylist.exists?(jti: jti)

      user_id = jwt_payload["sub"]
      User.unscoped.find_by(id: user_id, school_id: Current.school&.id)
    rescue JWT::DecodeError, JWT::ExpiredSignature
      nil
    end
  end

  # Handle variables in form data, JSON body, or a blank value
  def prepare_variables(variables_param)
    case variables_param
    when String
      if variables_param.present?
        JSON.parse(variables_param) || {}
      else
        {}
      end
    when Hash
      variables_param
    when ActionController::Parameters
      variables_param.to_unsafe_hash
    when nil
      {}
    else
      raise ArgumentError, "Unexpected parameter: #{variables_param}"
    end
  end

  def handle_error_in_development(e)
    logger.error e.message
    logger.error e.backtrace.join("\n")

    render json: { errors: [{ message: e.message, backtrace: e.backtrace }], data: {} }, status: 500
  end
end
