# Warsha: product brief for a full visual redesign

You are redesigning the UI of **Warsha** (ورشة, Arabic for "workshop"), a mobile app for booking car maintenance in Egypt. The app works and its features are settled. Only the visual design needs to change: it currently reads as generic, AI-generated UI ("AI slop"), and the goal is a distinctive, trustworthy look that feels made for this product and these users.

This document explains what the app does, who uses it, every screen and flow, the constraints, and what the current design does wrong. Read it fully before proposing anything.

---

## 1. What Warsha is

A marketplace connecting **car owners** with **car-repair workshops** in Egypt.

- A car owner registers their cars, finds a trusted workshop nearby, books an appointment for a specific service, and follows the repair until it is done, then reviews the workshop.
- A workshop owner lists their workshop (branches, services, working hours, photos, location), receives booking requests, accepts or rejects them, and moves each car through the repair as a "job".
- An admin approves workshops, manages the shared catalogues (car brands and models, colours, services), moderates reviews and broadcasts announcements.

There is also an **AI assistant**: a chat where a car owner describes a symptom ("grinding noise when braking") and gets a diagnosis-style answer, optionally tied to one of their cars. Free users get a daily message limit; Premium removes it.

**Business model:** freemium subscriptions, sold as in-app purchases.
- **Customer Premium:** unlimited AI chat, unlimited vehicles, photo uploads, vehicle-history export.
- **Workshop Premium:** priority search listing, advanced analytics, unlimited bookings, a "featured" badge, business data export.

**Market and users:**
- Egypt. The app is **Arabic-first** (the default language) with full English.
- Customers are everyday Egyptian drivers, from young professionals to older owners. They are not technical and are often suspicious of workshops overcharging them. Trust, clarity and transparency matter more than flash.
- Workshop owners are small-business mechanics, often busy and on their feet, using the app between jobs. They need fast, glanceable, large-target UI.
- Admins are internal staff.

## 2. Core concepts (the data model, in plain words)

| Concept | Meaning | States |
|---|---|---|
| **Vehicle** | A customer's car: brand, model, year, colour, transmission, mileage, Egyptian licence plate, optional photo | n/a |
| **Egyptian plate** | Arabic letters + Arabic-Indic digits, laid out like the real plate: a coloured top band with the flag and "مصر EGYPT", split lower section. The band colour shows the plate type (private light blue, taxi orange, commercial red, bus grey, tourist beige, diplomatic green, customs yellow, police dark blue). Users enter it in a plate-shaped input | n/a |
| **Workshop** | A business, with branches, photos, services offered, working hours, a rating, location and distance | PENDING approval, APPROVED, REJECTED, SUSPENDED |
| **Branch** | One physical location of a workshop | n/a |
| **Service** | A catalogue item ("Oil change", "Brake pad replacement"), grouped in categories (Maintenance, Tires, Brakes, Electrical, Engine, AC, Suspension, Inspection) | n/a |
| **Booking** | An appointment request: customer + vehicle + workshop/branch + services + date/time slot + notes | PENDING → CONFIRMED / REJECTED / CANCELLED → COMPLETED |
| **Job** | The actual repair once a booked car arrives. The workshop updates progress and notes | WAITING → IN_PROGRESS → COMPLETED (or CANCELLED) |
| **Review** | 1–5 stars + comment on a completed job. Workshops can reply; admins moderate | n/a |
| **Promotion / announcement** | Offers posted by workshops, and platform news ("Warsha news") posted by admins | n/a |
| **Notification** | In-app and push notifications about booking and job changes | read / unread |
| **Support ticket** | A help request to Warsha staff, with a message thread | open / closed |

## 3. Roles and every screen

### Shared / pre-login
1. **Splash:** logo plus a tagline.
2. **Language select:** Arabic or English (first launch only).
3. **Onboarding:** 3 pages: *Find a workshop near you* → *Book your appointment easily* → *Track your car's maintenance status in real time*.
4. **Login:** email + password, "forgot password", link to register.
5. **Register:** full name, email, Egyptian mobile number, password with a live strength checklist (8+ chars, upper, lower, digit, special), confirm password, accept terms.
6. **Verify OTP:** 6-digit code from email, with a resend countdown. Admins also get a code on every login.
7. **Forgot password → Reset password** (email, code, new password).
8. **Account disabled:** explains the account is blocked, with a button to email support.
9. **Maintenance:** shown when the platform is switched off by admins.
10. **Terms & Conditions, Privacy Policy:** long legal text in sections.
11. **Support:** contact form, my tickets list, ticket thread.
12. **Subscription:** plans (paywall) and my subscription.

### Customer (the main audience, 20 screens)
Bottom navigation: **Home, Vehicles, [AI assistant: centre button], Workshops, Bookings**.

1. **Home dashboard:**
   - Greeting and notification bell.
   - A hero card for the main vehicle, or a swipeable gallery of all vehicles. With no vehicles, an "add your first vehicle" card.
   - The upcoming booking card, or a "schedule a service" prompt.
   - Featured workshops, workshop promotions and Warsha news.
   - A "Go Pro" upsell for free users.
2. **My vehicles:** list of cars as cards (photo or placeholder, brand logo, model/year, plate), plus an add button.
3. **Add / edit vehicle:** the longest form. Brand picker (searchable, with logos), model picker (filtered by brand), year, colour (swatches), transmission, mileage, the **Egyptian plate input**, and a photo (camera or gallery).
4. **Vehicle detail:** specs, plate, service history, share, edit, delete.
5. **Workshop search:**
   - Search by name and a list of nearby workshops: photo, name, rating, review count, distance, open/closed, Premium badge, and "Quick book".
   - Filters: within X km, open now, rating 4+, favourites only.
   - Location-permission states: a banner when permission is denied or location services are off. Without location, the list falls back to all workshops.
6. **Workshop detail:** a photo gallery, then:
   - Name, rating and status.
   - Branches, services with prices, working hours.
   - Location with "open in Google Maps", a promotions section and reviews.
   - Favourite toggle and a "Book" call to action.
7. **Create booking:** choose vehicle, branch, services (multi-select by category), date, then an available time slot; add notes; submit.
8. **Booking confirmation / detail:** status, workshop, vehicle, services, time; cancel while pending.
9. **My bookings:** tabs or filters by status, as cards with a status badge.
10. **My jobs:** active and past repairs.
11. **Job detail:** live progress (waiting → in progress → completed), workshop notes, services; "write a review" when complete.
12. **Write review:** star rating + comment.
13. **Notifications:** a list with read/unread state and relative timestamps ("5 minutes ago"); tapping opens the related booking or job.
14. **AI conversations:** a list of past chats.
15. **AI chat:**
    - Chat bubbles and an optional vehicle context picker.
    - A daily-limit message, with an upsell to Premium.
16. **Settings:** language, theme (light / dark / system), notification preferences, legal, support, logout.
17. **Profile:** avatar, name (English and Arabic), email, phone, plus links to edit, change password, subscription and delete account.
18. **Edit profile, Change password, Delete account** (with a confirmation step).

### Workshop owner (11 screens)
Bottom navigation: **Home, Booking requests, Jobs, Settings**.

1. **Workshop setup:** first-run creation of the workshop profile, sent for admin approval.
2. **Owner dashboard:**
   - An approval-status banner (pending / rejected with "edit and resubmit" / approved).
   - Stats: bookings, jobs, rating, revenue-like counts.
   - Quick actions, CSV export and a "Go Pro" upsell.
3. **Booking requests:** incoming bookings to **accept / reject**; this is the most time-sensitive screen.
4. **Workshop jobs:** cars currently in the shop, by status.
5. **Owner job detail:** advance the status and add notes.
6. **Workshop settings / Edit workshop:** name, description, photos, services and prices, location captured from GPS with a reverse-geocoded address.
7. **Manage branches, Working hours** (a per-day open/close grid), **Promotions** (create and edit offers), **Reviews** (read and reply), **Notifications**.

### Admin (11 screens)
Bottom navigation: **Dashboard, Users, Workshops, Lookups**. Other screens:
- **Approvals:** new workshops.
- **Pending updates:** edits to approved workshops.
- **Catalogue management:** brands with logos and their models, colours (English/Arabic names + swatch), services and categories.
- **Review moderation.**
- **Broadcast:** a notification to all users.

Admins value density and speed over polish.

## 4. Hard constraints

- **Arabic-first and RTL.** Every screen must work in both RTL (Arabic) and LTR (English).
  - Directional icons (back arrows, chevrons, progress) mirror. Layouts use start/end, not left/right.
  - Arabic text runs longer and needs more line height; numbers may display in Arabic-Indic digits (٠١٢٣).
  - Design in Arabic first, then check English.
- **Fonts today:** Cairo (Arabic) and Inter (Latin). You may propose different typefaces, but any Arabic face must be high quality, legible at small sizes on phones, and freely licensed (e.g. Google Fonts). The Arabic and Latin faces must pair well.
- **Light and dark themes,** both first-class, plus "system".
- **Accessibility:**
  - WCAG AA contrast and 44pt minimum touch targets.
  - Respect text scaling (capped at 1.3×), with screen-reader labels.
  - Status must never be conveyed by colour alone.
- **Platform:** React Native (Expo) on iOS and Android, styled with NativeWind (Tailwind classes) and colour tokens exposed as CSS variables. Designs must be buildable with standard RN primitives.
  - Blur is available, but expensive in long lists.
  - Shadows behave differently on Android.
  - Gradients come from expo-linear-gradient.
  - Use one icon set throughout. Today it is Material Icons; you may propose another single set, such as Phosphor, Lucide or Tabler.
- **The Egyptian licence plate** has a real-world look that users recognise. Keep it recognisable.
- **Brand assets:** the app name "Warsha" / "ورشة". The current logo is a wrench in a teal rounded square; it can be redesigned.
- The **status vocabularies** above are fixed (from the backend). Design must cover every state, including empty, loading, error, offline and permission-denied.

## 5. The current design, and why it feels like "AI slop"

Current tokens:
- **Light:** background `#F8FAFC`, cards `#FFFFFF`, text `#1E293B`, primary teal `#0E7C7B`, accent `#10A399`.
- **Dark:** background `#0D1117`, cards `#1C2333`, primary `#14B8AA`, accent `#2DD4BF`.
- **Status colours:** amber pending, green confirmed/completed, red cancelled/rejected, blue in progress, purple misc.
- Card radius 16–20, inputs and buttons 12.

Patterns that make it look generic:
- **Glassmorphism everywhere:** frosted blurred cards with translucent fills and hairline borders on every surface, whether or not anything sits behind them.
- **A gradient background with a dot-grid overlay** on every screen.
- **Glow effects:**
  - Teal "glow" shadows under logos, buttons and icons.
  - A "glowBlue" token that is actually teal.
  - A floating centre AI button that slowly pulses ("breathes").
- **Duotone gradient icon tiles:** a soft-gradient rounded square with a coloured icon, repeated for every list item and stat.
- **A floating "liquid glass" pill tab bar** with a sheen highlight.
- **Tiny uppercase letter-spaced section labels** ("UPCOMING BOOKING"), which also don't work in Arabic.
- **Gradient "Go Pro" banners,** in teal to deep indigo.
- **Default dashboard composition:** greeting, hero card, a row of stat cards, "featured" carousel. It could belong to any app.
- **Emoji flags** on the language picker.
- **Generic onboarding:** a big icon in a circle, a title and one line of text, times three.
- Overall, nothing says *cars*, *Egypt*, *workshops* or *trust*. Swap the copy and it could be a fintech, fitness or crypto app.

## 6. What a good redesign should feel like

These are directions to interpret, not a style to copy:
- **Trustworthy and honest,** like a good mechanic who shows you the old part they replaced. Prices, statuses and progress should be unmistakable.
- **Rooted in the domain:**
  - The visual language of cars, garages, service records, receipts and tickets, and real Egyptian streets and plates.
  - Real photography of workshops and cars where it exists.
  - Purposeful illustration rather than decorative blobs.
- **Calm and functional** for customers, **fast and high-contrast** for workshop owners who glance at their phone with greasy hands, **dense and efficient** for admins.
- **Typography-led hierarchy** instead of effects. Restraint with blur, glow and gradients: use each only where it earns its place, or not at all.
- **A distinctive identity:** a colour palette and logo that would be recognisable without the name.
- **Booking and job progress** are the emotional core: the customer wants to know "where is my car, what is being done, and what will it cost". Make that experience exceptional.

## 7. What to deliver

1. **Design direction:** 2–3 distinct concepts, each with a name, a one-paragraph rationale, palette, type pairing (Arabic + Latin) and a sample screen. Recommend one.
2. **Design system for the chosen direction:**
   - Colour tokens for light and dark. Keep the current token *names* if you can (`background, surface, card, cardHighlight, textPrimary/Secondary/Tertiary/Muted, border, divider, primary, success, warning, error, info, status*`) so the code can swap values. Note any you add or drop.
   - Type scale, spacing scale, radii and elevation.
   - Iconography rules and motion principles.
3. **Core components:**
   - Buttons (primary / secondary / destructive / text, plus loading and disabled), text fields (with error, prefix and suffix), plate input, picker/select sheet and segmented control.
   - Cards, list rows, status badge and a booking/job progress tracker.
   - Rating stars, avatars, empty / error / loading (skeleton) states, toasts and dialogs.
   - Tab bar and top bar.
4. **Key screens,** in Arabic (RTL) and in light and dark:
   - Login, customer home, workshop search, workshop detail, create booking, job detail (progress), AI chat, vehicle add (plate input).
   - Owner booking requests, owner dashboard, and one admin list.
5. **Notes for implementation in React Native + NativeWind:** anything platform-sensitive, such as blur, shadows, fonts or RTL mirroring.

Output the system as concrete values (hex codes, px sizes, font names and weights) so it can be implemented directly. Where you show screens, an HTML/React mock-up is ideal.
