# frozen_string_literal: true

class Ability
  include CanCan::Ability

  def initialize(user)
    return unless user

    # All authenticated users can read courses
    can :read, Course

    # Base user abilities
    can :read, User, id: user.id
    can :update, User, id: user.id
    can :read, Enrollment, user_id: user.id

    case user.role
    when "instructor"
      instructor_abilities(user)
    when "admin"
      admin_abilities(user)
    end
  end

  private

  def instructor_abilities(user)
    # Instructors can read all users and enrollments
    can :read, User
    can :read, Enrollment
    # Instructors can update courses
    can :update, Course
  end

  def admin_abilities(user)
    # Admins have full access within their school
    can :manage, User
    can :manage, Course
    can :manage, Enrollment
  end
end
