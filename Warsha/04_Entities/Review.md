# Review

## Purpose

Represents customer feedback after service completion.

---

## Table

reviews

---

## Fields

id

booking_id

customer_id

workshop_id

rating

comment

created_at

updated_at

---

## Relationships

Review

├── Booking

├── Customer

├── Workshop

└── Reply

---

## Business Rules

Booking must be completed.

One booking may only receive one review.

Customer may only review own booking.

Workshop owner may reply to reviews.

---

## Rating Range

1

2

3

4

5