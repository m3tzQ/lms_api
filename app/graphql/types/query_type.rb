# frozen_string_literal: true

module Types
  class QueryType < Types::BaseObject
    field :node, Types::NodeType, null: true, description: "Fetches an object given its ID." do
      argument :id, ID, required: true, description: "ID of the object."
    end

    def node(id:)
      context.schema.object_from_id(id, context)
    end

    field :nodes, [Types::NodeType, null: true], null: true, description: "Fetches a list of objects given a list of IDs." do
      argument :ids, [ID], required: true, description: "IDs of the objects."
    end

    def nodes(ids:)
      ids.map { |id| context.schema.object_from_id(id, context) }
    end

    # Current User
    field :current_user, Types::UserType, null: true, description: "Get the currently authenticated user"

    def current_user
      context[:current_user]
    end

    # Users
    field :users, [Types::UserType], null: false, description: "List all users (admin/instructor: all, user: only self)"

    def users
      user = context[:current_user]
      return [] unless user

      ability = Ability.new(user)
      if ability.can?(:read, User)
        if user.admin? || user.instructor?
          User.all
        else
          User.where(id: user.id)
        end
      else
        []
      end
    end

    field :user, Types::UserType, null: true, description: "Get a user by ID" do
      argument :id, ID, required: true
    end

    def user(id:)
      current_user = context[:current_user]
      return nil unless current_user

      user = User.find_by(id: id)
      return nil unless user

      ability = Ability.new(current_user)
      ability.can?(:read, user) ? user : nil
    end

    # Courses
    field :courses, [Types::CourseType], null: false, description: "List all courses"

    def courses
      user = context[:current_user]
      return [] unless user

      ability = Ability.new(user)
      ability.can?(:read, Course) ? Course.all : []
    end

    field :course, Types::CourseType, null: true, description: "Get a course by ID" do
      argument :id, ID, required: true
    end

    def course(id:)
      user = context[:current_user]
      return nil unless user

      course = Course.find_by(id: id)
      return nil unless course

      ability = Ability.new(user)
      ability.can?(:read, course) ? course : nil
    end

    # Enrollments
    field :enrollments, [Types::EnrollmentType], null: false, description: "List enrollments (admin/instructor: all, user: own)"

    def enrollments
      user = context[:current_user]
      return [] unless user

      ability = Ability.new(user)
      if ability.can?(:read, Enrollment)
        if user.admin? || user.instructor?
          Enrollment.all
        else
          Enrollment.where(user_id: user.id)
        end
      else
        []
      end
    end

    field :enrollment, Types::EnrollmentType, null: true, description: "Get an enrollment by ID" do
      argument :id, ID, required: true
    end

    def enrollment(id:)
      user = context[:current_user]
      return nil unless user

      enrollment = Enrollment.find_by(id: id)
      return nil unless enrollment

      ability = Ability.new(user)
      ability.can?(:read, enrollment) ? enrollment : nil
    end
  end
end
