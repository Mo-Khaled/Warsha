# User

## Purpose

Represents any authenticated user in the system.

Roles:

- Admin
    
- Customer
    
- Workshop Owner
    

---

## Table

users

---

## Fields

id

email

email_verified

password_hash

provider
(EMAIL, GOOGLE, APPLE)

google_id
(nullable — future)

apple_id
(nullable — future)

phone
(nullable — future)

phone_verified
(nullable — future)

full_name

profile_image

role_id

is_active

created_at

updated_at

---

## Relationships

User

├── Vehicles

├── Bookings

├── Notifications

├── AI Conversations

└── User Preferences

---

## Business Rules

Email address is immutable.

Phone number is immutable (future — when phone auth is added).

Password is stored as bcrypt hash.

Never store plain text passwords.

Current authentication:

- Email + Password

Future authentication:

- Google Sign-In
- Apple Sign-In
- Phone OTP