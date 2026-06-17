# Decisions Log

## Authentication

### Decision

Phone Number Immutable

Status:

Approved

Reason:

Identity consistency.

---

### Decision

Email Immutable

Status:

Approved

Reason:

Identity consistency.

---

### Decision

Authentication Providers — Current

Status:

Approved

Providers:

- Email + Password

---

### Decision

Authentication Providers — Future

Status:

Deferred

Providers:

- Google Sign-In
- Apple Sign-In
- Phone OTP (requires SMS provider)
    

---

## Workshop Rules

### Decision

Workshop Approval Required

Status:

Approved

Reason:

Prevent fake workshops.

---

### Decision

Workshop Profile Updates Require Approval

Status:

Approved

Reason:

Prevent unauthorized public changes.

---

### Decision

Workshop Owners Cannot Self Approve

Status:

Approved

Reason:

Administrative integrity.

---

### Decision

One Workshop Per Owner

Status:

Approved

Reason:

Simplify MVP.

Future:

Multi-Branch Support.

---

## Reviews

### Decision

One Review Per Booking

Status:

Approved

---

### Decision

Completed Booking Required

Status:

Approved

---

### Decision

Workshop Reply Allowed

Status:

Approved

---

## Localization

### Decision

Arabic Primary

Status:

Approved

---

### Decision

English Secondary

Status:

Approved

---

### Decision

RTL Required

Status:

Approved

---

## Technology Stack

### Decision

Flutter

Status:

Approved

---

### Decision

Riverpod

Status:

Approved

---

### Decision

Clean Architecture

Status:

Approved

---

### Decision

Backend Platform

Status:

Approved

Platform:

.NET 8 Web API

Replaces:

Supabase

Reason:

Full control over business logic, auth, and infrastructure.

---

### Decision

Backend Architecture

Status:

Approved

Pattern:

Clean Architecture

Projects:

- Warsha.API.Domain
- Warsha.API.Application
- Warsha.API.Infrastructure
- Warsha.API.API

---

### Decision

ORM

Status:

Approved

ORM:

Entity Framework Core

Migrations:

EF Core Code-First Migrations

---

### Decision

File Storage

Status:

Approved

Provider:

Local Disk (MVP)

Abstraction:

IStorageService (swappable)

---

### Decision

Authorization Strategy

Status:

Approved

Strategy:

Defense-in-depth

Layer 1:

.NET Authorization Policies (primary)

Layer 2:

PostgreSQL Row Level Security (secondary)

---

### Decision

Database

Status:

Approved

Engine:

PostgreSQL (Local)

---

## Deferred Features

### Inventory

Status:

Deferred

Reason:

Not MVP.

---

### Payments

Status:

Deferred

Reason:

Not MVP.

---

### Chat

Status:

Deferred

Reason:

Not MVP.

---

### Loyalty Program

Status:

Deferred

Reason:

Not MVP.

---

### Technicians

Status:

Deferred

Reason:

Not MVP.

---

### Multi Branch Workshops

Status:

Deferred

Reason:

Not MVP.