# EduLink Development Guide

## For Beginner-Intermediate Developers

This guide will help you understand the codebase and extend the application.

## Table of Contents

1. [Understanding the Architecture](#understanding-the-architecture)
2. [Key Concepts](#key-concepts)
3. [Adding New Features](#adding-new-features)
4. [Common Tasks](#common-tasks)
5. [Best Practices](#best-practices)
6. [Using GitHub Copilot](#using-github-copilot)

---

## Understanding the Architecture

### BLoC Pattern (Business Logic Component)

EduLink uses the BLoC pattern for state management. Here's how it works:

```
User Action → Event → BLoC → State → UI Update
```

**Example: Login Flow**

1. User enters credentials and taps "Login"
2. UI sends `AuthSignInRequested` event to `AuthBloc`
3. BLoC processes the event, calls repository
4. BLoC emits new state (`AuthLoading`, then `AuthAuthenticated` or `AuthError`)
5. UI rebuilds based on new state

### Folder Structure Explained

```
lib/
├── core/                     # Core functionality used everywhere
│   ├── config/              # Configuration files
│   ├── constants/           # String constants, enums
│   ├── error/               # Error/failure classes
│   ├── network/             # Network monitoring
│   └── theme/               # UI theme
│
├── data/                     # Data layer
│   ├── models/              # Data structures (User, Student, etc.)
│   ├── repositories/        # Data access (API + local storage)
│   └── local/               # Offline storage using Hive
│
├── features/                 # Feature modules
│   ├── auth/                # Authentication feature
│   │   ├── bloc/           # State management
│   │   └── screens/        # UI screens
│   ├── dashboard/          # Dashboard feature
│   └── attendance/         # Attendance tracking
│
└── shared/                   # Shared/reusable code
    └── widgets/             # Common UI widgets
```

---

## Key Concepts

### 1. Models

Models represent data structures:

```dart
// Example: UserModel
class UserModel {
  final String id;
  final String email;
  final String fullName;
  final String role;
  
  // Convert JSON from API to Dart object
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      email: json['email'],
      fullName: json['full_name'],
      role: json['role'],
    );
  }
  
  // Convert Dart object to JSON for API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'role': role,
    };
  }
}
```

### 2. Repositories

Repositories handle data access (both API and local storage):

```dart
// Example: AuthRepository
class AuthRepository {
  // Sign in user using Supabase
  Future<UserModel> signIn(String email, String password) async {
    final response = await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
    
    // Fetch user profile from database
    final userData = await supabase
        .from('users')
        .select()
        .eq('id', response.user!.id)
        .single();
    
    return UserModel.fromJson(userData);
  }
}
```

### 3. BLoCs

BLoCs manage state and business logic:

```dart
// Example: AuthBloc
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository repository;
  
  AuthBloc({required this.repository}) : super(AuthInitial()) {
    // When AuthSignInRequested event is received
    on<AuthSignInRequested>((event, emit) async {
      // Show loading state
      emit(AuthLoading());
      
      try {
        // Call repository to sign in
        final user = await repository.signIn(
          event.email,
          event.password,
        );
        
        // Emit success state with user data
        emit(AuthAuthenticated(user: user));
      } catch (error) {
        // Emit error state
        emit(AuthError(message: error.toString()));
      }
    });
  }
}
```

### 4. Screens/Widgets

Screens build UI and respond to state changes:

```dart
// Example: Login Screen
class LoginScreen extends StatelessWidget {
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      // Listen for state changes
      listener: (context, state) {
        if (state is AuthError) {
          // Show error message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      // Build UI based on state
      builder: (context, state) {
        if (state is AuthLoading) {
          return CircularProgressIndicator();
        }
        
        return LoginForm(); // Your login form
      },
    );
  }
}
```

---

## Adding New Features

### Step-by-Step: Adding a "Grades" Feature

#### Step 1: Create Model

Create `lib/data/models/grade_model.dart`:

```dart
class GradeModel {
  final String id;
  final String studentId;
  final String subject;
  final double score;
  final DateTime date;
  
  GradeModel({
    required this.id,
    required this.studentId,
    required this.subject,
    required this.score,
    required this.date,
  });
  
  factory GradeModel.fromJson(Map<String, dynamic> json) {
    return GradeModel(
      id: json['id'],
      studentId: json['student_id'],
      subject: json['subject'],
      score: (json['score'] as num).toDouble(),
      date: DateTime.parse(json['date']),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_id': studentId,
      'subject': subject,
      'score': score,
      'date': date.toIso8601String(),
    };
  }
}
```

#### Step 2: Create Repository

Create `lib/data/repositories/grade_repository.dart`:

```dart
class GradeRepository {
  final SupabaseClient _client = SupabaseConfig.client;
  
  // Fetch grades for a student
  Future<List<GradeModel>> getStudentGrades(String studentId) async {
    final response = await _client
        .from('grades')
        .select()
        .eq('student_id', studentId)
        .order('date', ascending: false);
    
    return (response as List)
        .map((json) => GradeModel.fromJson(json))
        .toList();
  }
  
  // Add new grade
  Future<GradeModel> addGrade(GradeModel grade) async {
    final response = await _client
        .from('grades')
        .insert(grade.toJson())
        .select()
        .single();
    
    return GradeModel.fromJson(response);
  }
}
```

#### Step 3: Create BLoC

Create `lib/features/grades/bloc/grade_bloc.dart`:

```dart
// Events
abstract class GradeEvent {}

class GradeFetchRequested extends GradeEvent {
  final String studentId;
  GradeFetchRequested(this.studentId);
}

// States
abstract class GradeState {}

class GradeInitial extends GradeState {}
class GradeLoading extends GradeState {}
class GradeLoaded extends GradeState {
  final List<GradeModel> grades;
  GradeLoaded(this.grades);
}
class GradeError extends GradeState {
  final String message;
  GradeError(this.message);
}

// BLoC
class GradeBloc extends Bloc<GradeEvent, GradeState> {
  final GradeRepository repository;
  
  GradeBloc({required this.repository}) : super(GradeInitial()) {
    on<GradeFetchRequested>((event, emit) async {
      emit(GradeLoading());
      
      try {
        final grades = await repository.getStudentGrades(event.studentId);
        emit(GradeLoaded(grades));
      } catch (error) {
        emit(GradeError(error.toString()));
      }
    });
  }
}
```

#### Step 4: Create Screen

Create `lib/features/grades/screens/grades_screen.dart`:

```dart
class GradesScreen extends StatelessWidget {
  final String studentId;
  
  const GradesScreen({required this.studentId});
  
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GradeBloc(
        repository: GradeRepository(),
      )..add(GradeFetchRequested(studentId)),
      child: Scaffold(
        appBar: AppBar(title: Text('Grades')),
        body: BlocBuilder<GradeBloc, GradeState>(
          builder: (context, state) {
            if (state is GradeLoading) {
              return CircularProgressIndicator();
            }
            
            if (state is GradeError) {
              return Text('Error: ${state.message}');
            }
            
            if (state is GradeLoaded) {
              return ListView.builder(
                itemCount: state.grades.length,
                itemBuilder: (context, index) {
                  final grade = state.grades[index];
                  return ListTile(
                    title: Text(grade.subject),
                    subtitle: Text(
                      DateFormat('MMM dd, yyyy').format(grade.date),
                    ),
                    trailing: Text(
                      '${grade.score}%',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                },
              );
            }
            
            return SizedBox();
          },
        ),
      ),
    );
  }
}
```

#### Step 5: Add Database Table

In Supabase SQL Editor, run:

```sql
CREATE TABLE grades (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    student_id UUID NOT NULL REFERENCES students(id),
    subject VARCHAR(100) NOT NULL,
    score DECIMAL(5, 2) NOT NULL,
    date DATE NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_grades_student_id ON grades(student_id);
```

#### Step 6: Add Route

In `lib/app.dart`, add route:

```dart
routes: {
  '/grades': (context) => GradesScreen(
    studentId: 'student-id-here', // Pass from arguments
  ),
}
```

---

## Common Tasks

### Task 1: Making API Calls

```dart
// GET request
final data = await supabase
    .from('table_name')
    .select()
    .eq('column', 'value');

// INSERT
await supabase
    .from('table_name')
    .insert({'column': 'value'});

// UPDATE
await supabase
    .from('table_name')
    .update({'column': 'new_value'})
    .eq('id', 'some-id');

// DELETE
await supabase
    .from('table_name')
    .delete()
    .eq('id', 'some-id');
```

### Task 2: Storing Data Offline

```dart
// Save data
final storage = LocalStorageService();
await storage.save('box_name', 'key', {'data': 'value'});

// Retrieve data
final data = storage.get('box_name', 'key');

// Delete data
await storage.delete('box_name', 'key');
```

### Task 3: Checking User Permissions

```dart
// In any widget with access to AuthBloc
BlocBuilder<AuthBloc, AuthState>(
  builder: (context, state) {
    if (state is AuthAuthenticated) {
      final user = state.user;
      
      if (user.canManageAttendance) {
        // Show attendance management UI
      }
      
      if (user.isTeacher) {
        // Show teacher-specific features
      }
    }
    
    return Container();
  },
);
```

### Task 4: Showing Loading States

```dart
// In your BLoC
if (state is Loading) {
  return Center(child: CircularProgressIndicator());
}

// Or use the custom widget
if (state is Loading) {
  return LoadingIndicator(message: 'Loading data...');
}
```

---

## Best Practices

### 1. Error Handling

Always handle errors properly:

```dart
try {
  final result = await repository.fetchData();
  // Handle success
} on AuthException catch (e) {
  // Handle auth-specific errors
  print('Auth error: ${e.message}');
} on NetworkException catch (e) {
  // Handle network errors
  print('Network error: ${e.message}');
} catch (e) {
  // Handle unexpected errors
  print('Unexpected error: $e');
}
```

### 2. Null Safety

Always handle nullable values:

```dart
// Bad
String name = user.name; // Error if name is null

// Good
String name = user.name ?? 'Unknown'; // Provide default
String? name = user.name; // Or make variable nullable
```

### 3. Async/Await

Use async/await for asynchronous operations:

```dart
// Bad
repository.fetchData().then((data) {
  // Do something
}).catchError((error) {
  // Handle error
});

// Good
try {
  final data = await repository.fetchData();
  // Do something
} catch (error) {
  // Handle error
}
```

### 4. Code Organization

- One class per file
- Group related files in folders
- Use meaningful names
- Add comments for complex logic

### 5. Testing

Write tests for critical functionality:

```dart
test('UserModel fromJson creates correct object', () {
  final json = {
    'id': '123',
    'email': 'test@example.com',
    'full_name': 'Test User',
    'role': 'teacher',
  };
  
  final user = UserModel.fromJson(json);
  
  expect(user.id, '123');
  expect(user.email, 'test@example.com');
  expect(user.role, 'teacher');
});
```

---

## Using GitHub Copilot

GitHub Copilot is your AI pair programmer. Here's how to use it effectively:

### 1. Write Clear Comments

```dart
// Copilot responds well to clear intent

// Fetch all students in a class sorted by name
// Your cursor here - Copilot will suggest code
```

### 2. Start Writing Code

```dart
// Start typing and Copilot will suggest completions
Future<List<StudentModel>> fetchStudents() async {
  // Copilot suggests the rest
}
```

### 3. Ask for Specific Patterns

```dart
// Create a BLoC event for deleting a student
// Copilot will suggest proper event class
```

### 4. Request Validation Logic

```dart
// Validate email address
String? validateEmail(String? value) {
  // Copilot suggests validation code
}
```

### 5. Generate Test Cases

```dart
// Test case for user authentication
test('should authenticate user with valid credentials', () {
  // Copilot suggests test implementation
});
```

---

## Learning Resources

- **Flutter Documentation**: https://flutter.dev/docs
- **Dart Language Tour**: https://dart.dev/guides/language/language-tour
- **BLoC Pattern**: https://bloclibrary.dev
- **Supabase Docs**: https://supabase.com/docs
- **Material Design**: https://material.io/design

## Getting Help

1. Read error messages carefully
2. Check the relevant file comments
3. Search Flutter/Dart documentation
4. Ask GitHub Copilot for suggestions
5. Review similar code in the project

Remember: Every expert was once a beginner. Take it one step at a time! 🚀
