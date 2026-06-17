# Job

## Purpose

Represents actual work being performed on a vehicle after a booking is confirmed.

---

## Table

jobs

---

## Fields

id

booking_id

vehicle_id

customer_id

workshop_id

status

started_at

completed_at

created_at

updated_at

---

## Relationships

Job

├── Booking

├── Customer

├── Vehicle

├── Workshop

├── Notes

└── Photos

---

## Business Rules

Job is normally created after booking confirmation.

Workshop owners may only manage their own jobs.

Customers may only view their own jobs.

---

## Statuses

WAITING

IN_PROGRESS

COMPLETED

CANCELLED