# Backend Architecture

## Platform

.NET 8 Web API

---

## Solution

Warsha.API

---

## Projects

### Warsha.API.Domain

Purpose:

Core business entities, value objects, enums, and domain interfaces.

Contains:

- Entities (User, Vehicle, Workshop, Booking, Job, Review, etc.)
- Enums (Role, BookingStatus, WorkshopStatus, etc.)
- Domain interfaces (IRepository, etc.)
- Domain exceptions

No dependencies on other projects.

---

### Warsha.API.Application

Purpose:

Business logic, use cases, and application services.

Contains:

- Application services (AuthService, BookingService, WorkshopService, etc.)
- DTOs and request/response models
- Interfaces for infrastructure concerns (IJwtService, IStorageService, ISmsService, etc.)
- Validators (FluentValidation)

Depends on:

- Warsha.API.Domain

---

### Warsha.API.Infrastructure

Purpose:

Concrete implementations of infrastructure concerns.

Contains:

- EF Core DbContext (WarshaDbContext)
- EF Core entity configurations
- EF Core migrations
- Repository implementations
- JWT token generation (JwtService)
- Local disk storage (LocalStorageService implements IStorageService)
- OpenAI client integration
- Background jobs (reminder generation, etc.)

Depends on:

- Warsha.API.Domain
- Warsha.API.Application

---

### Warsha.API.API

Purpose:

HTTP layer — controllers, middleware, and configuration.

Contains:

- Controllers (AuthController, UserController, VehicleController, etc.)
- Middleware (exception handling, request logging, rate limiting)
- Authorization policies
- Swagger/OpenAPI configuration
- Program.cs and DI registration
- appsettings.json

Depends on:

- Warsha.API.Application
- Warsha.API.Infrastructure

---

## Architecture Flow

Flutter App

↓

Warsha.API.API (Controllers + Middleware)

↓

Warsha.API.Application (Services + Validators)

↓

Warsha.API.Infrastructure (EF Core + External Services)

↓

PostgreSQL (Local)

---

## Authentication

Method:

JWT Bearer Tokens

Flow:

1. Client sends email + password
2. API validates credentials
3. API issues access token + refresh token
4. Client includes Bearer token in all subsequent requests
5. Middleware validates token and sets user identity

Token Claims:

- user_id
- role
- email

---

## Authorization

Strategy:

Defense-in-depth

Layer 1 — .NET Authorization Policies (Primary):

- RequireCustomerRole
- RequireWorkshopOwnerRole
- RequireAdminRole
- RequireResourceOwner (owns vehicle, booking, etc.)

Layer 2 — PostgreSQL Row Level Security (Secondary):

RLS enabled on all business tables as an additional enforcement layer.

No business table should exist without RLS.

---

## Database

Engine:

PostgreSQL (Local)

ORM:

Entity Framework Core

Migrations:

EF Core Code-First Migrations

Design Principles:

- UUID Primary Keys
- Soft Deletes
- Foreign Key Constraints
- Audit Logging

---

## Storage

Provider:

Local Disk

Abstraction:

IStorageService

Implementation:

LocalStorageService

Paths:

profiles/{userId}/

vehicles/{vehicleId}/

workshops/{workshopId}/

jobs/{jobId}/

Future:

Swap LocalStorageService for a cloud provider without changing application logic.

---

## Application Services

Replaces Supabase Edge Functions:

- AskAiService (OpenAI integration)
- ReminderGeneratorService (maintenance reminders)
- WorkshopApprovalService (approve / reject workshops)
- WorkshopUpdateApprovalService (approve profile changes)
- RatingRecalculationService (workshop rating averages)
- NotificationService (system notifications)

---

## API Strategy

Flutter communicates with Warsha.API.

All business logic runs server-side.

No direct database access from the client.

---

## Realtime Features

Status:

Future Release

Planned:

- SignalR for live job updates
- SignalR for live notifications
- SignalR for live booking status