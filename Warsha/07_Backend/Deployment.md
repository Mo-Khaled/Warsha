# Deployment

## Environments

### Local Development

Purpose:

Development and Testing

---

### Staging

Purpose:

Pre-production validation

---

### Production

Purpose:

Live users

---

## Environment Variables

Required:

ConnectionStrings__DefaultConnection
(PostgreSQL connection string)

Jwt__SecretKey
(Strong secret key for JWT signing, minimum 32 characters)

Jwt__Issuer

Jwt__Audience

Jwt__AccessTokenExpiryMinutes

Jwt__RefreshTokenExpiryDays

Storage__RootPath
(Local disk path for uploaded files)

OpenAI__ApiKey

OpenAI__Model
(e.g. gpt-4o)

---

## Production Requirements

### Database

- Backups Enabled
    
- Point In Time Recovery Enabled
    

---

### Storage

- Storage root path configured
- Directory permissions set correctly
- File upload size limit enforced (5 MB)


---

### Security

- Row Level Security Enabled
    
- JWT Validation Enabled
    
- Rate Limiting Enabled
    

---

### Monitoring

Track:

- API Errors
- Authentication Failures
- Storage Errors
- Background Service Failures
    

---

### Logging

Log:

- Admin Actions
    
- Approval Actions
    
- Critical System Errors
    

---

## Deployment Checklist

Before Release:

✓ EF Core Migrations Applied

✓ Seeds Applied

✓ RLS Policies Enabled on all business tables

✓ Storage Root Path Configured

✓ Environment Variables Set

✓ JWT Secret Key Set

✓ Swagger Updated

✓ Localization Tested

✓ Arabic RTL Verified

✓ English Verified

✓ Security Review Completed

---

## MVP Release

Version:

v1.0-warsha-mvp