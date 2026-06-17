# Localization

## Supported Languages

### Arabic

Code:  
ar

Direction:  
RTL

Default Language:  
Yes

Primary Market:  
Egypt & MENA

---

### English

Code:  
en

Direction:  
LTR

Default Language:  
No

---

## MVP Requirement

Every screen must support:

- Arabic
    
- English
    

No screen is considered complete until tested in both languages.

---

## Flutter Requirements

Packages:

- flutter_localizations
    
- intl
    

---

## Layout Rules

Application must dynamically switch between:

RTL

and

LTR

based on selected language.

---

## RTL Requirements

Arabic must support:

- RTL Navigation
    
- RTL Forms
    
- RTL Validation Messages
    
- RTL Dialogs
    
- RTL Bottom Navigation
    
- RTL Lists
    
- RTL Search Screens
    
- RTL Booking Flow
    
- RTL Workshop Screens
    

---

## Translation Rules

Never hardcode user-facing text.

All visible text must be translatable.

Example:

Bad:

Text("Book Now")

Good:

Text(AppLocalizations.of(context).bookNow)

---

## Number Formatting

Support:

- Arabic UI
    
- English UI
    

Dates and numbers must be localized.

---

## Future Languages

System must be designed to allow additional languages without database changes.

Examples:

- French
    
- Turkish
    
- German
    

---

## Testing Checklist

Every screen must be verified in:

- Arabic
    
- English
    

Before release.