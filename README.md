# EduLink Public Schools

A nationwide education management system designed for public schools, managed by government institutions.

## Features

### Core Modules
- **Attendance & Parent Communication** (Mandatory) - Track student attendance and notify parents
- **Offline Digital Library** - Access educational resources without internet
- **Inter-School Quiz & Competition** - Engage students across schools

## User Roles

1. **Super Admin** - Government institution administrators
2. **District Officer** - Manages schools within a district
3. **School Admin** - Principal/Head of school
4. **Teacher** - Manages classes and students
5. **Student** - Accesses learning materials
6. **Parent** - Views child's progress and receives notifications

## Technology Stack

- **Frontend**: Flutter (Material Design)
- **Backend**: Supabase (PostgreSQL, Auth, Storage)
- **Local Storage**: Hive (Offline-first)
- **State Management**: BLoC Pattern

## Project Structure

```
lib/
├── main.dart                          # App entry point
├── app.dart                           # Material App configuration
├── core/
│   ├── config/
│   │   ├── supabase_config.dart      # Supabase initialization
│   │   └── app_config.dart            # App-wide configuration
│   ├── constants/
│   │   ├── app_constants.dart         # General constants
│   │   └── db_constants.dart          # Database constants
│   ├── error/
│   │   └── failures.dart              # Error handling
│   ├── network/
│   │   └── connectivity_service.dart  # Network monitoring
│   └── theme/
│       └── app_theme.dart             # Material theme
├── data/
│   ├── models/                        # Data models
│   ├── repositories/                  # Data access layer
│   └── local/                         # Hive adapters
├── features/
│   ├── auth/                          # Authentication
│   ├── attendance/                    # Attendance tracking
│   ├── library/                       # Digital library
│   └── dashboard/                     # Role-based dashboards
└── shared/
    └── widgets/                       # Reusable widgets
```

## Getting Started

### Prerequisites
- Flutter SDK (3.2.0 or higher)
- Android Studio / VS Code
- Supabase account

### Setup

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd edulink
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Supabase**
   - Create a Supabase project
   - Copy the URL and Anon Key
   - Create `.env` file in project root:
     ```
     SUPABASE_URL=your_supabase_url
     SUPABASE_ANON_KEY=your_supabase_anon_key
     ```

4. **Run database migrations**
   - Execute the SQL in `supabase/schema.sql` in your Supabase SQL editor

5. **Generate Hive adapters**
   ```bash
   flutter pub run build_runner build
   ```

6. **Run the app**
   ```bash
   flutter run
   ```

## Database Schema

See `supabase/schema.sql` for the complete database schema including:
- User roles and permissions
- Schools and districts
- Students and classes
- Attendance records
- Library resources

## Security Considerations

- Row Level Security (RLS) enabled on all tables
- Role-based access control
- Offline data encryption with Hive
- Regular security audits required

## Contributing

This is a government-managed project. Contributions must follow the established code review process.

## License

Proprietary - Government of [Country Name]
