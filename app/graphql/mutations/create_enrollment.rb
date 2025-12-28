# frozen_string_literal: true

module Mutations
  class CreateEnrollment < BaseMutation
    description "Create a new enrollment (admin only)"

    argument :user_id, ID, required: true
    argument :course_id, ID, required: true

    field :enrollment, Types::EnrollmentType, null: true
    field :errors, [String], null: false

    def resolve(user_id:, course_id:)
      current_user = context[:current_user]
      school = context[:current_school]

      unless current_user
        return { enrollment: nil, errors: ["Not authenticated."] }
      end

      ability = Ability.new(current_user)
      unless ability.can?(:create, Enrollment)
        return { enrollment: nil, errors: ["Not authorized to create enrollments."] }
      end

      user = User.find_by(id: user_id)
      unless user
        return { enrollment: nil, errors: ["User not found."] }
      end

      course = Course.find_by(id: course_id)
      unless course
        return { enrollment: nil, errors: ["Course not found."] }
      end

      enrollment = Enrollment.new(
        user: user,
        course: course,
        school: school
      )

      if enrollment.save
        { enrollment: enrollment, errors: [] }
      else
        { enrollment: nil, errors: enrollment.errors.full_messages }
      end
    end
  end
end
