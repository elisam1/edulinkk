-- ============================================
-- EduLink Database Seed Script
-- Matches 001_initial_schema.sql structure
-- ============================================

-- Enable UUID extension (if not already enabled)
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================
-- CLEAN SLATE: Truncate all tables
-- ============================================
TRUNCATE TABLE 
  attendance,
  book_downloads,
  messages,
  students,
  teachers,
  profiles,
  classes,
  library_books,
  schools
CASCADE;

-- ============================================
-- SCHOOLS DATA
-- ============================================
INSERT INTO schools (id, name, code, district, region, address, phone, email, principal_name, is_active, created_at, updated_at)
VALUES 
  ('11111111-1111-1111-1111-111111111111', 'Accra Academy', 'ACC001', 'Accra Metropolitan', 'Greater Accra', '123 Independence Ave, Accra', '+233302123456', 'info@accraacademy.edu.gh', 'Prof. Emmanuel Adjei', true, NOW(), NOW()),
  ('22222222-2222-2222-2222-222222222222', 'Wesley Girls High School', 'WES001', 'Cape Coast Metropolitan', 'Central Region', '45 Cape Coast Road, Cape Coast', '+233332123456', 'info@wesleygirlshs.edu.gh', 'Mrs. Grace Mensah', true, NOW(), NOW()),
  ('33333333-3333-3333-3333-333333333333', 'Achimota School', 'ACH001', 'Ga West Municipal', 'Greater Accra', 'Achimota, Accra', '+233302234567', 'info@achimota.edu.gh', 'Dr. Kwame Asante', true, NOW(), NOW());

-- ============================================
-- CLASSES DATA
-- ============================================
INSERT INTO classes (id, school_id, name, grade_level, section, academic_year, is_active, created_at, updated_at)
VALUES
  ('c1a00001-0001-0001-0001-000000000001', '11111111-1111-1111-1111-111111111111', 'Form 1A', 10, 'A', '2024-2025', true, NOW(), NOW()),
  ('c1a00001-0001-0001-0001-000000000002', '11111111-1111-1111-1111-111111111111', 'Form 1B', 10, 'B', '2024-2025', true, NOW(), NOW()),
  ('c1a00001-0001-0001-0001-000000000003', '11111111-1111-1111-1111-111111111111', 'Form 2A', 11, 'A', '2024-2025', true, NOW(), NOW()),
  ('c1a00001-0001-0001-0001-000000000004', '11111111-1111-1111-1111-111111111111', 'Form 2B', 11, 'B', '2024-2025', true, NOW(), NOW()),
  ('c1a00001-0001-0001-0001-000000000005', '11111111-1111-1111-1111-111111111111', 'Form 3A', 12, 'A', '2024-2025', true, NOW(), NOW());

-- ============================================
-- LIBRARY BOOKS DATA
-- ============================================
INSERT INTO library_books (id, school_id, title, author, isbn, category, description, cover_url, file_url, is_digital, is_available_offline, grade_levels, total_copies, available_copies, created_at, updated_at)
VALUES
  -- Mathematics Books
  ('b00c0001-0001-0001-0001-000000000001', NULL, 'Core Mathematics for SHS', 'Prof. S.K. Asiedu', '978-9988-1234-01', 'Mathematics', 'Comprehensive mathematics textbook covering algebra, geometry, calculus, and statistics.', 'https://images.unsplash.com/photo-1635070041078-e363dbe005cb?w=400', 'https://content.edulink.gh/books/math-shs.pdf', true, true, ARRAY[10, 11, 12], 50, 45, NOW(), NOW()),
  ('b00c0001-0001-0001-0001-000000000002', NULL, 'Further Mathematics', 'Prof. Kofi Adjei', '978-9988-1234-02', 'Mathematics', 'Advanced mathematics for students pursuing science and engineering pathways.', 'https://images.unsplash.com/photo-1509228468518-180dd4864904?w=400', 'https://content.edulink.gh/books/further-math.pdf', true, true, ARRAY[11, 12], 30, 28, NOW(), NOW()),
  
  -- Science Books
  ('b00c0001-0001-0001-0001-000000000003', NULL, 'Integrated Science for SHS', 'Dr. A. Owusu', '978-9988-1234-03', 'Science', 'Covers biology, chemistry, and physics fundamentals with practical experiments.', 'https://images.unsplash.com/photo-1532094349884-543bc11b234d?w=400', 'https://content.edulink.gh/books/sci-shs.pdf', true, true, ARRAY[10, 11], 60, 55, NOW(), NOW()),
  ('b00c0001-0001-0001-0001-000000000004', NULL, 'Biology for WASSCE', 'Prof. M. Asante', '978-9988-1234-04', 'Science', 'Complete biology preparation guide for WASSCE examinations.', 'https://images.unsplash.com/photo-1530026405186-ed1f139313f8?w=400', 'https://content.edulink.gh/books/bio-shs.pdf', true, true, ARRAY[11, 12], 40, 35, NOW(), NOW()),
  ('b00c0001-0001-0001-0001-000000000005', NULL, 'Chemistry Essentials', 'Dr. E. Boateng', '978-9988-1234-05', 'Science', 'Fundamental chemistry concepts from atomic structure to organic chemistry.', 'https://images.unsplash.com/photo-1603126857599-f6e157fa2fe6?w=400', 'https://content.edulink.gh/books/chem-shs.pdf', true, true, ARRAY[10, 11, 12], 45, 42, NOW(), NOW()),
  ('b00c0001-0001-0001-0001-000000000006', NULL, 'Physics Made Easy', 'Prof. J. Adu', '978-9988-1234-06', 'Science', 'Simplified physics textbook with illustrations and practice problems.', 'https://images.unsplash.com/photo-1636466497217-26a8cbeaf0aa?w=400', 'https://content.edulink.gh/books/phy-shs.pdf', true, true, ARRAY[10, 11, 12], 50, 48, NOW(), NOW()),
  
  -- English Books
  ('b00c0001-0001-0001-0001-000000000007', NULL, 'English Language Skills', 'P. Opoku', '978-9988-1234-07', 'English', 'Grammar, comprehension, and essay writing skills for SHS students.', 'https://images.unsplash.com/photo-1456513080510-7bf3a84b82f8?w=400', 'https://content.edulink.gh/books/eng-shs.pdf', true, true, ARRAY[10, 11, 12], 70, 65, NOW(), NOW()),
  ('b00c0001-0001-0001-0001-000000000008', NULL, 'Things Fall Apart', 'Chinua Achebe', '978-0385474542', 'Literature', 'Classic African literature - required reading for WASSCE.', 'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?w=400', 'https://content.edulink.gh/books/things-fall-apart.pdf', true, true, ARRAY[11, 12], 35, 30, NOW(), NOW()),
  
  -- Social Studies Books
  ('b00c0001-0001-0001-0001-000000000009', NULL, 'Social Studies for SHS', 'K. Dankwa', '978-9988-1234-09', 'Social Studies', 'Ghana history, governance, economics, and environmental studies.', 'https://images.unsplash.com/photo-1577896851231-70ef18881754?w=400', 'https://content.edulink.gh/books/soc-shs.pdf', true, true, ARRAY[10, 11, 12], 55, 50, NOW(), NOW()),
  ('b00c0001-0001-0001-0001-000000000010', NULL, 'Economics Made Simple', 'Prof. G. Aryeetey', '978-9988-1234-10', 'Economics', 'Micro and macroeconomics concepts with Ghana economic case studies.', 'https://images.unsplash.com/photo-1554224155-6726b3ff858f?w=400', 'https://content.edulink.gh/books/econ-shs.pdf', true, true, ARRAY[10, 11, 12], 40, 38, NOW(), NOW()),

  -- ICT Books  
  ('b00c0001-0001-0001-0001-000000000011', NULL, 'ICT for Senior High', 'Tech Education Ghana', '978-9988-1234-11', 'ICT', 'Computer fundamentals, MS Office, programming basics, and internet technologies.', 'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=400', 'https://content.edulink.gh/books/ict-shs.pdf', true, true, ARRAY[10, 11, 12], 45, 40, NOW(), NOW()),
  ('b00c0001-0001-0001-0001-000000000012', NULL, 'Introduction to Programming', 'Dr. F. Oduro', '978-9988-1234-12', 'ICT', 'Learn programming fundamentals using Python with practical projects.', 'https://images.unsplash.com/photo-1526379095098-d400fd0bf935?w=400', 'https://content.edulink.gh/books/prog-intro.pdf', true, true, ARRAY[11, 12], 25, 23, NOW(), NOW());

-- ============================================
-- NOTE: Profiles & Students require Supabase Auth users
-- ============================================
-- Users must be created through Supabase Auth first.
-- The profiles table references auth.users(id).
-- 
-- After creating auth users, run:
-- INSERT INTO profiles (id, email, full_name, role, phone, school_id, is_active)
-- VALUES ('<auth_user_id>', 'email@example.com', 'Full Name', 'teacher', '+233...', '11111111-1111-1111-1111-111111111111', true);
--
-- Then create students:
-- INSERT INTO students (id, user_id, school_id, student_id, class_name, grade_level, date_of_birth, gender, parent_id, is_active)
-- VALUES (uuid_generate_v4(), '<student_profile_id>', '11111111-1111-1111-1111-111111111111', 'STD001', 'Form 1A', 10, '2009-03-15', 'male', '<parent_profile_id>', true);

-- ============================================
-- HELPER FUNCTION: Generate sample attendance
-- Call after creating profiles: SELECT generate_sample_attendance('<teacher_profile_id>');
-- ============================================
CREATE OR REPLACE FUNCTION generate_sample_attendance(teacher_profile_id UUID)
RETURNS void AS $$
BEGIN
  INSERT INTO attendance (id, student_id, class_id, date, status, marked_by, notes, created_at, updated_at)
  SELECT 
    uuid_generate_v4(),
    s.id,
    c.id,
    d.attendance_date,
    CASE 
      WHEN random() < 0.85 THEN 'present'
      WHEN random() < 0.95 THEN 'late'
      ELSE 'absent'
    END,
    teacher_profile_id,
    NULL,
    NOW(),
    NOW()
  FROM students s
  JOIN classes c ON s.class_name = c.name AND s.school_id = c.school_id
  CROSS JOIN (
    SELECT generate_series(
      CURRENT_DATE - interval '14 days',
      CURRENT_DATE - interval '1 day',
      interval '1 day'
    )::date AS attendance_date
  ) d
  WHERE s.school_id = '11111111-1111-1111-1111-111111111111'
  AND EXTRACT(DOW FROM d.attendance_date) NOT IN (0, 6)
  ON CONFLICT (student_id, date) DO NOTHING;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- SUCCESS MESSAGE
-- ============================================
DO $$
BEGIN
  RAISE NOTICE 'EduLink database seeded successfully with:';
  RAISE NOTICE '- 3 Schools';
  RAISE NOTICE '- 5 Classes';
  RAISE NOTICE '- 12 Library Books (digital, available offline)';
  RAISE NOTICE '';
  RAISE NOTICE 'NEXT STEPS:';
  RAISE NOTICE '1. Create users through Supabase Auth Dashboard';
  RAISE NOTICE '2. Insert profile records with their auth IDs';
  RAISE NOTICE '3. Create student records linked to profiles';
  RAISE NOTICE '4. Call generate_sample_attendance(teacher_profile_id) for attendance data';
END $$;
