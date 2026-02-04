# EduLink Public Schools - Setup Guide

## Prerequisites

1. **Flutter SDK** (3.2.0 or higher)
   - Download from: https://flutter.dev/docs/get-started/install
   - Verify installation: `flutter doctor`

2. **Android Studio** or **VS Code**
   - Android Studio: https://developer.android.com/studio
   - VS Code: https://code.visualstudio.com/

3. **Supabase Account** (Free tier works for MVP)
   - Sign up at: https://supabase.com

4. **Git** (for version control)
   - Download from: https://git-scm.com/

## Step 1: Clone and Setup Project

```bash
# Navigate to the project directory
cd edulink

# Install Flutter dependencies
flutter pub get

# Check for any issues
flutter doctor
```

## Step 2: Configure Supabase

### 2.1 Create a Supabase Project

1. Go to https://app.supabase.com
2. Click "New Project"
3. Fill in project details:
   - Name: EduLink
   - Database Password: (choose a strong password)
   - Region: (select closest to your users)
4. Wait for project to be created (2-3 minutes)

### 2.2 Get Your Supabase Credentials

1. In your Supabase dashboard, go to **Settings** → **API**
2. Copy these values:
   - **Project URL** (looks like: `https://xxxxx.supabase.co`)
   - **anon/public key** (long string starting with `eyJ...`)

### 2.3 Update Your Flutter App

1. Create a `.env` file in the project root:

```bash
cp .env.example .env
```

2. Edit `.env` and add your credentials:

```
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key-here
```

3. For now, also update `lib/core/config/app_config.dart`:

```dart
static const String supabaseUrl = 'https://your-project.supabase.co';
static const String supabaseAnonKey = 'your-anon-key-here';
```

## Step 3: Setup Database

### 3.1 Run Database Schema

1. In Supabase dashboard, go to **SQL Editor**
2. Click **New Query**
3. Open `supabase/schema.sql` in your project
4. Copy the entire contents
5. Paste into Supabase SQL Editor
6. Click **Run** (bottom right)
7. Wait for "Success" message

This creates:
- All tables (districts, schools, users, students, etc.)
- Indexes for performance
- Row Level Security policies
- Triggers for automatic timestamps

### 3.2 Verify Database Setup

In Supabase:
1. Go to **Table Editor**
2. You should see these tables:
   - districts
   - schools
   - users
   - classes
   - students
   - parent_student
   - teacher_class
   - attendance
   - library_resources
   - notifications

## Step 4: Create Your First User

### 4.1 Create Super Admin Account

1. In Supabase, go to **Authentication** → **Users**
2. Click **Add User**
3. Fill in:
   - Email: admin@edulink.gov
   - Password: (choose a strong password)
   - Auto Confirm User: ✓ (checked)
4. Click **Create User**
5. Copy the User ID (UUID)

### 4.2 Link User to Users Table

1. Go back to **SQL Editor**
2. Run this query (replace `USER_ID_HERE` with the UUID you copied):

```sql
INSERT INTO users (id, email, full_name, role, is_active)
VALUES (
  'USER_ID_HERE',
  'admin@edulink.gov',
  'System Administrator',
  'super_admin',
  true
);
```

## Step 5: Create Test Data (Optional)

### 5.1 Add a Test District

```sql
INSERT INTO districts (name, code, region)
VALUES ('Accra Metro', 'ACC001', 'Greater Accra');
```

### 5.2 Add a Test School

```sql
-- First, get the district_id from the districts table
-- Then insert school:
INSERT INTO schools (district_id, name, code, type, address)
VALUES (
  'DISTRICT_ID_HERE',
  'Accra Primary School',
  'APS001',
  'primary',
  '123 Main Street, Accra'
);
```

### 5.3 Create a Teacher Account

1. In **Authentication** → **Users**, add another user:
   - Email: teacher@edulink.gov
   - Password: teacher123
   
2. Link to users table:

```sql
INSERT INTO users (id, email, full_name, role, school_id, is_active)
VALUES (
  'TEACHER_USER_ID_HERE',
  'teacher@edulink.gov',
  'John Doe',
  'teacher',
  'SCHOOL_ID_HERE',
  true
);
```

## Step 6: Run the App

### 6.1 Connect Android Device or Emulator

**For Physical Device:**
1. Enable Developer Options on your Android phone
2. Enable USB Debugging
3. Connect phone to computer via USB
4. Verify: `flutter devices`

**For Emulator:**
1. Open Android Studio
2. Go to AVD Manager
3. Create/Start a virtual device
4. Verify: `flutter devices`

### 6.2 Run the App

```bash
# Run in debug mode
flutter run

# Or run in release mode (faster, but no hot reload)
flutter run --release
```

### 6.3 Login

Use the credentials you created:
- Email: `admin@edulink.gov`
- Password: (the password you set)

## Step 7: Verify Functionality

After logging in, test these features:

1. **Dashboard** - Should show Super Admin dashboard
2. **Navigation** - Try navigating to different sections
3. **Attendance** - Click on "Mark Attendance" 
4. **Library** - Visit Digital Library
5. **Logout** - Logout and login again

## Troubleshooting

### Problem: "Failed to initialize Supabase"

**Solution:**
1. Check your internet connection
2. Verify Supabase URL and Anon Key are correct
3. Make sure Supabase project is running (not paused)

### Problem: "Error 401" on login

**Solution:**
1. Verify user exists in Supabase Authentication
2. Check that user record exists in `users` table
3. Confirm email/password are correct

### Problem: "Row Level Security policy violation"

**Solution:**
1. Go to Supabase SQL Editor
2. Make sure all RLS policies were created
3. Verify user has correct role in `users` table

### Problem: App crashes on startup

**Solution:**
1. Run: `flutter clean`
2. Run: `flutter pub get`
3. Restart IDE
4. Try running again

### Problem: Can't see any data

**Solution:**
1. Check Supabase Table Editor
2. Verify test data was inserted
3. Check user's role and school_id in users table

## Next Steps

### Add More Users

1. Create more test accounts (teachers, students, parents)
2. Link them to appropriate schools
3. Test role-based access

### Configure for Production

1. Enable email verification in Supabase
2. Set up proper Row Level Security
3. Configure backup policies
4. Add monitoring and analytics

### Customize the App

1. Update branding (colors, logo)
2. Modify user roles if needed
3. Add additional features as required
4. Implement data synchronization logic

## Important Notes

### Security

- **Never commit `.env` file to git**
- Change default passwords immediately
- Enable 2FA for Supabase account
- Regularly review audit logs

### Data Privacy

- This system handles student data
- Ensure compliance with local data protection laws
- Implement proper data retention policies
- Train all users on data privacy

### Offline Mode

- App stores data locally using Hive
- Data syncs when internet is available
- Ensure devices have adequate storage
- Implement conflict resolution for data sync

## Support

For issues or questions:

1. Check the README.md for general information
2. Review code comments for implementation details
3. Consult Flutter documentation: https://flutter.dev
4. Consult Supabase documentation: https://supabase.com/docs

## Project Structure Reference

```
lib/
├── main.dart                          # App entry point
├── app.dart                           # App configuration
├── core/
│   ├── config/                        # App & Supabase config
│   ├── constants/                     # App-wide constants
│   ├── error/                         # Error handling
│   ├── network/                       # Connectivity service
│   └── theme/                         # App theme
├── data/
│   ├── models/                        # Data models
│   ├── repositories/                  # Data repositories
│   └── local/                         # Local storage
├── features/
│   ├── auth/                          # Authentication
│   │   ├── bloc/                      # Auth state management
│   │   └── screens/                   # Login screen
│   ├── dashboard/                     # Role-based dashboards
│   ├── attendance/                    # Attendance module
│   └── library/                       # Digital library
└── shared/
    └── widgets/                       # Reusable widgets
```

Good luck with your EduLink implementation! 🎓
