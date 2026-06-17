# Authorization Policies

## Strategy

Defense-in-depth.

Two enforcement layers:

Layer 1 — .NET Authorization Policies (Primary):

All access control is enforced in the API layer.
Identity always comes from the JWT token, never from the request body.

Layer 2 — PostgreSQL Row Level Security (Secondary):

RLS is enabled on all business tables as a second line of defense.
Prevents unauthorized data access even if the API layer has a bug.

No business table should exist without RLS.

---

# Row Level Security Policies

## Customer

Can Read:

Own Vehicles

Own Bookings

Own Reviews

Own Notifications

Own AI Conversations

---

Can Create:

Vehicles

Bookings

Reviews

AI Conversations

---

Cannot Access:

Other Users Data

Other Users Vehicles

Other Users Bookings

---

## Workshop Owner

Can Read:

Own Workshop

Own Bookings

Own Jobs

Own Reviews

Own Customers

Own Pending Updates

---

Can Modify:

Own Workshop

Own Jobs

Own Review Replies

---

Cannot Access:

Other Workshops

Other Workshop Jobs

---

## Admin

Can Read:

Everything

Can Modify:

Everything