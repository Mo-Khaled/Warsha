# Booking

## Purpose

Represents a customer's appointment request with a workshop.

---

## Table

bookings

---

## Fields

id

customer_id

vehicle_id

workshop_id

service_id

booking_date

booking_time

status

notes

created_at

updated_at

---

## Relationships

Booking

├── Customer

├── Vehicle

├── Workshop

├── Service

├── Job

└── Review

---

## Business Rules

Customer may only book using owned vehicles.

Workshop must be approved.

Workshop must be active.

Service must belong to selected workshop.

Booking may only be cancelled if not completed.

---

## Statuses

PENDING

CONFIRMED

CANCELLED

REJECTED

COMPLETED