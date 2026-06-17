# Security Rules

## Password Rules

Minimum Length:
8

Maximum Length:
128

Must Include:

- Uppercase
- Lowercase
- Number
- Special Character

---

## OTP Rules

Length:
6 Digits

Expiry:
5 Minutes

Maximum Attempts:
5

Resend Delay:
60 Seconds

---

## Rate Limiting

OTP:
5 Requests Per Hour

Login:
10 Attempts Per Hour

Registration:
5 Attempts Per Hour

AI:
50 Requests Per Day

---

## Authentication

Use JWT Authentication.

Never trust user identifiers from frontend.

Identity must always come from token.

---

## File Upload Rules

Allowed:

- jpg
- jpeg
- png
- webp

Maximum Size:

5 MB

Blocked:

- exe
- apk
- js
- php
- zip

---

## RLS

Every business table must have Row Level Security enabled.

No exceptions.

---

## Audit Logging

Must log:

- Login
- Logout
- Password Change
- Vehicle Changes
- Workshop Changes
- Booking Changes
- Review Changes
- Admin Actions