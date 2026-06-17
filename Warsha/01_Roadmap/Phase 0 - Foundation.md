# Phase 0 - Foundation

## Objective

Create the project foundation.

No business logic.

---

## Deliverables

### .NET 8 Solution Setup

- Create solution: Warsha.API
- Create project: Warsha.API.Domain
- Create project: Warsha.API.Application
- Create project: Warsha.API.Infrastructure
- Create project: Warsha.API.API
- Add project references (Domain ← Application ← Infrastructure ← API)
- Install NuGet packages:
  - Microsoft.EntityFrameworkCore.Design (Infrastructure)
  - Npgsql.EntityFrameworkCore.PostgreSQL (Infrastructure)
  - Microsoft.AspNetCore.Authentication.JwtBearer (API)
  - Swashbuckle.AspNetCore (API)
  - FluentValidation.AspNetCore (Application)

---

### PostgreSQL Setup

- Install PostgreSQL locally
- Create database: warsha_db
- Configure connection string in appsettings.json

---

### Local Storage Setup

- Create IStorageService interface (Application)
- Implement LocalStorageService (Infrastructure)
- Configure storage root path in appsettings.json

---

### Base Tables

#### Roles

- ADMIN
- CUSTOMER
- WORKSHOP_OWNER

#### Languages

- English
- Arabic

#### Users

#### User Preferences

#### User Sessions

#### Audit Logs

---

## Swagger Sections

- Auth
- Users
- Lookups
- Vehicles
- Workshops
- Services
- Bookings
- Jobs
- Reviews
- Notifications
- AI
- Admin

---

## Shared Responses

### Success Response

### Error Response

### Validation Response

### Pagination Response

---

## Seed Data

### Roles

- ADMIN
- CUSTOMER
- WORKSHOP_OWNER

### Languages

- English
- Arabic

### Admin User

admin@warsha.app

---

## Validation Checklist

- Solution builds with no errors
- EF Core migration runs successfully
- Seeds run successfully
- Swagger loads at /swagger
- Local storage directory created
- Connection string connects to local PostgreSQL
- Admin user seeded

---

## Release Tag

v0.1-foundation