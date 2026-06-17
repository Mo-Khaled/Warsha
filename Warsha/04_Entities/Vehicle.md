# Vehicle

## Purpose

Represents a vehicle owned by a customer.

---

## Table

vehicles

---

## Fields

id

owner_id

brand_id

model_id

year

plate_number

color_id

fuel_type_id

transmission_type_id

mileage

image_url

created_at

updated_at

---

## Relationships

Vehicle

├── Owner

├── Brand

├── Model

├── Bookings

├── Reminders

└── AI Conversations

---

## Business Rules

Vehicle owner must be a customer.

Mileage must be greater than or equal to zero.

Vehicle year:

1900 <= year <= current year + 1

Model must belong to selected brand.

Plate number must be unique per owner.