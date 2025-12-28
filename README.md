# Multi-Tenant LMS API

A GraphQL-only Rails API for a Learning Management System with row-level multi-tenancy, where each school operates independently via subdomain-based isolation.

## Technology Stack

- **Rails 8.1** - Backend framework
- **PostgreSQL** - Database
- **GraphQL** - API layer
- **Devise + JWT** - Authentication
- **CanCanCan** - Authorization

## Setup

### Prerequisites

- Ruby 3.x
- PostgreSQL
- Bundler

### Installation

```bash
# Clone the repository
cd lms_api

# Install dependencies
bundle install

# Setup database
bin/rails db:create db:migrate db:seed
```

### Start the Server

```bash
bin/rails server -b 0.0.0.0 -p 3000
```

## Multi-Tenancy

The API uses subdomain-based row-level multi-tenancy. Access schools via:

- `school1.localhost:3000` → School 1
- `school2.localhost:3000` → School 2

Add these to your `/etc/hosts` for local development:

```
127.0.0.1 school1.localhost
127.0.0.1 school2.localhost
```

## Authentication

All authenticated requests require a JWT token in the Authorization header:

```
Authorization: Bearer <token>
```

### Get a Token

```graphql
mutation {
  signIn(input: { email: "admin1@school1.com", password: "password123" }) {
    token
    user { id email role }
    errors
  }
}
```

## User Roles

| Role | Permissions |
|------|-------------|
| **user** | View courses, view/update self, view own enrollments |
| **instructor** | Above + view all users/enrollments, update courses |
| **admin** | Full CRUD access within their school |

## GraphQL Endpoint

`POST /graphql`

### Queries

| Query | Description | Roles |
|-------|-------------|-------|
| `currentUser` | Get current authenticated user | All |
| `users` | List users | Admin/Instructor: all, User: self |
| `user(id)` | Get user by ID | Admin/Instructor: any, User: self |
| `courses` | List courses | All authenticated |
| `course(id)` | Get course by ID | All authenticated |
| `enrollments` | List enrollments | Admin/Instructor: all, User: own |
| `enrollment(id)` | Get enrollment by ID | Admin/Instructor: any, User: own |

### Mutations

**Authentication:**
- `signUp` - Register new user
- `signIn` - Login and get JWT token
- `signOut` - Revoke JWT token

**Courses:**
- `createCourse` - Admin only
- `updateCourse` - Admin or Instructor
- `deleteCourse` - Admin only

**Enrollments:**
- `createEnrollment` - Admin only
- `deleteEnrollment` - Admin only

**Users:**
- `createUser` - Admin only
- `updateUser` - Admin: all users, User: self (name/password only)
- `deleteUser` - Admin only

## Test Credentials

| School | Role | Email | Password |
|--------|------|-------|----------|
| school1 | Admin | admin1@school1.com | password123 |
| school1 | Instructor | instructor1@school1.com | password123 |
| school1 | User | user1@school1.com | password123 |
| school2 | Admin | admin1@school2.com | password123 |
| school2 | Instructor | instructor1@school2.com | password123 |
| school2 | User | user1@school2.com | password123 |

## Example Queries

### List Courses

```graphql
query {
  courses {
    id
    title
    description
  }
}
```

### Create Course (Admin)

```graphql
mutation {
  createCourse(input: { title: "New Course", description: "Course description" }) {
    course { id title }
    errors
  }
}
```

### Create Enrollment (Admin)

```graphql
mutation {
  createEnrollment(input: { userId: "1", courseId: "1" }) {
    enrollment { id user { name } course { title } }
    errors
  }
}
```

## Database Schema

```
Schools (shared)
├── Users (scoped by school_id)
│   └── role: user | instructor | admin
├── Courses (scoped by school_id)
└── Enrollments (scoped by school_id)
    ├── belongs_to User
    └── belongs_to Course
```

## License

MIT
