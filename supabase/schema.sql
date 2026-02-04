-- ================================================
-- EduLink Public Schools Database Schema
-- ================================================
-- This schema supports a nationwide public school management system
-- with offline-first capabilities and role-based access control.
--
-- Key Features:
-- - Multi-tenancy (Districts -> Schools -> Classes)
-- - Role-based permissions (6 user roles)
-- - Row Level Security (RLS) enabled on all tables
-- - Audit trails (created_at, updated_at, deleted_at)
-- - Soft deletes for data retention
--
-- Usage:
-- 1. Copy this entire file
-- 2. Go to your Supabase SQL Editor
-- 3. Paste and run
-- ================================================

-- ================================================
-- EXTENSIONS
-- ================================================
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ================================================
-- ENUMS
-- ================================================

-- User roles
CREATE TYPE user_role AS ENUM (
    'super_admin',
    'district_officer',
    'school_admin',
    'teacher',
    'student',
    'parent'
);

-- School types
CREATE TYPE school_type AS ENUM (
    'primary',
    'junior_high',
    'senior_high'
);

-- Gender
CREATE TYPE gender AS ENUM (
    'male',
    'female',
    'other'
);

-- Attendance status
CREATE TYPE attendance_status AS ENUM (
    'present',
    'absent',
    'late',
    'excused'
);

-- Library resource types
CREATE TYPE resource_type AS ENUM (
    'pdf',
    'video',
    'audio',
    'image',
    'document'
);

-- ================================================
-- DISTRICTS TABLE
-- ================================================
CREATE TABLE districts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    code VARCHAR(50) UNIQUE NOT NULL,
    region VARCHAR(100),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

CREATE INDEX idx_districts_code ON districts(code);
CREATE INDEX idx_districts_is_active ON districts(is_active);

-- ================================================
-- SCHOOLS TABLE
-- ================================================
CREATE TABLE schools (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    district_id UUID NOT NULL REFERENCES districts(id) ON DELETE RESTRICT,
    name VARCHAR(255) NOT NULL,
    code VARCHAR(50) UNIQUE NOT NULL,
    type school_type NOT NULL,
    address TEXT,
    phone_number VARCHAR(20),
    email VARCHAR(255),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

CREATE INDEX idx_schools_district_id ON schools(district_id);
CREATE INDEX idx_schools_code ON schools(code);
CREATE INDEX idx_schools_is_active ON schools(is_active);
CREATE INDEX idx_schools_type ON schools(type);

-- ================================================
-- USERS TABLE
-- ================================================
-- Links to Supabase auth.users
CREATE TABLE users (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email VARCHAR(255) UNIQUE NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    phone_number VARCHAR(20),
    role user_role NOT NULL,
    school_id UUID REFERENCES schools(id) ON DELETE SET NULL,
    district_id UUID REFERENCES districts(id) ON DELETE SET NULL,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_school_id ON users(school_id);
CREATE INDEX idx_users_district_id ON users(district_id);
CREATE INDEX idx_users_is_active ON users(is_active);

-- ================================================
-- CLASSES TABLE
-- ================================================
CREATE TABLE classes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    school_id UUID NOT NULL REFERENCES schools(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    grade_level VARCHAR(50),
    academic_year VARCHAR(20) NOT NULL,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

CREATE INDEX idx_classes_school_id ON classes(school_id);
CREATE INDEX idx_classes_academic_year ON classes(academic_year);
CREATE INDEX idx_classes_is_active ON classes(is_active);

-- ================================================
-- STUDENTS TABLE
-- ================================================
CREATE TABLE students (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    student_number VARCHAR(50) UNIQUE NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender gender NOT NULL,
    class_id UUID NOT NULL REFERENCES classes(id) ON DELETE RESTRICT,
    school_id UUID NOT NULL REFERENCES schools(id) ON DELETE CASCADE,
    parent_phone VARCHAR(20),
    parent_email VARCHAR(255),
    address TEXT,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

CREATE INDEX idx_students_student_number ON students(student_number);
CREATE INDEX idx_students_class_id ON students(class_id);
CREATE INDEX idx_students_school_id ON students(school_id);
CREATE INDEX idx_students_is_active ON students(is_active);

-- ================================================
-- PARENT_STUDENT TABLE (Many-to-Many)
-- ================================================
CREATE TABLE parent_student (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    parent_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    student_id UUID NOT NULL REFERENCES students(id) ON DELETE CASCADE,
    relationship VARCHAR(50), -- mother, father, guardian, etc.
    is_primary_contact BOOLEAN DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(parent_id, student_id)
);

CREATE INDEX idx_parent_student_parent_id ON parent_student(parent_id);
CREATE INDEX idx_parent_student_student_id ON parent_student(student_id);

-- ================================================
-- TEACHER_CLASS TABLE (Many-to-Many)
-- ================================================
CREATE TABLE teacher_class (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    teacher_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    class_id UUID NOT NULL REFERENCES classes(id) ON DELETE CASCADE,
    subject VARCHAR(100),
    is_class_teacher BOOLEAN DEFAULT false, -- Main/form teacher
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(teacher_id, class_id, subject)
);

CREATE INDEX idx_teacher_class_teacher_id ON teacher_class(teacher_id);
CREATE INDEX idx_teacher_class_class_id ON teacher_class(class_id);

-- ================================================
-- ATTENDANCE TABLE
-- ================================================
CREATE TABLE attendance (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    student_id UUID NOT NULL REFERENCES students(id) ON DELETE CASCADE,
    class_id UUID NOT NULL REFERENCES classes(id) ON DELETE CASCADE,
    date DATE NOT NULL,
    status attendance_status NOT NULL DEFAULT 'present',
    remarks TEXT,
    recorded_by UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(student_id, date) -- One attendance record per student per day
);

CREATE INDEX idx_attendance_student_id ON attendance(student_id);
CREATE INDEX idx_attendance_class_id ON attendance(class_id);
CREATE INDEX idx_attendance_date ON attendance(date);
CREATE INDEX idx_attendance_status ON attendance(status);
CREATE INDEX idx_attendance_recorded_by ON attendance(recorded_by);

-- ================================================
-- LIBRARY_RESOURCES TABLE
-- ================================================
CREATE TABLE library_resources (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title VARCHAR(255) NOT NULL,
    description TEXT,
    type resource_type NOT NULL,
    category VARCHAR(100), -- Mathematics, Science, English, etc.
    file_url TEXT,
    file_size INTEGER, -- in bytes
    thumbnail_url TEXT,
    uploaded_by UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    school_id UUID REFERENCES schools(id) ON DELETE CASCADE, -- NULL = available nationwide
    grade_levels TEXT[], -- Array of applicable grade levels
    download_count INTEGER DEFAULT 0,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

CREATE INDEX idx_library_resources_type ON library_resources(type);
CREATE INDEX idx_library_resources_category ON library_resources(category);
CREATE INDEX idx_library_resources_uploaded_by ON library_resources(uploaded_by);
CREATE INDEX idx_library_resources_school_id ON library_resources(school_id);
CREATE INDEX idx_library_resources_is_active ON library_resources(is_active);

-- ================================================
-- NOTIFICATIONS TABLE
-- ================================================
CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    type VARCHAR(50), -- attendance_alert, announcement, etc.
    is_read BOOLEAN DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_notifications_user_id ON notifications(user_id);
CREATE INDEX idx_notifications_is_read ON notifications(is_read);
CREATE INDEX idx_notifications_created_at ON notifications(created_at);

-- ================================================
-- FUNCTIONS
-- ================================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply update_updated_at trigger to all relevant tables
CREATE TRIGGER update_districts_updated_at BEFORE UPDATE ON districts
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_schools_updated_at BEFORE UPDATE ON schools
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_classes_updated_at BEFORE UPDATE ON classes
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_students_updated_at BEFORE UPDATE ON students
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_attendance_updated_at BEFORE UPDATE ON attendance
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_library_resources_updated_at BEFORE UPDATE ON library_resources
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ================================================
-- ROW LEVEL SECURITY (RLS)
-- ================================================

-- Enable RLS on all tables
ALTER TABLE districts ENABLE ROW LEVEL SECURITY;
ALTER TABLE schools ENABLE ROW LEVEL SECURITY;
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE classes ENABLE ROW LEVEL SECURITY;
ALTER TABLE students ENABLE ROW LEVEL SECURITY;
ALTER TABLE parent_student ENABLE ROW LEVEL SECURITY;
ALTER TABLE teacher_class ENABLE ROW LEVEL SECURITY;
ALTER TABLE attendance ENABLE ROW LEVEL SECURITY;
ALTER TABLE library_resources ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

-- ================================================
-- RLS POLICIES
-- ================================================

-- DISTRICTS: Super admins see all, district officers see their own
CREATE POLICY "Super admins can view all districts" ON districts
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM users 
            WHERE users.id = auth.uid() 
            AND users.role = 'super_admin'
        )
    );

CREATE POLICY "District officers can view their district" ON districts
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM users 
            WHERE users.id = auth.uid() 
            AND users.district_id = districts.id
        )
    );

-- SCHOOLS: Users can see schools in their district/school
CREATE POLICY "Users can view relevant schools" ON schools
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM users 
            WHERE users.id = auth.uid() 
            AND (
                users.role = 'super_admin' OR
                users.district_id = schools.district_id OR
                users.school_id = schools.id
            )
        )
    );

-- USERS: Users can view themselves and relevant users
CREATE POLICY "Users can view their own profile" ON users
    FOR SELECT USING (auth.uid() = id);

CREATE POLICY "School admins can view school users" ON users
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM users u 
            WHERE u.id = auth.uid() 
            AND u.role = 'school_admin'
            AND u.school_id = users.school_id
        )
    );

-- STUDENTS: Users can view students in their scope
CREATE POLICY "Teachers can view their students" ON students
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM users 
            JOIN teacher_class ON teacher_class.teacher_id = users.id
            WHERE users.id = auth.uid() 
            AND teacher_class.class_id = students.class_id
        )
    );

CREATE POLICY "Parents can view their children" ON students
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM parent_student 
            WHERE parent_student.parent_id = auth.uid() 
            AND parent_student.student_id = students.id
        )
    );

-- ATTENDANCE: Teachers can insert/update, all can view their scope
CREATE POLICY "Teachers can mark attendance" ON attendance
    FOR INSERT WITH CHECK (
        EXISTS (
            SELECT 1 FROM users 
            JOIN teacher_class ON teacher_class.teacher_id = users.id
            WHERE users.id = auth.uid() 
            AND teacher_class.class_id = attendance.class_id
        )
    );

CREATE POLICY "Teachers can update attendance" ON attendance
    FOR UPDATE USING (
        EXISTS (
            SELECT 1 FROM users 
            JOIN teacher_class ON teacher_class.teacher_id = users.id
            WHERE users.id = auth.uid() 
            AND teacher_class.class_id = attendance.class_id
        )
    );

CREATE POLICY "Users can view relevant attendance" ON attendance
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM users 
            LEFT JOIN teacher_class ON teacher_class.teacher_id = users.id
            LEFT JOIN parent_student ON parent_student.parent_id = users.id
            LEFT JOIN students ON students.id = attendance.student_id
            WHERE users.id = auth.uid() 
            AND (
                users.role IN ('super_admin', 'school_admin') OR
                teacher_class.class_id = attendance.class_id OR
                parent_student.student_id = attendance.student_id
            )
        )
    );

-- LIBRARY_RESOURCES: All authenticated users can view, admins/teachers can manage
CREATE POLICY "All users can view library resources" ON library_resources
    FOR SELECT USING (auth.uid() IS NOT NULL);

CREATE POLICY "Admins and teachers can upload resources" ON library_resources
    FOR INSERT WITH CHECK (
        EXISTS (
            SELECT 1 FROM users 
            WHERE users.id = auth.uid() 
            AND users.role IN ('super_admin', 'school_admin', 'teacher')
        )
    );

-- NOTIFICATIONS: Users can view their own notifications
CREATE POLICY "Users can view their notifications" ON notifications
    FOR SELECT USING (auth.uid() = user_id);

-- ================================================
-- SEED DATA (Optional - for testing)
-- ================================================

-- Insert a test district
INSERT INTO districts (name, code, region) VALUES
    ('Test District', 'TD001', 'Greater Accra');

-- Note: You'll need to manually create users through Supabase Auth
-- Then link them to the users table with appropriate roles

-- ================================================
-- VIEWS FOR REPORTING (Optional)
-- ================================================

-- Attendance summary by class
CREATE OR REPLACE VIEW attendance_summary_by_class AS
SELECT 
    c.id as class_id,
    c.name as class_name,
    c.school_id,
    a.date,
    COUNT(*) as total_students,
    COUNT(*) FILTER (WHERE a.status = 'present') as present_count,
    COUNT(*) FILTER (WHERE a.status = 'absent') as absent_count,
    COUNT(*) FILTER (WHERE a.status = 'late') as late_count,
    COUNT(*) FILTER (WHERE a.status = 'excused') as excused_count,
    ROUND(100.0 * COUNT(*) FILTER (WHERE a.status = 'present') / COUNT(*), 2) as attendance_percentage
FROM classes c
JOIN attendance a ON a.class_id = c.id
GROUP BY c.id, c.name, c.school_id, a.date;

-- ================================================
-- COMMENTS
-- ================================================

COMMENT ON TABLE districts IS 'Administrative districts managing multiple schools';
COMMENT ON TABLE schools IS 'Individual schools within districts';
COMMENT ON TABLE users IS 'All system users with role-based access';
COMMENT ON TABLE classes IS 'Classes within schools';
COMMENT ON TABLE students IS 'Student records';
COMMENT ON TABLE attendance IS 'Daily attendance records';
COMMENT ON TABLE library_resources IS 'Educational resources for offline access';
COMMENT ON TABLE notifications IS 'User notifications and alerts';

-- ================================================
-- END OF SCHEMA
-- ================================================
