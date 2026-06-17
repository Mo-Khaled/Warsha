# Seeds

## Purpose

Seed data exists to support:

- Development
    
- Local Testing
    
- Swagger Testing
    
- Staging Environment
    
- Demo Data
    

After running the seed scripts, every major workflow should be testable without manually creating data.

---

# Seed Execution Order

Run seeds in the following order:

1. Roles
    
2. Languages
    
3. Fuel Types
    
4. Transmission Types
    
5. Vehicle Colors
    
6. Reminder Types
    
7. Vehicle Brands
    
8. Vehicle Models
    
9. Service Categories
    
10. Services
    
11. Admin User
    
12. Demo Users
    
13. Demo Workshops
    
14. Demo Vehicles
    
15. Demo Bookings
    
16. Demo Jobs
    
17. Demo Reviews
    
18. Demo Notifications
    
19. Demo AI Conversations
    

---

# Roles

Source:

[[Roles]]

Values:

- ADMIN
    
- CUSTOMER
    
- WORKSHOP_OWNER
    

---

# Languages

Values:

|Name|Code|
|---|---|
|Arabic|ar|
|English|en|

Default Language:

Arabic

---

# Fuel Types

Source:

[[Fuel Types]]

Values:

- Petrol 80
    
- Petrol 92
    
- Petrol 95
    
- Diesel
    
- Hybrid
    
- Electric
    

---

# Transmission Types

Source:

[[Transmission Types]]

Values:

- Automatic
    
- Manual
    
- CVT
    

---

# Vehicle Colors

Source:

[[Vehicle Colors]]

Values:

- White
    
- Black
    
- Silver
    
- Gray
    
- Blue
    
- Red
    
- Green
    
- Brown
    
- Gold
    
- Orange
    
- Yellow
    

---

# Reminder Types

Values:

- Oil Change
    
- Oil Filter Replacement
    
- Air Filter Replacement
    
- Cabin Filter Replacement
    
- Brake Inspection
    
- Brake Fluid Replacement
    
- Battery Check
    
- Coolant Check
    
- Tire Rotation
    
- Wheel Alignment
    
- General Inspection
    

---

# Vehicle Brands

Source:

[[Brands]]

Total Brands:

21

---

# Vehicle Models

Source:

[[Models]]

Validation Rule:

Vehicle model must belong to selected brand.

Example:

Valid:

Toyota → Corolla

Invalid:

Toyota → Elantra

---

# Service Categories

Values:

- Maintenance
    
- Tires
    
- Brakes
    
- Electrical
    
- Engine
    
- AC
    
- Suspension
    
- Inspection
    

---

# Services

Source:

[[Services]]

Examples:

## Maintenance

- Oil Change
    
- Oil Filter Replacement
    
- Air Filter Replacement
    
- Cabin Filter Replacement
    
- Coolant Replacement
    

## Tires

- Tire Replacement
    
- Wheel Alignment
    
- Wheel Balancing
    
- Tire Rotation
    

## Brakes

- Brake Inspection
    
- Brake Pad Replacement
    
- Brake Disc Replacement
    

## Electrical

- Battery Replacement
    
- Alternator Inspection
    
- Starter Inspection
    

## Engine

- Engine Diagnostics
    
- Spark Plug Replacement
    
- Engine Repair
    

## AC

- AC Inspection
    
- AC Repair
    
- AC Gas Refill
    

## Inspection

- General Inspection
    
- Pre-Purchase Inspection
    

---

# Admin User

Purpose:

System administration.

Seed Account:

Email:

[admin@warsha.app](mailto:admin@warsha.app)

Role:

ADMIN

Status:

ACTIVE

---

# Demo Users

Purpose:

Swagger and API testing.

Create:

## Customer 1

Ahmed Hassan

Role:

CUSTOMER

---

## Customer 2

Mohamed Ali

Role:

CUSTOMER

---

## Customer 3

Omar Khaled

Role:

CUSTOMER

---

## Workshop Owner 1

Mahmoud Ibrahim

Role:

WORKSHOP_OWNER

---

## Workshop Owner 2

Youssef Adel

Role:

WORKSHOP_OWNER

---

## Workshop Owner 3

Karim Tarek

Role:

WORKSHOP_OWNER

---

# Demo Workshops

Create:

## Workshop 1

Status:

APPROVED

Name:

Al Manyal Auto Service

---

## Workshop 2

Status:

PENDING

Name:

Modern Garage

---

## Workshop 3

Status:

REJECTED

Name:

Quick Fix Center

---

## Workshop 4

Status:

SUSPENDED

Name:

Speed Repair Hub

---

# Demo Workshop Update

Purpose:

Test approval workflow.

Status:

PENDING

Requested Changes:

- Address Change
    
- Description Change
    
- Additional Photos
    

---

# Demo Vehicles

Create:

## Vehicle 1

Owner:

Ahmed Hassan

Brand:

Toyota

Model:

Corolla

Year:

2022

Fuel:

Petrol 92

Mileage:

35000

---

## Vehicle 2

Owner:

Mohamed Ali

Brand:

Hyundai

Model:

Elantra

Year:

2021

Fuel:

Petrol 92

Mileage:

48000

---

## Vehicle 3

Owner:

Omar Khaled

Brand:

Kia

Model:

Sportage

Year:

2023

Fuel:

Petrol 95

Mileage:

18000

---

# Demo Bookings

Create:

- Pending Booking
    
- Confirmed Booking
    
- Cancelled Booking
    
- Rejected Booking
    
- Completed Booking
    

Purpose:

Test booking lifecycle.

---

# Demo Jobs

Create:

- Waiting Job
    
- In Progress Job
    
- Completed Job
    
- Cancelled Job
    

Purpose:

Test job workflow.

---

# Demo Reviews

Create:

## Review 1

Rating:

5

Comment:

Excellent service and very professional staff.

---

## Review 2

Rating:

4

Comment:

Repair completed on time and workshop was clean.

---

## Review 3

Rating:

3

Comment:

Service was acceptable but took longer than expected.

---

## Review Reply

Thank you for your feedback.

---

# Demo Notifications

Create:

## Booking Notification

Booking Confirmed

---

## Reminder Notification

Oil Change Reminder

---

## Promotion Notification

20% Discount On Brake Services

---

## Review Notification

New Review Received

---

## System Notification

Welcome To Warsha

---

# Demo AI Conversations

Create:

Conversation 1

Conversation 2

Example Questions:

- My car vibrates while braking.
    
- The engine light turned on.
    
- The AC is not cooling properly.
    

---

# Seed Validation Checklist

Verify:

- All Roles Exist
    
- All Languages Exist
    
- All Brands Exist
    
- All Models Exist
    
- All Services Exist
    
- Admin User Exists
    
- Demo Users Exist
    
- Demo Workshops Exist
    
- Demo Vehicles Exist
    
- Demo Bookings Exist
    
- Demo Jobs Exist
    
- Demo Reviews Exist
    
- Demo Notifications Exist
    
- Demo AI Conversations Exist
    

---

# Important Notes

- Arabic is the default application language.
    
- All lookup data must support future localization.
    
- Workshop approval workflow must be testable immediately after seeding.
    
- Workshop update approval workflow must be testable immediately after seeding.
    
- Every booking status must have at least one seeded record.
    
- Every job status must have at least one seeded record.
    
- Every notification type must have at least one seeded record.