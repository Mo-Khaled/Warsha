# Job APIs

## Workshop APIs

### List Jobs

Filters:

- Status
    
- Date
    
- Vehicle
    
- Customer
    

---

### Get Job

Returns job details.

---

### Update Job Status

Allowed Transitions:

WAITING

↓

IN_PROGRESS

↓

COMPLETED

---

WAITING

↓

CANCELLED

---

### Add Job Note

Adds workshop note to job.

Examples:

- Oil filter replaced
    
- Brake pads changed
    
- Battery tested
    

---

### Upload Job Photo

Upload repair photos.

---

### Complete Job

Marks job as completed.

---

## Customer APIs

### My Jobs

Returns customer jobs.

---

### Job Details

Returns customer job details.

---

## Business Rules

Workshop owner may only manage own jobs.

Customer may only view own jobs.