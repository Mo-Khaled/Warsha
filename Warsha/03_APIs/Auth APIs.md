# Auth APIs

## Current Authentication Methods

- Email + Password

---

## Future Authentication Methods

- Google Sign-In (deferred)
- Apple Sign-In (deferred)
- Phone + OTP (deferred — requires SMS provider)

---

## APIs

### Register

Purpose:

Create a new user account with email and password.

Request:

- full_name
- email
- password
- role (CUSTOMER or WORKSHOP_OWNER)

Response:

- access_token
- refresh_token
- user

---

### Login

Purpose:

Authenticate user with email and password.

Request:

- email
- password

Response:

- access_token
- refresh_token
- user

---

### Refresh Token

Purpose:

Issue a new access token using a valid refresh token.

Request:

- refresh_token

Response:

- access_token
- refresh_token

---

### Logout

Purpose:

Invalidate the current session's refresh token.

---

### Logout All Devices

Purpose:

Invalidate all refresh tokens for the user.

---

### Forgot Password

Purpose:

Initiate password reset flow.

Request:

- email

---

### Reset Password

Purpose:

Set a new password using a reset token.

Request:

- reset_token
- new_password

---

### Change Password

Purpose:

Update password for authenticated user.

Request:

- current_password
- new_password

---

## Future APIs

### Google Sign-In

Purpose:

Authenticate using a Google ID token from Flutter.

Request:

- google_id_token

---

### Apple Sign-In

Purpose:

Authenticate using an Apple ID token from Flutter.

Request:

- apple_id_token

---

### Send OTP

Purpose:

Send OTP to phone number (requires SMS provider).

---

### Verify OTP

Purpose:

Verify phone OTP code.

---

## Validation Rules

Email must be unique.

Password must satisfy security policy.

Role must be CUSTOMER or WORKSHOP_OWNER (admin accounts are seeded only).