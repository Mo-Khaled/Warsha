# Reminder

## Purpose

Represents maintenance reminders for a vehicle.

---

## Table

reminders

---

## Fields

id

vehicle_id

reminder_type_id

due_date

is_completed

created_at

---

## Relationships

Reminder

├── Vehicle

└── Reminder Type

---

## Business Rules

Reminders are generated based on:

- Mileage
    
- User survey answers
    
- Reminder rules
    

Examples:

- Oil Change
    
- Brake Inspection
    
- Tire Rotation
    
- Battery Check