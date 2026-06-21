# Warsha App — Screen Structure Guide

## Folder Structure

```
lib/
├── main.dart                        # Entry point
├── app.dart                         # MaterialApp with router, theme, localization
├── injection_container.dart         # GetIt dependency injection
│
├── core/
│   ├── constants/
│   │   ├── api_constants.dart       # All API endpoint paths
│   │   └── app_constants.dart       # App-wide constants
│   ├── enums/
│   │   └── app_enums.dart           # BookingStatus, JobStatus, UserRole, etc.
│   ├── error/
│   │   ├── exceptions.dart          # ServerException, NetworkException, etc.
│   │   └── failures.dart            # Failure sealed class for Either pattern
│   ├── network/
│   │   ├── dio_client.dart          # Dio instance configuration
│   │   ├── auth_interceptor.dart    # Token attach + 401 auto-refresh
│   │   └── error_interceptor.dart   # Parse API errors into exceptions
│   ├── storage/
│   │   └── secure_storage.dart      # Token storage wrapper
│   ├── theme/
│   │   ├── app_colors.dart          # Color palette
│   │   └── app_theme.dart           # Material 3 ThemeData
│   ├── router/
│   │   ├── app_router.dart          # GoRouter with auth guard
│   │   └── shell_screens.dart       # Bottom nav shells (Customer & Workshop)
│   └── widgets/                     # Shared reusable widgets
│       ├── app_text_field.dart
│       ├── app_button.dart
│       ├── loading_indicator.dart
│       ├── error_view.dart
│       ├── empty_state.dart
│       ├── status_badge.dart
│       ├── confirm_dialog.dart
│       └── rating_stars.dart
│
├── generated/                       # Auto-generated localization (DO NOT EDIT)
│   ├── app_localizations.dart
│   ├── app_localizations_ar.dart
│   └── app_localizations_en.dart
│
└── features/
    ├── auth/
    ├── user/
    ├── vehicle/
    ├── lookup/
    ├── workshop/
    ├── booking/
    ├── job/
    ├── review/
    ├── notification/
    ├── dashboard/
    └── ai_chat/
```

---

## Feature Structure Pattern

Every feature follows **Clean Architecture**:

```
feature_name/
├── data/
│   ├── models/           # JSON-serializable models (extend domain entities)
│   ├── datasources/      # Remote API calls using DioClient
│   └── repositories/     # Repository implementation (returns Either<Failure, T>)
├── domain/
│   ├── entities/         # Pure Dart classes (no framework deps)
│   ├── repositories/     # Abstract repository interfaces
│   └── usecases/         # Single-responsibility use case classes
└── presentation/
    ├── bloc/ or cubit/   # State management
    ├── screens/          # Full-page screens
    └── widgets/          # Feature-specific widgets
```

---

## Screens by Feature

### 🔐 Auth (`features/auth/presentation/screens/`)

| File | Route | Role | Description |
|------|-------|------|-------------|
| `onboarding_screen.dart` | `/onboarding` | All | 3-page welcome slider |
| `login_screen.dart` | `/login` | All | Email + password login |
| `register_screen.dart` | `/register` | All | Register with role selection |

---

### 👤 User/Profile (`features/user/presentation/screens/`)

| File | Route | Role | Description |
|------|-------|------|-------------|
| `profile_screen.dart` | `/customer/profile` or `/workshop/profile` | All | View profile, language switch, logout, delete account |
| `edit_profile_screen.dart` | `/*/profile/edit` | All | Edit full name, profile image |
| `change_password_screen.dart` | `/*/profile/password` | All | Current + new password form |

---

### 🚗 Vehicle (`features/vehicle/presentation/screens/`)

| File | Route | Role | Description |
|------|-------|------|-------------|
| `vehicles_screen.dart` | `/customer/vehicles` | Customer | List of user's vehicles with add button |
| `vehicle_detail_screen.dart` | `/customer/vehicles/:id` | Customer | Full vehicle info + edit/delete |
| `vehicle_form_screen.dart` | `/customer/vehicles/add` or `/customer/vehicles/:id/edit` | Customer | Create/edit vehicle form (brand→model cascade) |

**Widgets:** `vehicle_card.dart`

---

### 🏭 Workshop (`features/workshop/presentation/screens/`)

| File | Route | Role | Description |
|------|-------|------|-------------|
| `workshop_search_screen.dart` | `/customer/workshops/search` | Customer | Text search + results list (shows open/closed badge) |
| `workshop_map_screen.dart` | `/customer/workshops/nearby` | Customer | Google Maps with workshop markers |
| `workshop_detail_screen.dart` | `/customer/workshops/:id` | All | Workshop info, services, working hours, reviews, open/closed status, "Book Now" |
| `my_workshop_screen.dart` | `/workshop/my-workshop` | Workshop Owner | View own workshop, toggle open/closed, manage working hours |
| `workshop_form_screen.dart` | `/workshop/my-workshop/create` or `/workshop/my-workshop/edit` | Workshop Owner | Create/edit workshop with map picker |
| `working_hours_screen.dart` | `/workshop/my-workshop/working-hours` | Workshop Owner | Set opening/closing times for each day of the week |

**Widgets:** `workshop_card.dart`, `workshop_service_chip.dart`, `working_hours_row.dart`, `open_closed_badge.dart`

---

### 📅 Booking (`features/booking/presentation/screens/`)

| File | Route | Role | Description |
|------|-------|------|-------------|
| `my_bookings_screen.dart` | `/customer/bookings` | Customer | List with status filter tabs |
| `booking_detail_screen.dart` | `/customer/bookings/:id` or `/workshop/requests/:id` | All | Full booking info + cancel/confirm/reject actions |
| `create_booking_screen.dart` | `/customer/bookings/create` | Customer | Multi-step: vehicle → service → date/time → notes |
| `booking_requests_screen.dart` | `/workshop/requests` | Workshop Owner | Pending bookings with confirm/reject buttons |

**Widgets:** `booking_card.dart`

---

### 🔧 Job (`features/job/presentation/screens/`)

| File | Route | Role | Description |
|------|-------|------|-------------|
| `jobs_screen.dart` | `/customer/jobs` or `/workshop/jobs` | All | List with status filter (role determines data source) |
| `job_detail_screen.dart` | `/customer/jobs/:id` or `/workshop/jobs/:id` | All | Status timeline, notes; owner can update status + add notes |

**Widgets:** `job_card.dart`, `job_status_timeline.dart`

---

### ⭐ Review (`features/review/presentation/screens/`)

| File | Route | Role | Description |
|------|-------|------|-------------|
| `reviews_screen.dart` | `/customer/reviews` or `/workshop/reviews` | All | My reviews (customer) or workshop reviews (owner) |
| `create_review_screen.dart` | `/customer/reviews/create` | Customer | Rating stars + comment (triggered from completed booking) |

**Widgets:** `review_card.dart` (includes optional reply display)

---

### 🔔 Notification (`features/notification/presentation/screens/`)

| File | Route | Role | Description |
|------|-------|------|-------------|
| `notifications_screen.dart` | `/customer/notifications` or `/workshop/notifications` | All | List with read/unread styling, "Mark all read" |

---

### 📊 Dashboard (`features/dashboard/presentation/screens/`)

| File | Route | Role | Description |
|------|-------|------|-------------|
| `customer_home_screen.dart` | `/customer/home` | Customer | Stat cards (vehicles, bookings, notifications, reminders) + quick actions |
| `workshop_home_screen.dart` | `/workshop/home` | Workshop Owner | Stat cards (today's bookings, active jobs, rating) + recent reviews |

---

### 🤖 AI Chat (`features/ai_chat/presentation/screens/`)

| File | Route | Role | Description |
|------|-------|------|-------------|
| `ai_conversations_screen.dart` | `/customer/ai` | Customer | List of past conversations with delete |
| `ai_chat_screen.dart` | `/customer/ai/:id` or `/customer/ai/new` | Customer | Chat bubbles, vehicle selector, text input |

**Widgets:** `chat_bubble.dart`

---

## Navigation Structure

### Customer Bottom Nav (4 tabs)
1. **Home** → `customer_home_screen.dart`
2. **My Vehicles** → `vehicles_screen.dart`
3. **AI Chat** → `ai_conversations_screen.dart`
4. **Profile** → `profile_screen.dart`

### Workshop Owner Bottom Nav (4 tabs)
1. **Home** → `workshop_home_screen.dart`
2. **Requests** → `booking_requests_screen.dart`
3. **Jobs** → `jobs_screen.dart`
4. **Profile** → `profile_screen.dart`

---

## Data Layer Models to Create

Each model mirrors the backend DTO. Place in `features/<name>/data/models/`:

| Model File | Feature | Maps To (Backend DTO) |
|---|---|---|
| `auth_response_model.dart` | auth | AuthResponse |
| `user_model.dart` | auth | UserDto |
| `token_response_model.dart` | auth | TokenResponse |
| `vehicle_model.dart` | vehicle | VehicleDto |
| `lookup_model.dart` | lookup | LookupDto |
| `vehicle_model_dto.dart` | lookup | VehicleModelDto |
| `service_model.dart` | lookup | ServiceDto |
| `workshop_model.dart` | workshop | WorkshopDto (includes isOpen, workingHours[]) |
| `working_hours_model.dart` | workshop | WorkingHoursDto |
| `booking_model.dart` | booking | BookingDto |
| `job_model.dart` | job | JobDto |
| `job_note_model.dart` | job | JobNoteDto |
| `review_model.dart` | review | ReviewDto |
| `review_reply_model.dart` | review | ReviewReplyDto |
| `notification_model.dart` | notification | NotificationDto |
| `customer_dashboard_model.dart` | dashboard | (anonymous object) |
| `workshop_dashboard_model.dart` | dashboard | (anonymous object) |
| `ai_conversation_model.dart` | ai_chat | AiConversationDto |
| `ai_conversation_summary_model.dart` | ai_chat | AiConversationSummaryDto |
| `ai_message_model.dart` | ai_chat | AiMessageDto |
| `ai_response_model.dart` | ai_chat | AiResponseDto |

---

## Cubits/Blocs to Create

| File | Feature | Folder | Purpose |
|---|---|---|---|
| `auth_bloc.dart` | auth | `bloc/` | Login, register, logout, token check |
| `profile_cubit.dart` | user | `cubit/` | Load/update profile, change password |
| `locale_cubit.dart` | user | `cubit/` | Language switching |
| `lookup_cubit.dart` | lookup | `cubit/` | Cache all lookup data |
| `dashboard_cubit.dart` | dashboard | `cubit/` | Load role-specific dashboard |
| `vehicle_list_cubit.dart` | vehicle | `cubit/` | CRUD vehicle list |
| `vehicle_form_cubit.dart` | vehicle | `cubit/` | Create/update vehicle form |
| `workshop_search_cubit.dart` | workshop | `cubit/` | Search + nearby |
| `my_workshop_cubit.dart` | workshop | `cubit/` | Owner's workshop management, toggle open/closed, set working hours |
| `booking_list_cubit.dart` | booking | `cubit/` | Customer's bookings |
| `booking_requests_cubit.dart` | booking | `cubit/` | Workshop owner's pending requests |
| `create_booking_cubit.dart` | booking | `cubit/` | Booking form state |
| `job_list_cubit.dart` | job | `cubit/` | List with status filter |
| `job_detail_cubit.dart` | job | `cubit/` | Status update + notes |
| `review_list_cubit.dart` | review | `cubit/` | My reviews / workshop reviews |
| `create_review_cubit.dart` | review | `cubit/` | Submit review / reply |
| `notification_cubit.dart` | notification | `cubit/` | List + unread badge count |
| `ai_conversations_cubit.dart` | ai_chat | `cubit/` | List + delete conversations |
| `ai_chat_cubit.dart` | ai_chat | `cubit/` | Chat messages + ask question |
