# EduLink Architecture Overview

## System Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                         PRESENTATION LAYER                        │
│                           (Flutter UI)                            │
├─────────────────────────────────────────────────────────────────┤
│                                                                   │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐          │
│  │    Login     │  │  Dashboards  │  │  Attendance  │          │
│  │    Screen    │  │  (6 Roles)   │  │    Module    │          │
│  └──────────────┘  └──────────────┘  └──────────────┘          │
│                                                                   │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐          │
│  │   Library    │  │    Reports   │  │   Settings   │          │
│  │   Module     │  │   (Future)   │  │   (Future)   │          │
│  └──────────────┘  └──────────────┘  └──────────────┘          │
│                                                                   │
└─────────────────────────────────────────────────────────────────┘
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                      STATE MANAGEMENT LAYER                       │
│                         (BLoC Pattern)                            │
├─────────────────────────────────────────────────────────────────┤
│                                                                   │
│    ┌──────────┐   ┌──────────┐   ┌──────────┐                  │
│    │   Auth   │   │Attendance│   │ Library  │                  │
│    │   BLoC   │   │   BLoC   │   │   BLoC   │                  │
│    └────┬─────┘   └────┬─────┘   └────┬─────┘                  │
│         │              │              │                          │
│         │    Events ◄──┼──► States    │                          │
│         │              │              │                          │
└─────────┼──────────────┼──────────────┼──────────────────────────┘
          ▼              ▼              ▼
┌─────────────────────────────────────────────────────────────────┐
│                         DATA LAYER                                │
│                      (Repositories)                               │
├─────────────────────────────────────────────────────────────────┤
│                                                                   │
│  ┌────────────────┐  ┌─────────────────┐  ┌─────────────────┐  │
│  │      Auth      │  │   Attendance    │  │     Library     │  │
│  │   Repository   │  │   Repository    │  │   Repository    │  │
│  └────────┬───────┘  └────────┬────────┘  └────────┬────────┘  │
│           │                   │                     │            │
│           └───────────────────┼─────────────────────┘            │
│                               │                                  │
└───────────────────────────────┼──────────────────────────────────┘
                                ▼
         ┌──────────────────────────────────────┐
         │                                      │
         │         OFFLINE-FIRST LOGIC          │
         │                                      │
         │   ┌──────────────┐  ┌─────────────┐ │
         │   │ Is Connected?│  │   Network   │ │
         │   └──────┬───────┘  │  Monitor    │ │
         │          │           └─────────────┘ │
         │    YES───┴───NO                      │
         │     │         │                      │
         │     ▼         ▼                      │
         └─────┼─────────┼──────────────────────┘
               │         │
               │         │
    ┌──────────▼─┐    ┌─▼──────────┐
    │            │    │            │
    │  SUPABASE  │    │    HIVE    │
    │  (Cloud)   │    │  (Local)   │
    │            │    │            │
    └────────────┘    └────────────┘
         │                  │
         │                  │
         ▼                  ▼
    ┌────────────┐    ┌──────────┐
    │ PostgreSQL │    │  Device  │
    │  Database  │    │  Storage │
    └────────────┘    └──────────┘
```

## Data Flow: User Login Example

```
┌────────────┐
│   User     │ 1. Enter email/password
│  (Screen)  ├─────────────────────────┐
└────────────┘                         │
                                       ▼
                             ┌─────────────────┐
                             │   Login Screen  │ 2. Create Event
                             └────────┬────────┘
                                      │
                                      │ AuthSignInRequested
                                      ▼
                             ┌─────────────────┐
                             │    Auth BLoC    │ 3. Process Event
                             └────────┬────────┘
                                      │
                                      │ Call Repository
                                      ▼
                             ┌─────────────────┐
                             │  Auth Repo      │ 4. Make API Call
                             └────────┬────────┘
                                      │
                                      │ HTTP Request
                                      ▼
                             ┌─────────────────┐
                             │    Supabase     │ 5. Authenticate
                             │      Auth       │
                             └────────┬────────┘
                                      │
                                      │ Response (User Data)
                                      ▼
                             ┌─────────────────┐
                             │  Auth Repo      │ 6. Parse Response
                             └────────┬────────┘
                                      │
                                      │ Return UserModel
                                      ▼
                             ┌─────────────────┐
                             │    Auth BLoC    │ 7. Emit State
                             └────────┬────────┘
                                      │
                                      │ AuthAuthenticated(user)
                                      ▼
┌────────────┐             ┌─────────────────┐
│  Dashboard │◄────────────┤  Login Screen   │ 8. Navigate
│   Screen   │             │  (BlocListener) │
└────────────┘             └─────────────────┘
```

## Data Flow: Offline Attendance Marking

```
┌────────────┐
│  Teacher   │ 1. Mark Attendance (No Internet)
└──────┬─────┘
       │
       ▼
┌─────────────────┐
│   Attendance    │ 2. Create Event
│     Screen      │
└────────┬────────┘
         │
         │ AttendanceSubmitted
         ▼
┌─────────────────┐
│   Attendance    │ 3. Process
│      BLoC       │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│   Attendance    │ 4. Check Network
│      Repo       │
└────────┬────────┘
         │
         │ No Internet!
         ▼
┌─────────────────┐
│      Hive       │ 5. Save Locally
│   (Local DB)    │    + Mark as Unsynced
└────────┬────────┘
         │
         │ Success
         ▼
┌─────────────────┐
│   Attendance    │ 6. Emit Success State
│      BLoC       │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│   Attendance    │ 7. Show Success Message
│     Screen      │    "Saved Offline"
└─────────────────┘

... Later, when internet returns ...

┌─────────────────┐
│   Connectivity  │ 1. Detect Connection
│     Service     │
└────────┬────────┘
         │
         │ Online!
         ▼
┌─────────────────┐
│   Sync Service  │ 2. Trigger Sync
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│      Hive       │ 3. Get Unsynced Data
└────────┬────────┘
         │
         │ Unsynced Records
         ▼
┌─────────────────┐
│   Attendance    │ 4. Upload to Server
│      Repo       │
└────────┬────────┘
         │
         │ HTTP POST
         ▼
┌─────────────────┐
│    Supabase     │ 5. Save to Database
└────────┬────────┘
         │
         │ Success Response
         ▼
┌─────────────────┐
│      Hive       │ 6. Mark as Synced
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│   Notification  │ 7. Notify User
│     "Synced!"   │
└─────────────────┘
```

## Component Responsibilities

### Presentation Layer (UI)
- Display data to users
- Capture user input
- Show loading/error states
- Navigate between screens
- **Does NOT** contain business logic

### State Management (BLoC)
- Receive events from UI
- Execute business logic
- Call repositories
- Emit states to UI
- **Does NOT** directly access database

### Data Layer (Repositories)
- Abstract data source (API vs Local)
- Handle network requests
- Parse responses to models
- Manage caching
- **Does NOT** contain UI code

### Local Storage (Hive)
- Store data on device
- Fast key-value storage
- Offline data access
- Sync queue management

### Backend (Supabase)
- PostgreSQL database
- Authentication
- File storage
- Real-time subscriptions
- Row Level Security

## Security Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    Flutter App (Client)                  │
├─────────────────────────────────────────────────────────┤
│                                                          │
│  User Login → JWT Token → Stored Securely               │
│                                                          │
│  All API Calls Include:                                 │
│  • Authorization: Bearer <JWT_TOKEN>                    │
│  • User Role embedded in token                          │
│                                                          │
└──────────────────────┬──────────────────────────────────┘
                       │
                       │ HTTPS Only
                       ▼
┌─────────────────────────────────────────────────────────┐
│                  Supabase (Server)                       │
├─────────────────────────────────────────────────────────┤
│                                                          │
│  1. Verify JWT Token ✓                                  │
│  2. Extract User ID and Role                            │
│  3. Apply Row Level Security (RLS)                      │
│                                                          │
│     RLS Policies Check:                                 │
│     • Is user authorized?                               │
│     • Can access this row?                              │
│     • Role has permission?                              │
│                                                          │
│  4. Return ONLY authorized data                         │
│                                                          │
└─────────────────────────────────────────────────────────┘
```

## Folder Structure (Detailed)

```
lib/
│
├── main.dart                        # App entry, initialization
├── app.dart                         # MaterialApp config
│
├── core/                            # Core utilities
│   ├── config/
│   │   ├── app_config.dart         # Environment config
│   │   └── supabase_config.dart    # Supabase setup
│   ├── constants/
│   │   ├── app_constants.dart      # App-wide constants
│   │   └── db_constants.dart       # Database constants
│   ├── error/
│   │   └── failures.dart           # Error types
│   ├── network/
│   │   └── connectivity_service.dart # Network monitoring
│   └── theme/
│       └── app_theme.dart          # Material theme
│
├── data/                            # Data layer
│   ├── models/                      # Data structures
│   │   ├── user_model.dart
│   │   ├── student_model.dart
│   │   ├── school_model.dart
│   │   └── attendance_model.dart
│   ├── repositories/                # Data access
│   │   └── auth_repository.dart
│   └── local/                       # Local storage
│       └── local_storage_service.dart
│
├── features/                        # Feature modules
│   ├── auth/
│   │   ├── bloc/
│   │   │   ├── auth_bloc.dart
│   │   │   ├── auth_event.dart
│   │   │   └── auth_state.dart
│   │   └── screens/
│   │       └── login_screen.dart
│   ├── dashboard/
│   │   └── screens/
│   │       └── dashboard_screen.dart
│   ├── attendance/
│   │   └── screens/
│   │       └── attendance_screen.dart
│   └── library/
│       └── screens/
│           └── library_screen.dart
│
└── shared/                          # Shared code
    └── widgets/
        └── common_widgets.dart
```

## Technology Stack

```
┌─────────────────────────────────────────────┐
│              Frontend                        │
├─────────────────────────────────────────────┤
│  • Flutter 3.2+ (Dart)                      │
│  • Material Design 3                        │
│  • BLoC (State Management)                  │
│  • Hive (Local Database)                    │
│  • Connectivity Plus (Network Monitor)      │
└─────────────────────────────────────────────┘

┌─────────────────────────────────────────────┐
│              Backend                         │
├─────────────────────────────────────────────┤
│  • Supabase (BaaS)                          │
│  • PostgreSQL 15+ (Database)                │
│  • Supabase Auth (Authentication)           │
│  • Supabase Storage (File Storage)          │
│  • Row Level Security (Authorization)       │
└─────────────────────────────────────────────┘

┌─────────────────────────────────────────────┐
│            Infrastructure                    │
├─────────────────────────────────────────────┤
│  • Android (Primary Target)                 │
│  • Google Play Store (Distribution)         │
│  • Git (Version Control)                    │
└─────────────────────────────────────────────┘
```

## Deployment Architecture

```
                    ┌──────────────┐
                    │              │
                    │   Teachers   │
                    │   Students   │
                    │   Parents    │
                    │              │
                    └──────┬───────┘
                           │
                           │ Download from
                           ▼
                    ┌──────────────┐
                    │              │
                    │ Google Play  │
                    │    Store     │
                    │              │
                    └──────┬───────┘
                           │
                           │ APK
                           ▼
                    ┌──────────────┐
                    │              │
                    │ Android App  │
                    │  (Flutter)   │
                    │              │
                    └──────┬───────┘
                           │
                           │ HTTPS/API
                           ▼
                    ┌──────────────┐
                    │              │
                    │   Supabase   │
                    │ (Cloud/Self) │
                    │              │
                    └──────┬───────┘
                           │
                           ▼
                    ┌──────────────┐
                    │              │
                    │ PostgreSQL   │
                    │   Database   │
                    │              │
                    └──────────────┘
```

## Scaling Strategy

### Phase 1: Pilot (1-2 schools, ~500 users)
- Single Supabase project
- Free tier sufficient
- Manual backups

### Phase 2: District (10-20 schools, ~5,000 users)
- Upgrade Supabase tier
- Automated backups
- Basic monitoring

### Phase 3: Regional (100+ schools, ~50,000 users)
- Supabase Pro tier
- CDN for resources
- Load balancing
- Advanced monitoring

### Phase 4: National (1000+ schools, ~500,000+ users)
- Multiple Supabase instances
- Geographic distribution
- Advanced caching
- Microservices architecture (future)

---

This architecture supports:
✅ Scalability (from pilot to national)
✅ Reliability (offline-first)
✅ Security (RLS, JWT, HTTPS)
✅ Maintainability (clean architecture)
✅ Extensibility (modular design)
