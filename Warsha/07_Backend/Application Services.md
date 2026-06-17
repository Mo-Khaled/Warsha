# Application Services

## Purpose

Application services handle business logic that should not run on the client.

All services live in Warsha.API.Application.

---

## AskAiService

Class:

AskAiService

Purpose:

Send user question to OpenAI.

Responsibilities:

- Validate user identity from JWT
- Enforce daily request limit (50 requests per day)
- Save conversation record
- Save user message and AI response
- Return AI response with disclaimer

---

## ReminderGeneratorService

Class:

ReminderGeneratorService

Purpose:

Create maintenance reminders for a vehicle.

Inputs:

- Vehicle mileage
- Vehicle year
- User driving habits

Outputs:

- Reminder records
- Notification records

---

## WorkshopApprovalService

Class:

WorkshopApprovalService

Purpose:

Approve or reject workshop registration.

Responsibilities:

- Validate admin identity
- Update workshop status
- Save approval record
- Create notification for workshop owner

---

## WorkshopUpdateApprovalService

Class:

WorkshopUpdateApprovalService

Purpose:

Approve or reject workshop profile changes.

Responsibilities:

- Validate admin identity
- Apply pending changes to live profile
- Save approval record
- Notify workshop owner

---

## RatingRecalculationService

Class:

RatingRecalculationService

Purpose:

Recalculate workshop average rating.

Triggers:

- After new review is submitted
- After review is removed

---

## NotificationService

Class:

NotificationService

Purpose:

Create system notifications for users.

Examples:

- Booking Confirmed
- Booking Rejected
- Workshop Approved
- Reminder Due

---

## Future Services

- PaymentService
- LoyaltyService
- InventoryAlertService
- TechnicianAssignmentService