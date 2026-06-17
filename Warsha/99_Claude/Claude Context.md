# Warsha Context

## Project Name

Warsha

---

## Project Vision

Warsha is a vehicle service management and workshop marketplace platform that connects vehicle owners with trusted workshops.

The platform allows vehicle owners to:

- Manage vehicles
    
- Track service history
    
- Book workshops
    
- Receive maintenance reminders
    
- Find nearby workshops
    
- Ask AI about vehicle issues
    

The platform allows workshop owners to:

- Manage workshop profiles
    
- Receive booking requests
    
- Manage repair jobs
    
- View customers
    
- Reply to reviews
    

The platform allows administrators to:

- Approve workshops
    
- Approve workshop profile updates
    
- Suspend workshops
    
- Moderate reviews
    
- Monitor platform activity
    

---

## Target Market

Primary:

- Egypt
    

Secondary:

- MENA Region
    

---

## Languages

Primary Language:

Arabic

Secondary Language:

English

---

## Localization Requirements

Must Support:

- RTL
    
- LTR
    

Every screen must function correctly in both languages.

---

## Technology Stack

### Frontend

- Flutter
    
- Riverpod
    
- Clean Architecture
    
- Go Router
    

### Backend

- .NET 8 Web API
- Clean Architecture (Domain / Application / Infrastructure / API)
- Solution: Warsha.API

### Database

- PostgreSQL (Local)
- Entity Framework Core (ORM)
- EF Core Code-First Migrations

### Authentication

- Custom JWT (.NET 8)

Current Providers:

- Email + Password

Future Providers:

- Google Sign-In
- Apple Sign-In
- Phone OTP

### Storage

- Local Disk (MVP)
- IStorageService abstraction (swappable)

### AI

- OpenAI
- .NET 8 Application Service (AskAiService)
    

---

## Core Business Rules

### User Rules

- Email is immutable
    
- Phone number is immutable
    
- Users cannot change email after registration
    
- Users cannot change phone number after registration
    

### Authentication Rules

Supported Methods:

- Phone OTP
    
- Google Sign-In
    
- Apple Sign-In
    

### Workshop Rules

- Workshop approval required before visibility
    
- Workshop updates require approval before becoming live
    
- Workshop owners cannot approve themselves
    
- One workshop per owner (MVP)
    

### Vehicle Rules

- Users can only access their own vehicles
    
- Vehicle model must belong to selected brand
    

### Review Rules

- One review per booking
    
- Booking must be completed before review
    
- Workshop owners can reply to reviews
    

### AI Rules

- AI is informational only
    
- AI is not a mechanic
    
- Every AI response must include disclaimer
    

---

## References

### Database

- [[ERD]]
    
- [[Tables]]
    
- [[Relationships]]
    
- [[Constraints]]
    
- [[RLS Policies]]
    
- [[Seeds]]
    

### APIs

- [[Auth APIs]]
    
- [[User APIs]]
    
- [[Lookup APIs]]
    
- [[Vehicle APIs]]
    
- [[Workshop APIs]]
    
- [[Booking APIs]]
    
- [[Job APIs]]
    
- [[Review APIs]]
    
- [[Notification APIs]]
    
- [[Dashboard APIs]]
    
- [[AI APIs]]
    
- [[Admin APIs]]
    

### Frontend

- [[Navigation]]
    
- [[Customer App]]
    
- [[Workshop App]]
    
- [[Localization]]
    
- [[UI Rules]]
    

### Backend

- [[Backend Architecture]]
    
- [[Application Services]]
    
- [[Storage Structure]]
    
- [[Deployment]]
    

---

## Development Rule

Complete one phase fully before starting the next phase.

Each phase must include:

- Database Migration
    
- Constraints
    
- RLS Policies
    
- Seed Data
    
- APIs
    
- Swagger Validation
    
- Documentation
    

---

## Single Source Of Truth

Claude must always follow Obsidian documentation.

If implementation conflicts with documentation:

Documentation wins.