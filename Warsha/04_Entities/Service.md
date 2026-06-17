# Service

## Purpose

Represents a service offered by workshops.

---

## Table

services

---

## Fields

id

category_id

name

description

is_active

created_at

updated_at

---

## Relationships

Service

├── Category

├── Workshops

└── Bookings

---

## Categories

Maintenance

Tires

Brakes

Electrical

Engine

AC

Suspension

Inspection

---

## Business Rules

Services are seeded by the system.

Services may be enabled or disabled by administrators.