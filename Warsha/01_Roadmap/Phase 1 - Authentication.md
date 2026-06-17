# Phase 1 - Authentication

## Objective

Implement user authentication and session management.

---

## Deliverables

### Auth Endpoints

- Register (email + password)
- Login (email + password)
- Refresh Token
- Logout
- Logout All Devices
- Forgot Password
- Reset Password
- Change Password

---

### JWT Implementation

- Issue access token on login/register
- Issue refresh token on login/register
- Validate access token on all protected routes
- Refresh access token using refresh token
- Invalidate refresh token on logout
- Invalidate all refresh tokens on logout all devices

Token Claims:

- user_id
- role
- email

---

### User Session Table

Store refresh tokens in user_sessions table.

Fields:

- id
- user_id
- refresh_token (hashed)
- expires_at
- created_at
- revoked_at

---

### Password Rules

Minimum Length: 8

Maximum Length: 128

Must Include:

- Uppercase letter
- Lowercase letter
- Number
- Special character

Store passwords as bcrypt hash.

Never store plain text passwords.

---

### Rate Limiting

Login: 10 attempts per hour

Registration: 5 attempts per hour

---

### Audit Logging

Log:

- Login
- Failed Login
- Logout
- Password Change
- Password Reset

---

## Future Auth Providers

Google Sign-In:

- Flutter handles OAuth flow
- Sends Google ID token to API
- API validates token with Google
- API issues Warsha JWT

Apple Sign-In:

- Flutter handles OAuth flow
- Sends Apple ID token to API
- API validates token with Apple
- API issues Warsha JWT

Phone OTP:

- Deferred (requires SMS provider)

---

## Swagger Section

- Auth

---

## Seed Data

### Admin User

Email: admin@warsha.app

Role: ADMIN

---

## Validation Checklist

- Register creates user and returns tokens
- Login returns tokens
- Protected routes reject requests without valid token
- Refresh token returns new access token
- Logout invalidates refresh token
- Forgot password flow works end to end
- Rate limiting rejects excess attempts
- Swagger documents all auth endpoints

---

## Release Tag

v1.1-authentication
