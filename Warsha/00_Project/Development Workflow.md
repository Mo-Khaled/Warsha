# Development Workflow

## Implementation Sequence

Design (update Obsidian docs)

↓

Create EF Core Entity + Configuration

↓

Add Constraints and Indexes in EF Configuration

↓

Write EF Core Migration
(dotnet ef migrations add <MigrationName>)

↓

Apply RLS Policies in PostgreSQL

↓

Seed Data

↓

Run Migration
(dotnet ef database update)

↓

Validate Database

↓

Implement Application Service

↓

Implement Controller + Swagger Docs

↓

Test in Swagger

↓

Commit

↓

Tag Release

---

## Phase Rule

Every phase must be:

- Implemented
- Tested
- Documented
- Seeded
- Protected by RLS

before moving to next phase.

---

## Swagger Rule

Every endpoint must be tested in Swagger before frontend integration.

---

## Git Rule

One release tag per completed phase.