# Storage Structure

## Purpose

Store images and documents used by the platform.

---

## Provider

Local Disk (MVP)

Abstraction:

IStorageService (Warsha.API.Application)

Implementation:

LocalStorageService (Warsha.API.Infrastructure)

Future:

Replace LocalStorageService with cloud provider without changing application logic.

---

## Root Path

Configured in appsettings.json:

Storage__RootPath

Example:

/var/warsha-storage/

---

## Folders

### profiles

Stores:

- User Profile Images

Path:

{RootPath}/profiles/{userId}/

Example:

/var/warsha-storage/profiles/uuid/profile.jpg

---

### vehicles

Stores:

- Vehicle Images

Path:

{RootPath}/vehicles/{vehicleId}/

Example:

/var/warsha-storage/vehicles/uuid/front.jpg

---

### workshops

Stores:

- Workshop Images

Path:

{RootPath}/workshops/{workshopId}/

Example:

/var/warsha-storage/workshops/uuid/cover.jpg

---

### jobs

Stores:

- Repair Photos
- Before Photos
- After Photos

Path:

{RootPath}/jobs/{jobId}/

Example:

/var/warsha-storage/jobs/uuid/brakes_before.jpg

---

## Upload Rules

Allowed:

- jpg
    
- jpeg
    
- png
    
- webp
    

Maximum Size:

5 MB

---

## Naming Rules

Use UUID-based paths.

Never trust original filenames.

Generate secure file names.

---

## Security Rules

Users may only access files they are authorized to view.

All storage buckets must enforce security policies.