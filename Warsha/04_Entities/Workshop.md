# Workshop

## Purpose

Represents a workshop business.

---

## Table

workshops

---

## Fields

id

owner_id

name

description

phone

address

latitude

longitude

rating_average

review_count

approval_status

is_active

created_at

updated_at

---

## Relationships

Workshop

├── Owner

├── Photos

├── Services

├── Bookings

├── Jobs

├── Reviews

├── Pending Updates

└── Approval History

---

## Business Rules

Workshop must be approved before becoming visible.

Only approved and active workshops appear in searches.

One workshop per owner in MVP.

Workshop updates require admin approval before becoming live.

Workshop owners cannot approve themselves.

---

## Approval Statuses

PENDING

APPROVED

REJECTED

SUSPENDED