# Skipped / Deferred Features

Running log of features requested in the UI-polish pass that were **not**
implemented, and why. Updated every time a feature gets skipped during a
batch. Each entry says what's blocking it so it can be picked up later
without re-deriving the reasoning.

---

## Batch 2 — Loading Screens (done)

✅ `TireLoadingIndicator` — app-wide default (`AppButton`, `LoadingIndicator`
across 24 screens).

✅ `WrenchGearLoadingIndicator` — a gear rotating with a wrench orbiting it,
shown as a full-screen overlay on `create_booking_screen.dart` while
`CreateBookingSubmitting`, with captions cycling through "Preparing your
booking" → "Contacting the workshop" → "Scheduling your appointment" →
"Confirming your booking" every 900ms until the real request resolves.

✅ `TirePullToRefresh` — applied to My Vehicles and Find a Workshop lists.
**Caveat, not a fabrication**: Flutter's `RefreshIndicator` only lets you tint
its built-in circular glyph, not swap in custom artwork, without a
considerably larger custom scroll-physics widget. What shipped is a themed
(dark card + blue glow) wrapper around the stock indicator, not a literal
spinning-tire silhouette during the pull gesture. If a literal tire shape
during the pull itself matters, that's a separate, bigger task.

## Batch 3 — Login & Register

- **Biometric login (Face ID / Touch ID)** — skipped per explicit user
  decision during planning. Needs the `local_auth` package added to
  `pubspec.yaml` plus native platform config (Info.plist / AndroidManifest
  entries); no external credentials required, but it's a distinct scoped
  task.
- **Social login (Google / Apple)** — skipped per explicit user decision.
  Needs `google_sign_in` / `sign_in_with_apple` packages plus OAuth
  credentials/configuration the user has to provide (Google Cloud console
  app, Apple Developer capability). Cannot be done from code alone.
- **Workshop info captured during signup** — skipped, not blocked. The app
  already has a dedicated `/workshop/setup` route (`EditWorkshopScreen`) for
  a workshop owner to fill in their profile after registering. Adding
  workshop fields to the register form would create two disconnected places
  to enter the same data, so the role selector was left as-is.

## Batch 5 — Home Content Sections

- **"Next Service Due" label on the vehicle hero card** — skipped.
  `VehicleModel` has no next-service-date/mileage-interval field. Rather than
  fabricate a due date, the label was omitted entirely.
  Needs: a real field (e.g. `nextServiceDueDate` or a service-interval rule)
  on `VehicleModel` + backend support.
- **Recommended Service section** — skipped for the same reason as above:
  no service-interval concept exists to honestly compute "due soon" from
  mileage. The plan's own spec said "only show if data is present" — there
  currently is no such data.
  Needs: a service-interval field/rule on the vehicle or a maintenance
  schedule concept from the backend.
- **Recently Visited Workshops section** — skipped. No visit-tracking
  mechanism exists anywhere in the app (nothing records when a user views a
  workshop's detail page).
  Needs: a lightweight local (SharedPreferences) or backend-tracked
  "recently viewed workshop IDs" list, written whenever a workshop detail
  screen opens.
- **"Continue Your Booking" banner** — skipped. There is no concept of an
  incomplete/draft booking anywhere in the booking-creation flow — bookings
  are submitted as a single completed action, nothing is persisted
  mid-flow.
  Needs: draft-state persistence in `create_booking_screen.dart` (e.g. save
  in-progress form state to `shared_preferences`, similar to what's planned
  for the Add Vehicle draft-save in Batch 6) plus dashboard logic to detect
  and surface it.
- **Promotions & Offers / Warsha News content** — implemented, but as
  clearly-commented **static sample data**, not real content. No
  promotions/discounts or news/announcements backend model exists yet.
  Needs: real API endpoints before this can show live content; the UI
  shell is ready to receive them.
- **Featured Workshop entrance stagger** — the 3 new sections (Promotions,
  Featured Workshop, Warsha News) don't have the per-section
  `EntranceFadeSlide` stagger that the rest of the dashboard uses. Skipped
  for time; not blocked by anything.

## Batch 6 — My Vehicles + Add/Edit Vehicle

- **Photo upload on Add/Edit Vehicle** — skipped this round. `image_picker`
  is already in `pubspec.yaml` and unused elsewhere, so it's not blocked —
  just not implemented yet. Needs: an image-picker UI section on the form,
  plus confirming whether `CreateVehicleRequestModel`/`UpdateVehicleRequestModel`
  or the upload flow expects a multipart image upload vs. a separate
  endpoint (not yet checked against the backend).
- **Draft persistence on Add Vehicle** (save in-progress form state to
  `shared_preferences`, restore on return) — skipped this round for time.
  Not blocked by anything; can be added the same way `_prefilled`/edit-mode
  state is already handled in `add_edit_vehicle_screen.dart`.
- **Maintenance summary / vehicle statistics / documents / recent activity /
  reminders sections** on My Vehicles — all skipped. Every one of these
  needs data that doesn't exist on `VehicleModel` today (service history,
  mileage-based intervals, insurance/registration documents, activity log).
  Same root cause as the Batch 5 "Recommended Service" skip — no backend
  concept to honestly render.

## Batch 7 — Find a Workshop

- **Map view toggle (List ↔ Map)** — skipped. `google_maps_flutter` is
  already a dependency and unused elsewhere, so it's not blocked by a
  missing package — just a substantial standalone feature (map rendering,
  markers, camera controls) that didn't fit this pass. Needs: a map screen/
  widget using the workshop lat/lng (both real fields) to place markers.
- **"Verified" badge** — skipped. `WorkshopModel` has `isPremium` and
  `isFeatured` (both used — Premium badge, Featured Workshop on the
  dashboard) but no separate "verified" concept. Didn't fabricate a badge
  for a field that doesn't exist.
- **Recently Visited Workshops / Recent Searches sections** — skipped, same
  root cause as the Batch 5 skip: no visit/search history tracking exists
  anywhere in the app yet.
- **"Recommended for your vehicle" section** (e.g. "BMW Specialists" based on
  the user's vehicle brand) — skipped. `workshop.services` is a flat list of
  plain strings (e.g. "Oil Change"), not structured brand-specialization
  data, so there's nothing to honestly match against a vehicle's brand.
- **Favorites as a separate top section/list** — implemented differently
  than specced: instead of a dedicated "Favorites" browse section, it's a
  toggle filter chip (❤ icon in the header) that filters the current list
  down to favorited workshops. Simpler, still delivers the core ask
  (surface your favorites), but isn't literally what was described.
- **Pull-to-refresh with the tire animation** — skipped here; ties back to
  the still-pending Batch 2 `TirePullToRefresh` wrapper.
- **Card "preview expand before opening details"** micro-interaction —
  skipped; tapping a card navigates straight to the detail page instead of
  an intermediate expand animation.

Implemented and backed by real data: distance (computed live via
`Geolocator.distanceBetween` using the workshop's real lat/lng — not
fabricated), Premium badge (`isPremium`), Open/Closed (`isOpen`), rating
and review count. Favorite toggle and category/rating/open-now/premium/
nearby filter chips, sort menu, searchable suggestions, "Quick Book"
(pushes to the existing booking-creation flow with the workshop
pre-selected), and workshops loading immediately on page open (using last
known location silently if permission already granted, otherwise the
default list — no cold-open permission prompt) are all fully wired.

## Batch 8 — Profile + Global Animation Pass

- **Subscription status on Profile** — skipped. `UserModel` has no
  subscription field; didn't fabricate one.
- **"Security" and "Support" profile sections** — skipped. The spec's
  color-mapping (Security→Purple, Support→Green) implies dedicated
  sections, but no `/security` or `/support` routes/screens exist anywhere
  in the router. Didn't add navigation to destinations that don't exist.
  Implemented instead: Account (Blue), Garage (Orange, on a new summary
  card above the menu), Notifications (Yellow), Legal (Gray), Logout (Red)
  — all backed by real existing routes.
- **Snackbars sliding from the top** — skipped. Flutter's `SnackBar` is
  bottom-anchored by design; making it appear from the top isn't a theme
  tweak, it's replacing the global `ScaffoldMessenger.showSnackBar` pattern
  everywhere with a custom overlay/toast system. Too large a change to fold
  into this pass — flagging as a separate task if wanted.
- **Bottom sheet spring-entrance + background blur** — skipped as a
  dedicated global change. `showModalBottomSheet` already has a slide-up
  entrance by default; the searchable-picker sheet added in Batch 6 uses
  it as-is. A custom spring curve / backdrop blur wasn't added on top.
- **Text field focus animation** — already covered by the existing
  `InputDecorationTheme.focusedBorder` (Flutter animates the border
  transition between states by default); no extra work needed here.

Implemented: `LoadingIndicator` (the shared full-page loader used across
24 screens — customer, workshop, and admin) now uses `TireLoadingIndicator`
instead of the default `CircularProgressIndicator`. This was the single
remaining default spinner left anywhere in the app and also closes out
the last item from the Batch 2 log.

---

## Post-batch follow-up — Workshop favorites moved to the backend

The Batch 7 entry above ("Favorites as a separate top section/list") noted
favorites were local-only via `SharedPreferences`. That has since changed:
a `FavoriteWorkshop` entity/table, `POST/DELETE/GET api/FavoriteWorkshop`
endpoints, and a `dotnet ef` migration were added on the backend, and
`workshop_search_screen.dart` now reads/writes favorites through
`WorkshopRepository` instead of local storage. Favorites now sync across
devices and survive reinstalls. The "separate top section" UX gap noted
above still stands — this only fixed the storage layer, not the browsing
pattern.

## Not yet started (later batches, not "skipped")

Batches 6–9 (My Vehicles/Add Vehicle, Find a Workshop, Profile + global
animation pass, and the optional-extras batch: loyalty program, fuel
widget, emergency SOS, AI insight quotes, vehicle documents, vehicle
statistics) haven't been executed yet — they're scheduled, not dropped.
Entries will be added here if anything inside them ends up skipped once
implemented.
