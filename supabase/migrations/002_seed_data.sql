-- Seed data for EduLink Public Schools
-- Run this after 001_initial_schema.sql

-- ==================== SCHOOLS ====================
INSERT INTO schools (id, name, code, address, district, region, phone, email, type, status) VALUES
  ('sch_001', 'Accra Academy', 'ACC001', '123 Independence Ave, Accra', 'Accra Metropolitan', 'Greater Accra', '+233302123456', 'info@accraacademy.edu.gh', 'senior_high', 'active'),
  ('sch_002', 'Wesley Girls High School', 'WGH001', '45 Cape Coast Road, Cape Coast', 'Cape Coast Metropolitan', 'Central Region', '+233332145678', 'admin@wesleygirls.edu.gh', 'senior_high', 'active'),
  ('sch_003', 'Achimota School', 'ACH001', 'Achimota, Accra', 'Ga West Municipal', 'Greater Accra', '+233302567890', 'info@achimota.edu.gh', 'senior_high', 'active'),
  ('sch_004', 'Mfantsipim School', 'MFA001', 'Cape Coast', 'Cape Coast Metropolitan', 'Central Region', '+233332234567', 'admin@mfantsipim.edu.gh', 'senior_high', 'active'),
  ('sch_005', 'Aburi Girls Secondary School', 'ABG001', 'Aburi, Eastern Region', 'Akuapem South', 'Eastern Region', '+233342123456', 'info@aburigirls.edu.gh', 'senior_high', 'active'),
  ('sch_006', 'Ridge Primary School', 'RPS001', 'Ridge, Accra', 'Accra Metropolitan', 'Greater Accra', '+233302789012', 'admin@ridgeprimary.edu.gh', 'primary', 'active'),
  ('sch_007', 'Independence Avenue JHS', 'IAJ001', 'Independence Ave, Accra', 'Accra Metropolitan', 'Greater Accra', '+233302890123', 'info@iajhs.edu.gh', 'junior_high', 'active'),
  ('sch_008', 'Kumasi High School', 'KHS001', 'Amakom, Kumasi', 'Kumasi Metropolitan', 'Ashanti Region', '+233322456789', 'admin@kumasihigh.edu.gh', 'senior_high', 'active'),
  ('sch_009', 'Tamale Senior High School', 'TAM001', 'Tamale', 'Tamale Metropolitan', 'Northern Region', '+233372123456', 'info@tamaleshigh.edu.gh', 'senior_high', 'active'),
  ('sch_010', 'Takoradi Secondary School', 'TAK001', 'Takoradi', 'Sekondi-Takoradi', 'Western Region', '+233312345678', 'admin@takoradisec.edu.gh', 'senior_high', 'active');

-- ==================== CLASSES ====================
INSERT INTO classes (id, school_id, name, grade_level, section, academic_year, max_students, current_students, room_number) VALUES
  -- Accra Academy classes
  ('cls_001', 'sch_001', 'Form 1A', 10, 'A', '2024/2025', 40, 38, 'Block A - Room 101'),
  ('cls_002', 'sch_001', 'Form 1B', 10, 'B', '2024/2025', 40, 35, 'Block A - Room 102'),
  ('cls_003', 'sch_001', 'Form 2A', 11, 'A', '2024/2025', 40, 40, 'Block B - Room 201'),
  ('cls_004', 'sch_001', 'Form 3A', 12, 'A', '2024/2025', 40, 37, 'Block C - Room 301'),
  -- Wesley Girls classes
  ('cls_005', 'sch_002', 'Form 1 Green', 10, 'Green', '2024/2025', 45, 42, 'Green House'),
  ('cls_006', 'sch_002', 'Form 2 Blue', 11, 'Blue', '2024/2025', 45, 44, 'Blue House'),
  -- Achimota classes
  ('cls_007', 'sch_003', 'Year 1 Science', 10, 'Science', '2024/2025', 40, 39, 'Science Block 1'),
  ('cls_008', 'sch_003', 'Year 2 Arts', 11, 'Arts', '2024/2025', 40, 38, 'Arts Block 2'),
  -- Ridge Primary classes
  ('cls_009', 'sch_006', 'Class 4A', 4, 'A', '2024/2025', 30, 28, 'Primary Block - Room 4'),
  ('cls_010', 'sch_006', 'Class 5B', 5, 'B', '2024/2025', 30, 30, 'Primary Block - Room 5'),
  ('cls_011', 'sch_006', 'Class 6A', 6, 'A', '2024/2025', 30, 29, 'Primary Block - Room 6');

-- ==================== SUBJECTS ====================
INSERT INTO subjects (id, name, code, description, category) VALUES
  ('sub_001', 'Mathematics', 'MATH', 'Core Mathematics for all levels', 'core'),
  ('sub_002', 'English Language', 'ENG', 'English Language and Literature', 'core'),
  ('sub_003', 'Integrated Science', 'SCI', 'General Science concepts', 'core'),
  ('sub_004', 'Social Studies', 'SOC', 'Social Studies and Citizenship', 'core'),
  ('sub_005', 'Information Technology', 'ICT', 'Computer Science and IT', 'elective'),
  ('sub_006', 'Physics', 'PHY', 'Advanced Physics', 'elective'),
  ('sub_007', 'Chemistry', 'CHE', 'Organic and Inorganic Chemistry', 'elective'),
  ('sub_008', 'Biology', 'BIO', 'Life Sciences', 'elective'),
  ('sub_009', 'Economics', 'ECO', 'Principles of Economics', 'elective'),
  ('sub_010', 'Geography', 'GEO', 'Physical and Human Geography', 'elective'),
  ('sub_011', 'History', 'HIS', 'Ghana and World History', 'elective'),
  ('sub_012', 'French', 'FRE', 'French Language', 'elective'),
  ('sub_013', 'Ghanaian Language', 'GHL', 'Akan, Ewe, Ga, etc.', 'elective'),
  ('sub_014', 'Music', 'MUS', 'Music Theory and Practice', 'elective'),
  ('sub_015', 'Art', 'ART', 'Visual Arts and Design', 'elective');

-- ==================== LIBRARY BOOKS ====================
INSERT INTO library_books (id, school_id, title, author, isbn, category, description, cover_url, file_url, is_digital, is_available_offline, grade_levels, total_copies, available_copies, language) VALUES
  -- Mathematics books
  ('book_001', NULL, 'Core Mathematics for SHS', 'Prof. S.K. Asiedu', '978-9988-1234-01', 'Mathematics', 'Comprehensive mathematics textbook covering algebra, geometry, and calculus for senior high school students.', 'https://covers.edulink.gh/math-shs.jpg', 'https://content.edulink.gh/books/math-shs.pdf', true, true, ARRAY[10, 11, 12], 100, 85, 'English'),
  ('book_002', NULL, 'Primary Mathematics 4', 'Ministry of Education', '978-9988-1234-02', 'Mathematics', 'Primary school mathematics for class 4 students.', 'https://covers.edulink.gh/math-p4.jpg', 'https://content.edulink.gh/books/math-p4.pdf', true, true, ARRAY[4], 150, 120, 'English'),
  ('book_003', NULL, 'JHS Mathematics Workbook', 'Dr. K. Mensah', '978-9988-1234-03', 'Mathematics', 'Practice workbook for JHS mathematics.', 'https://covers.edulink.gh/math-jhs-wb.jpg', 'https://content.edulink.gh/books/math-jhs-wb.pdf', true, true, ARRAY[7, 8, 9], 200, 180, 'English'),
  
  -- Science books
  ('book_004', NULL, 'Integrated Science for SHS', 'Dr. A. Owusu', '978-9988-1234-04', 'Science', 'Complete integrated science textbook for senior high schools.', 'https://covers.edulink.gh/sci-shs.jpg', 'https://content.edulink.gh/books/sci-shs.pdf', true, true, ARRAY[10, 11, 12], 100, 75, 'English'),
  ('book_005', NULL, 'Physics for Senior High', 'Prof. J. Adu', '978-9988-1234-05', 'Science', 'Advanced physics covering mechanics, electricity, and modern physics.', 'https://covers.edulink.gh/phy-shs.jpg', 'https://content.edulink.gh/books/phy-shs.pdf', true, true, ARRAY[10, 11, 12], 80, 65, 'English'),
  ('book_006', NULL, 'Chemistry Practical Guide', 'Dr. E. Boateng', '978-9988-1234-06', 'Science', 'Laboratory manual for chemistry practicals.', 'https://covers.edulink.gh/chem-lab.jpg', 'https://content.edulink.gh/books/chem-lab.pdf', true, true, ARRAY[10, 11, 12], 60, 50, 'English'),
  ('book_007', NULL, 'Biology Today', 'Prof. M. Asante', '978-9988-1234-07', 'Science', 'Modern biology covering cell biology, genetics, and ecology.', 'https://covers.edulink.gh/bio-shs.jpg', 'https://content.edulink.gh/books/bio-shs.pdf', true, true, ARRAY[10, 11, 12], 90, 70, 'English'),
  
  -- English books
  ('book_008', NULL, 'English Language for SHS', 'P. Opoku', '978-9988-1234-08', 'English', 'Comprehensive English language textbook.', 'https://covers.edulink.gh/eng-shs.jpg', 'https://content.edulink.gh/books/eng-shs.pdf', true, true, ARRAY[10, 11, 12], 120, 95, 'English'),
  ('book_009', NULL, 'Things Fall Apart', 'Chinua Achebe', '978-0385474542', 'Literature', 'Classic African literature - required reading for WASSCE.', 'https://covers.edulink.gh/things-fall-apart.jpg', 'https://content.edulink.gh/books/things-fall-apart.pdf', true, true, ARRAY[11, 12], 150, 100, 'English'),
  ('book_010', NULL, 'The Concubine', 'Elechi Amadi', '978-0435906092', 'Literature', 'Nigerian novel for literature studies.', 'https://covers.edulink.gh/concubine.jpg', 'https://content.edulink.gh/books/concubine.pdf', true, true, ARRAY[11, 12], 100, 80, 'English'),
  
  -- Social Studies
  ('book_011', NULL, 'Social Studies for SHS', 'K. Dankwa', '978-9988-1234-11', 'Social Studies', 'Social studies covering governance, culture, and economics.', 'https://covers.edulink.gh/soc-shs.jpg', 'https://content.edulink.gh/books/soc-shs.pdf', true, true, ARRAY[10, 11, 12], 100, 85, 'English'),
  ('book_012', NULL, 'Ghana History', 'Prof. A. Akyeampong', '978-9988-1234-12', 'History', 'History of Ghana from pre-colonial times to independence.', 'https://covers.edulink.gh/ghana-hist.jpg', 'https://content.edulink.gh/books/ghana-hist.pdf', true, true, ARRAY[10, 11, 12], 80, 70, 'English'),
  
  -- ICT
  ('book_013', NULL, 'ICT for Senior High', 'Tech Education Ghana', '978-9988-1234-13', 'ICT', 'Information and Communication Technology textbook.', 'https://covers.edulink.gh/ict-shs.jpg', 'https://content.edulink.gh/books/ict-shs.pdf', true, true, ARRAY[10, 11, 12], 100, 90, 'English'),
  ('book_014', NULL, 'Introduction to Programming', 'Dr. F. Oduro', '978-9988-1234-14', 'ICT', 'Learn programming with Python and JavaScript.', 'https://covers.edulink.gh/prog-intro.jpg', 'https://content.edulink.gh/books/prog-intro.pdf', true, true, ARRAY[10, 11, 12], 50, 45, 'English'),
  
  -- Economics
  ('book_015', NULL, 'Economics Made Simple', 'Prof. G. Aryeetey', '978-9988-1234-15', 'Economics', 'Introduction to micro and macroeconomics.', 'https://covers.edulink.gh/econ-shs.jpg', 'https://content.edulink.gh/books/econ-shs.pdf', true, true, ARRAY[10, 11, 12], 70, 55, 'English'),
  
  -- Primary School books
  ('book_016', NULL, 'English for Primary 4', 'MOE Ghana', '978-9988-1234-16', 'English', 'English language textbook for class 4.', 'https://covers.edulink.gh/eng-p4.jpg', 'https://content.edulink.gh/books/eng-p4.pdf', true, true, ARRAY[4], 200, 180, 'English'),
  ('book_017', NULL, 'Science for Primary Schools', 'Ghana Education Service', '978-9988-1234-17', 'Science', 'Basic science concepts for primary school.', 'https://covers.edulink.gh/sci-primary.jpg', 'https://content.edulink.gh/books/sci-primary.pdf', true, true, ARRAY[4, 5, 6], 180, 150, 'English'),
  ('book_018', NULL, 'Our Environment', 'Environmental Education GH', '978-9988-1234-18', 'Science', 'Environmental science and conservation.', 'https://covers.edulink.gh/environ.jpg', 'https://content.edulink.gh/books/environ.pdf', true, true, ARRAY[4, 5, 6, 7, 8, 9], 100, 90, 'English'),
  
  -- French
  ('book_019', NULL, 'Parlons Français', 'Alliance Française', '978-9988-1234-19', 'French', 'French language for Ghanaian schools.', 'https://covers.edulink.gh/french.jpg', 'https://content.edulink.gh/books/french.pdf', true, true, ARRAY[7, 8, 9, 10, 11, 12], 60, 50, 'French'),
  
  -- Physical books (not digital)
  ('book_020', 'sch_001', 'Advanced Mathematics', 'Cambridge Press', '978-0521123456', 'Mathematics', 'Cambridge A-Level Mathematics textbook.', 'https://covers.edulink.gh/adv-math.jpg', NULL, false, false, ARRAY[11, 12], 30, 25, 'English');

-- ==================== QUIZZES ====================
INSERT INTO quizzes (id, school_id, title, description, subject, grade_level, created_by, duration_minutes, total_questions, total_points, is_published, is_competition, start_time, end_time) VALUES
  -- Mathematics Quizzes
  ('quiz_001', NULL, 'Algebra Basics', 'Test your knowledge of basic algebraic expressions and equations.', 'Mathematics', 10, NULL, 30, 20, 100, true, false, NULL, NULL),
  ('quiz_002', NULL, 'Geometry Challenge', 'Practice problems on triangles, circles, and coordinate geometry.', 'Mathematics', 11, NULL, 45, 25, 125, true, false, NULL, NULL),
  ('quiz_003', NULL, 'National Math Olympiad 2024', 'Annual mathematics competition for SHS students across Ghana.', 'Mathematics', NULL, NULL, 120, 50, 500, true, true, '2024-03-01 09:00:00', '2024-03-15 17:00:00'),
  
  -- Science Quizzes
  ('quiz_004', NULL, 'Physics: Motion and Forces', 'Test on Newton''s laws, kinematics, and dynamics.', 'Physics', 11, NULL, 40, 25, 100, true, false, NULL, NULL),
  ('quiz_005', NULL, 'Chemistry: Periodic Table', 'Quiz on elements, periodic trends, and chemical properties.', 'Chemistry', 10, NULL, 30, 20, 80, true, false, NULL, NULL),
  ('quiz_006', NULL, 'Biology: Cell Structure', 'Test your knowledge of cell biology and organelles.', 'Biology', 10, NULL, 25, 20, 80, true, false, NULL, NULL),
  ('quiz_007', NULL, 'National Science Quiz', 'Inter-school science competition.', 'Science', NULL, NULL, 90, 40, 400, true, true, '2024-04-01 10:00:00', '2024-04-30 16:00:00'),
  
  -- English Quizzes
  ('quiz_008', NULL, 'Grammar Fundamentals', 'Test on parts of speech, tenses, and sentence structure.', 'English', 10, NULL, 30, 25, 100, true, false, NULL, NULL),
  ('quiz_009', NULL, 'Comprehension Skills', 'Reading comprehension and vocabulary test.', 'English', 11, NULL, 45, 20, 100, true, false, NULL, NULL),
  ('quiz_010', NULL, 'WASSCE English Prep', 'Practice test for WASSCE English Language.', 'English', 12, NULL, 60, 50, 200, true, false, NULL, NULL),
  
  -- Social Studies
  ('quiz_011', NULL, 'Ghana Government & Politics', 'Quiz on Ghana''s political system and constitution.', 'Social Studies', 11, NULL, 35, 25, 100, true, false, NULL, NULL),
  
  -- ICT
  ('quiz_012', NULL, 'Computer Basics', 'Test on hardware, software, and basic computer operations.', 'ICT', 10, NULL, 25, 20, 80, true, false, NULL, NULL),
  ('quiz_013', NULL, 'Coding Challenge 2024', 'Annual programming competition.', 'ICT', NULL, NULL, 120, 30, 300, true, true, '2024-05-01 09:00:00', '2024-05-31 17:00:00');

-- ==================== QUIZ QUESTIONS ====================
-- Algebra Basics (quiz_001)
INSERT INTO quiz_questions (id, quiz_id, question_text, question_type, options, correct_answer, points, order_index, explanation) VALUES
  ('q001_01', 'quiz_001', 'Simplify: 3x + 5x', 'multiple_choice', '["6x", "8x", "15x", "8x²"]', '8x', 5, 1, 'When adding like terms, add the coefficients: 3 + 5 = 8'),
  ('q001_02', 'quiz_001', 'Solve for x: 2x + 7 = 15', 'multiple_choice', '["x = 3", "x = 4", "x = 8", "x = 11"]', 'x = 4', 5, 2, '2x + 7 = 15 → 2x = 8 → x = 4'),
  ('q001_03', 'quiz_001', 'What is the value of 5² - 3²?', 'multiple_choice', '["8", "16", "4", "2"]', '16', 5, 3, '5² - 3² = 25 - 9 = 16'),
  ('q001_04', 'quiz_001', 'Factor: x² - 9', 'multiple_choice', '["(x-3)(x+3)", "(x-9)(x+1)", "(x-3)²", "x(x-9)"]', '(x-3)(x+3)', 5, 4, 'This is a difference of squares: a² - b² = (a-b)(a+b)'),
  ('q001_05', 'quiz_001', 'Expand: (x + 3)(x + 2)', 'multiple_choice', '["x² + 5x + 6", "x² + 5x + 5", "x² + 6x + 6", "2x + 5"]', 'x² + 5x + 6', 5, 5, 'Use FOIL: x² + 2x + 3x + 6 = x² + 5x + 6');

-- Geometry Challenge (quiz_002)
INSERT INTO quiz_questions (id, quiz_id, question_text, question_type, options, correct_answer, points, order_index, explanation) VALUES
  ('q002_01', 'quiz_002', 'What is the sum of angles in a triangle?', 'multiple_choice', '["90°", "180°", "270°", "360°"]', '180°', 5, 1, 'The sum of interior angles in any triangle is always 180 degrees.'),
  ('q002_02', 'quiz_002', 'Calculate the area of a circle with radius 7 cm (use π = 22/7)', 'multiple_choice', '["44 cm²", "154 cm²", "88 cm²", "308 cm²"]', '154 cm²', 5, 2, 'Area = πr² = (22/7) × 7² = 154 cm²'),
  ('q002_03', 'quiz_002', 'In a right triangle, if one angle is 90° and another is 35°, what is the third angle?', 'multiple_choice', '["55°", "45°", "65°", "35°"]', '55°', 5, 3, '180° - 90° - 35° = 55°'),
  ('q002_04', 'quiz_002', 'What is the Pythagorean theorem?', 'multiple_choice', '["a² + b² = c²", "a + b = c", "a² - b² = c²", "2a + 2b = c"]', 'a² + b² = c²', 5, 4, 'In a right triangle, the square of the hypotenuse equals the sum of squares of the other two sides.');

-- Physics: Motion and Forces (quiz_004)
INSERT INTO quiz_questions (id, quiz_id, question_text, question_type, options, correct_answer, points, order_index, explanation) VALUES
  ('q004_01', 'quiz_004', 'What is Newton''s First Law of Motion?', 'multiple_choice', '["F = ma", "Objects at rest stay at rest unless acted upon", "Every action has an equal reaction", "Energy is conserved"]', 'Objects at rest stay at rest unless acted upon', 4, 1, 'Newton''s First Law is the Law of Inertia.'),
  ('q004_02', 'quiz_004', 'Calculate the force needed to accelerate a 10 kg object at 5 m/s²', 'multiple_choice', '["2 N", "15 N", "50 N", "0.5 N"]', '50 N', 4, 2, 'F = ma = 10 kg × 5 m/s² = 50 N'),
  ('q004_03', 'quiz_004', 'What is the SI unit of force?', 'multiple_choice', '["Joule", "Watt", "Newton", "Pascal"]', 'Newton', 4, 3, 'The Newton (N) is the SI unit of force.'),
  ('q004_04', 'quiz_004', 'A car travels 100 km in 2 hours. What is its average speed?', 'multiple_choice', '["200 km/h", "50 km/h", "25 km/h", "100 km/h"]', '50 km/h', 4, 4, 'Speed = Distance / Time = 100 km / 2 h = 50 km/h');

-- Grammar Fundamentals (quiz_008)
INSERT INTO quiz_questions (id, quiz_id, question_text, question_type, options, correct_answer, points, order_index, explanation) VALUES
  ('q008_01', 'quiz_008', 'Which word is a noun in this sentence: "The quick brown fox jumps."', 'multiple_choice', '["quick", "brown", "fox", "jumps"]', 'fox', 4, 1, 'A noun is a person, place, thing, or animal. "Fox" is the noun.'),
  ('q008_02', 'quiz_008', 'Choose the correct past tense: She ___ to school yesterday.', 'multiple_choice', '["go", "goes", "went", "going"]', 'went', 4, 2, 'The past tense of "go" is "went".'),
  ('q008_03', 'quiz_008', 'Identify the verb in: "The children are playing in the park."', 'multiple_choice', '["children", "playing", "park", "in"]', 'playing', 4, 3, 'A verb shows action. "Playing" is the main verb.'),
  ('q008_04', 'quiz_008', 'Which sentence is grammatically correct?', 'multiple_choice', '["He don''t like rice.", "He doesn''t likes rice.", "He doesn''t like rice.", "He not like rice."]', 'He doesn''t like rice.', 4, 4, 'With third person singular, use "doesn''t" + base verb.');

-- Computer Basics (quiz_012)
INSERT INTO quiz_questions (id, quiz_id, question_text, question_type, options, correct_answer, points, order_index, explanation) VALUES
  ('q012_01', 'quiz_012', 'Which of these is an input device?', 'multiple_choice', '["Monitor", "Printer", "Keyboard", "Speaker"]', 'Keyboard', 4, 1, 'Input devices send data to the computer. Keyboard is an input device.'),
  ('q012_02', 'quiz_012', 'What does CPU stand for?', 'multiple_choice', '["Central Processing Unit", "Computer Personal Unit", "Central Program Utility", "Core Processing Unit"]', 'Central Processing Unit', 4, 2, 'CPU is the Central Processing Unit - the brain of the computer.'),
  ('q012_03', 'quiz_012', 'Which storage device can store the most data?', 'multiple_choice', '["Floppy Disk", "CD-ROM", "Hard Drive", "USB Flash Drive"]', 'Hard Drive', 4, 3, 'Hard drives typically have the largest storage capacity.'),
  ('q012_04', 'quiz_012', 'What is the function of RAM?', 'multiple_choice', '["Permanent storage", "Temporary storage", "Display output", "Process calculations"]', 'Temporary storage', 4, 4, 'RAM provides temporary storage for data currently in use.');

-- ==================== NOTIFICATIONS ====================
INSERT INTO notifications (id, user_id, type, title, message, data, is_read) VALUES
  ('notif_001', NULL, 'announcement', 'Welcome to EduLink', 'Welcome to EduLink Public Schools! Your one-stop platform for education management.', '{"priority": "high"}', false),
  ('notif_002', NULL, 'announcement', 'National Math Olympiad 2024', 'Registration is now open for the National Math Olympiad. Compete with students across Ghana!', '{"quiz_id": "quiz_003", "deadline": "2024-02-28"}', false),
  ('notif_003', NULL, 'announcement', 'New Books Added', '20 new digital books have been added to the library. Check them out!', '{"category": "library"}', false),
  ('notif_004', NULL, 'system', 'System Maintenance', 'EduLink will undergo maintenance on Sunday from 2 AM to 4 AM GMT.', '{"date": "2024-02-25"}', false);

-- ==================== ACADEMIC CALENDAR ====================
INSERT INTO academic_calendar (id, school_id, title, description, start_date, end_date, event_type, is_holiday) VALUES
  -- National holidays
  ('cal_001', NULL, 'Independence Day', 'Ghana Independence Day - National Holiday', '2024-03-06', '2024-03-06', 'holiday', true),
  ('cal_002', NULL, 'Easter Break', 'Easter Holiday', '2024-03-29', '2024-04-01', 'holiday', true),
  ('cal_003', NULL, 'May Day', 'Workers Day - National Holiday', '2024-05-01', '2024-05-01', 'holiday', true),
  ('cal_004', NULL, 'Republic Day', 'Ghana Republic Day', '2024-07-01', '2024-07-01', 'holiday', true),
  ('cal_005', NULL, 'Founders Day', 'Founders Day Holiday', '2024-08-04', '2024-08-04', 'holiday', true),
  ('cal_006', NULL, 'Kwame Nkrumah Memorial Day', 'Memorial Day', '2024-09-21', '2024-09-21', 'holiday', true),
  ('cal_007', NULL, 'Christmas Break', 'Christmas Holiday', '2024-12-23', '2025-01-06', 'holiday', true),
  
  -- Academic events
  ('cal_008', NULL, 'First Term Begins', 'Start of 2024/2025 Academic Year', '2024-09-09', '2024-09-09', 'academic', false),
  ('cal_009', NULL, 'Mid-Term Break', 'First Term Mid-Term Break', '2024-10-28', '2024-11-01', 'break', true),
  ('cal_010', NULL, 'First Term Exams', 'End of First Term Examinations', '2024-12-09', '2024-12-20', 'exam', false),
  ('cal_011', NULL, 'First Term Ends', 'End of First Term', '2024-12-20', '2024-12-20', 'academic', false),
  ('cal_012', NULL, 'Second Term Begins', 'Start of Second Term', '2025-01-07', '2025-01-07', 'academic', false),
  ('cal_013', NULL, 'WASSCE Begins', 'West African Senior School Certificate Examination', '2025-04-07', '2025-06-13', 'exam', false),
  ('cal_014', NULL, 'BECE Begins', 'Basic Education Certificate Examination', '2025-06-16', '2025-06-27', 'exam', false),
  
  -- School-specific events
  ('cal_015', 'sch_001', 'Accra Academy Founders Day', 'Annual Founders Day Celebration', '2024-10-15', '2024-10-15', 'event', false),
  ('cal_016', 'sch_002', 'Wesley Girls Speech Day', 'Annual Speech and Prize Giving Day', '2024-11-20', '2024-11-20', 'event', false),
  ('cal_017', 'sch_003', 'Achimota School Fair', 'Annual School Fair', '2024-11-08', '2024-11-09', 'event', false);

-- ==================== TIMETABLE PERIODS ====================
INSERT INTO timetable_periods (id, school_id, name, start_time, end_time, day_of_week, period_type) VALUES
  -- Accra Academy timetable
  ('per_001', 'sch_001', 'Period 1', '07:30', '08:30', 1, 'class'),
  ('per_002', 'sch_001', 'Period 2', '08:30', '09:30', 1, 'class'),
  ('per_003', 'sch_001', 'Break', '09:30', '10:00', 1, 'break'),
  ('per_004', 'sch_001', 'Period 3', '10:00', '11:00', 1, 'class'),
  ('per_005', 'sch_001', 'Period 4', '11:00', '12:00', 1, 'class'),
  ('per_006', 'sch_001', 'Lunch', '12:00', '13:00', 1, 'break'),
  ('per_007', 'sch_001', 'Period 5', '13:00', '14:00', 1, 'class'),
  ('per_008', 'sch_001', 'Period 6', '14:00', '15:00', 1, 'class');
