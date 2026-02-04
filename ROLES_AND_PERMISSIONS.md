# EduLink Public Schools - User Roles & Permissions

## Overview

EduLink supports 6 distinct user roles, each with specific permissions and access levels. This document outlines what each role can do.

---

## 1. Super Admin (System Administrator)

**Who:** Government IT administrators managing the entire national system

**Access Level:** Full system access

### Permissions

✅ **Can Do:**
- View and manage all districts
- View and manage all schools nationwide
- Create/edit/deactivate any user account
- Access all system data and reports
- Configure system-wide settings
- View national-level analytics
- Manage feature flags (enable/disable modules)
- Access audit logs
- Perform system maintenance

❌ **Cannot Do:**
- N/A (Full access)

### Dashboard Features
- National statistics overview
- District management
- School management
- User management
- System configuration
- Analytics and reporting

---

## 2. District Officer

**Who:** Government officials managing schools within a specific district

**Access Level:** District-wide access

### Permissions

✅ **Can Do:**
- View all schools in their district
- View district-level reports and analytics
- Monitor attendance across district schools
- Access library resources
- View all users within their district
- Create school admin accounts
- Generate district reports

❌ **Cannot Do:**
- Access other districts' data
- Modify system-wide settings
- Create super admin accounts
- Access schools outside their district

### Dashboard Features
- District overview
- School list and statistics
- District-wide attendance reports
- Performance analytics
- Resource management

---

## 3. School Admin (Principal/Head of School)

**Who:** School principals or head teachers

**Access Level:** School-wide access

### Permissions

✅ **Can Do:**
- Manage their school's teachers
- Manage their school's students
- View school-wide attendance
- Create teacher and student accounts
- Upload library resources for their school
- Generate school reports
- Manage school classes
- View all classes and students in their school
- Configure school-specific settings

❌ **Cannot Do:**
- Access other schools' data
- Modify district or system settings
- Delete their own school
- Access district-level controls

### Dashboard Features
- School overview
- Teacher management
- Student management
- Class management
- Attendance overview
- Library management
- School reports

---

## 4. Teacher

**Who:** Classroom teachers

**Access Level:** Class-level access

### Permissions

✅ **Can Do:**
- Mark attendance for their classes
- View students in their classes
- Access and download library resources
- Upload resources to school library
- View attendance reports for their classes
- Record student grades (when module is enabled)
- Communicate with parents (when enabled)

❌ **Cannot Do:**
- View other teachers' classes
- Access school-wide management
- Create user accounts
- Delete students
- Access administrative features
- Modify school settings

### Dashboard Features
- My classes
- Mark attendance
- Student list
- Digital library
- Class reports
- Today's summary

---

## 5. Student

**Who:** Students enrolled in schools

**Access Level:** Personal data only

### Permissions

✅ **Can Do:**
- View their own attendance record
- Access digital library resources
- Download educational materials
- Participate in quizzes (when enabled)
- Join competitions (when enabled)
- View their own grades (when enabled)
- Update their profile (limited fields)

❌ **Cannot Do:**
- View other students' data
- Mark attendance
- Upload library resources
- Access teacher/admin features
- Modify class information
- View school-wide data

### Dashboard Features
- My attendance
- Digital library
- Quizzes (Phase 2)
- Competitions (Phase 2)
- My grades (when available)
- Learning resources

---

## 6. Parent

**Who:** Parents or guardians of students

**Access Level:** Child's data only

### Permissions

✅ **Can Do:**
- View their children's attendance
- Receive attendance notifications
- Access digital library
- View their children's grades (when enabled)
- Receive school announcements
- View their children's class information
- Contact teachers (when enabled)

❌ **Cannot Do:**
- View other students' data
- Mark attendance
- Access administrative features
- Upload resources
- Modify student information
- View school-wide data

### Dashboard Features
- My children
- Attendance records
- Notifications
- School updates
- Library access
- Contact information

---

## Permission Matrix

| Feature | Super Admin | District Officer | School Admin | Teacher | Student | Parent |
|---------|-------------|------------------|--------------|---------|---------|--------|
| View all districts | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ |
| View district data | ✅ | ✅ (own) | ❌ | ❌ | ❌ | ❌ |
| View all schools | ✅ | ✅ (district) | ❌ | ❌ | ❌ | ❌ |
| Manage school | ✅ | ❌ | ✅ (own) | ❌ | ❌ | ❌ |
| Create users | ✅ | ✅ (limited) | ✅ (limited) | ❌ | ❌ | ❌ |
| Mark attendance | ✅ | ❌ | ✅ | ✅ | ❌ | ❌ |
| View attendance | ✅ | ✅ | ✅ | ✅ | ✅ (own) | ✅ (child) |
| Upload resources | ✅ | ✅ | ✅ | ✅ | ❌ | ❌ |
| Download resources | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| View reports | ✅ | ✅ | ✅ | ✅ (limited) | ❌ | ❌ |
| System settings | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ |

---

## Security Notes

### Row Level Security (RLS)

All data access is controlled by PostgreSQL Row Level Security policies in Supabase:

1. **Users can only see data they're authorized to access**
2. **API calls are automatically filtered by role**
3. **No way to bypass permissions through the API**

### Best Practices

1. **Principle of Least Privilege**
   - Users only get permissions needed for their role
   - No unnecessary access granted

2. **Regular Audits**
   - Review user roles quarterly
   - Deactivate unused accounts
   - Check for permission creep

3. **Account Security**
   - Strong passwords required
   - Regular password changes recommended
   - Multi-factor authentication (future feature)

4. **Data Privacy**
   - Student data is protected
   - Parents only see their own children
   - Teachers only see their classes
   - Admins see aggregated data

---

## Role Assignment

### How to Assign Roles

**Super Admin:**
1. Go to Supabase Authentication
2. Create user
3. Add to `users` table with role `super_admin`

**District Officer:**
1. Super Admin creates account
2. Assigns to specific district
3. Role set to `district_officer`

**School Admin:**
1. Super Admin or District Officer creates account
2. Assigns to specific school
3. Role set to `school_admin`

**Teacher:**
1. School Admin creates account
2. Assigns to specific school
3. Role set to `teacher`
4. Link to classes via `teacher_class` table

**Student:**
1. School Admin creates account
2. Assigns to class
3. Role set to `student`

**Parent:**
1. School Admin creates account
2. Links to student(s) via `parent_student` table
3. Role set to `parent`

---

## Future Enhancements

Planned permission improvements:

1. **Granular Permissions**
   - Fine-grained control per feature
   - Custom role creation

2. **Temporary Access**
   - Time-limited permissions
   - Substitute teacher access

3. **Delegation**
   - School admin can delegate tasks
   - Deputy permissions

4. **Audit Trails**
   - Track all permission changes
   - Log data access

---

## Support

For questions about roles and permissions:
- Review this document
- Contact system administrator
- Check Supabase RLS policies in database
