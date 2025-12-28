# frozen_string_literal: true

# Clear existing data
puts "Clearing existing data..."
Enrollment.unscoped.delete_all
Course.unscoped.delete_all
User.unscoped.delete_all
JwtDenylist.delete_all
School.delete_all

puts "Creating schools..."

school1 = School.create!(
  name: "School One",
  subdomain: "school1",
  active: true
)

school2 = School.create!(
  name: "School Two",
  subdomain: "school2",
  active: true
)

puts "Created schools: #{school1.subdomain}, #{school2.subdomain}"

# Create users for each school
[school1, school2].each do |school|
  puts "Creating users for #{school.name}..."

  # Create 3 admins
  3.times do |i|
    User.create!(
      email: "admin#{i + 1}@#{school.subdomain}.com",
      password: "password123",
      name: "Admin #{i + 1}",
      role: :admin,
      school: school,
      active: true
    )
  end

  # Create 3 instructors
  3.times do |i|
    User.create!(
      email: "instructor#{i + 1}@#{school.subdomain}.com",
      password: "password123",
      name: "Instructor #{i + 1}",
      role: :instructor,
      school: school,
      active: true
    )
  end

  # Create 3 basic users
  3.times do |i|
    User.create!(
      email: "user#{i + 1}@#{school.subdomain}.com",
      password: "password123",
      name: "User #{i + 1}",
      role: :user,
      school: school,
      active: true
    )
  end

  puts "Creating courses for #{school.name}..."

  # Create 3 courses
  courses = []
  3.times do |i|
    courses << Course.create!(
      title: "Course #{i + 1}",
      description: "Description for Course #{i + 1} at #{school.name}",
      school: school
    )
  end

  puts "Creating enrollments for #{school.name}..."

  # Get all basic users for this school
  users = User.unscoped.where(school_id: school.id, role: :user)

  # Enroll each user in first 2 courses
  users.each do |user|
    courses.first(2).each do |course|
      Enrollment.create!(
        user: user,
        course: course,
        school: school
      )
    end
  end
end

puts ""
puts "Seed completed!"
puts "=" * 50
puts ""
puts "Summary:"
puts "  Schools: #{School.count}"
puts "  Users: #{User.unscoped.count}"
puts "    - Admins: #{User.unscoped.where(role: :admin).count}"
puts "    - Instructors: #{User.unscoped.where(role: :instructor).count}"
puts "    - Basic Users: #{User.unscoped.where(role: :user).count}"
puts "  Courses: #{Course.unscoped.count}"
puts "  Enrollments: #{Enrollment.unscoped.count}"
puts ""
puts "Test credentials:"
puts "  School 1 (subdomain: school1):"
puts "    Admin: admin1@school1.com / password123"
puts "    Instructor: instructor1@school1.com / password123"
puts "    User: user1@school1.com / password123"
puts ""
puts "  School 2 (subdomain: school2):"
puts "    Admin: admin1@school2.com / password123"
puts "    Instructor: instructor1@school2.com / password123"
puts "    User: user1@school2.com / password123"
