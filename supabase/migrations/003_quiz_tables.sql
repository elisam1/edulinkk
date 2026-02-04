-- Migration: Add Quiz Tables
-- Description: Creates quiz-related tables for the quiz feature
-- Date: 2026-02-04

-- ==================== HELPER FUNCTIONS ====================
-- Function to automatically update the updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ==================== QUIZZES TABLE ====================
-- Note: Using TEXT for id/school_id to support human-readable seed data IDs
CREATE TABLE IF NOT EXISTS quizzes (
    id TEXT PRIMARY KEY,
    school_id TEXT, -- References schools(id) but not enforced due to seed data format
    title TEXT NOT NULL,
    description TEXT,
    subject TEXT NOT NULL,
    grade_level INTEGER, -- Changed to INTEGER to match seed data
    created_by TEXT, -- References profiles(id) but not enforced due to seed data format
    duration_minutes INTEGER DEFAULT 30,
    total_questions INTEGER DEFAULT 0,
    total_points INTEGER DEFAULT 0,
    is_published BOOLEAN DEFAULT FALSE,
    is_competition BOOLEAN DEFAULT FALSE,
    start_time TIMESTAMPTZ,
    end_time TIMESTAMPTZ,
    passing_score INTEGER DEFAULT 60,
    allow_review BOOLEAN DEFAULT TRUE,
    shuffle_questions BOOLEAN DEFAULT FALSE,
    shuffle_options BOOLEAN DEFAULT FALSE,
    max_attempts INTEGER DEFAULT 1,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create index for faster lookups
CREATE INDEX IF NOT EXISTS idx_quizzes_school_id ON quizzes(school_id);
CREATE INDEX IF NOT EXISTS idx_quizzes_created_by ON quizzes(created_by);
CREATE INDEX IF NOT EXISTS idx_quizzes_subject ON quizzes(subject);
CREATE INDEX IF NOT EXISTS idx_quizzes_is_published ON quizzes(is_published);

-- ==================== QUIZ QUESTIONS TABLE ====================
CREATE TABLE IF NOT EXISTS quiz_questions (
    id TEXT PRIMARY KEY,
    quiz_id TEXT REFERENCES quizzes(id) ON DELETE CASCADE NOT NULL,
    question_text TEXT NOT NULL,
    question_type TEXT DEFAULT 'multiple_choice', -- multiple_choice, true_false, short_answer, fill_blank
    options JSONB, -- Array of options for multiple choice
    correct_answer TEXT NOT NULL,
    points INTEGER DEFAULT 1,
    order_index INTEGER DEFAULT 0,
    explanation TEXT, -- Explanation shown after answering
    image_url TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create index for faster lookups
CREATE INDEX IF NOT EXISTS idx_quiz_questions_quiz_id ON quiz_questions(quiz_id);

-- ==================== QUIZ ATTEMPTS TABLE ====================
CREATE TABLE IF NOT EXISTS quiz_attempts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    quiz_id TEXT REFERENCES quizzes(id) ON DELETE CASCADE NOT NULL,
    user_id UUID NOT NULL, -- References profiles(id) but linked at app level
    started_at TIMESTAMPTZ DEFAULT NOW(),
    completed_at TIMESTAMPTZ,
    score INTEGER DEFAULT 0,
    total_points INTEGER DEFAULT 0,
    percentage DECIMAL(5, 2),
    passed BOOLEAN DEFAULT FALSE,
    time_taken INTEGER, -- in seconds
    answers JSONB, -- Store all answers: [{question_id, answer, is_correct, points_earned}]
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create indexes for faster lookups
CREATE INDEX IF NOT EXISTS idx_quiz_attempts_quiz_id ON quiz_attempts(quiz_id);
CREATE INDEX IF NOT EXISTS idx_quiz_attempts_user_id ON quiz_attempts(user_id);
CREATE UNIQUE INDEX IF NOT EXISTS idx_quiz_attempts_unique ON quiz_attempts(quiz_id, user_id) WHERE completed_at IS NOT NULL;

-- ==================== QUESTION BANK TABLE ====================
-- Reusable questions that can be added to multiple quizzes
CREATE TABLE IF NOT EXISTS question_bank (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id TEXT, -- References schools(id) but not enforced due to seed data format
    created_by TEXT, -- References profiles(id) but not enforced due to seed data format
    subject TEXT NOT NULL,
    grade_level INTEGER,
    topic TEXT,
    question_text TEXT NOT NULL,
    question_type TEXT DEFAULT 'multiple_choice',
    options JSONB,
    correct_answer TEXT NOT NULL,
    difficulty TEXT DEFAULT 'medium', -- easy, medium, hard
    explanation TEXT,
    image_url TEXT,
    tags TEXT[],
    times_used INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_question_bank_school_id ON question_bank(school_id);
CREATE INDEX IF NOT EXISTS idx_question_bank_subject ON question_bank(subject);
CREATE INDEX IF NOT EXISTS idx_question_bank_topic ON question_bank(topic);

-- ==================== LEADERBOARD TABLE ====================
CREATE TABLE IF NOT EXISTS quiz_leaderboard (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL, -- References profiles(id) but linked at app level
    school_id TEXT, -- References schools(id) but not enforced due to seed data format
    total_quizzes_taken INTEGER DEFAULT 0,
    total_score INTEGER DEFAULT 0,
    total_points_possible INTEGER DEFAULT 0,
    average_score DECIMAL(5, 2) DEFAULT 0,
    quizzes_passed INTEGER DEFAULT 0,
    competitions_won INTEGER DEFAULT 0,
    current_streak INTEGER DEFAULT 0,
    longest_streak INTEGER DEFAULT 0,
    rank INTEGER,
    last_quiz_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(user_id, school_id)
);

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_quiz_leaderboard_school_id ON quiz_leaderboard(school_id);
CREATE INDEX IF NOT EXISTS idx_quiz_leaderboard_rank ON quiz_leaderboard(rank);

-- ==================== RLS POLICIES ====================

-- Enable RLS
ALTER TABLE quizzes ENABLE ROW LEVEL SECURITY;
ALTER TABLE quiz_questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE quiz_attempts ENABLE ROW LEVEL SECURITY;
ALTER TABLE question_bank ENABLE ROW LEVEL SECURITY;
ALTER TABLE quiz_leaderboard ENABLE ROW LEVEL SECURITY;

-- Quizzes policies
CREATE POLICY "Anyone can view published quizzes" ON quizzes
    FOR SELECT USING (is_published = TRUE);

CREATE POLICY "Teachers can manage their quizzes" ON quizzes
    FOR ALL USING (created_by = auth.uid()::TEXT);

CREATE POLICY "Students can view quizzes from their school" ON quizzes
    FOR SELECT USING (
        school_id IN (
            SELECT school_id::TEXT FROM students WHERE user_id = auth.uid()
        )
    );

-- Quiz questions policies
CREATE POLICY "Anyone can view questions of published quizzes" ON quiz_questions
    FOR SELECT USING (
        quiz_id IN (SELECT id FROM quizzes WHERE is_published = TRUE)
    );

CREATE POLICY "Teachers can manage questions of their quizzes" ON quiz_questions
    FOR ALL USING (
        quiz_id IN (SELECT id FROM quizzes WHERE created_by = auth.uid()::TEXT)
    );

-- Quiz attempts policies
CREATE POLICY "Users can view their own attempts" ON quiz_attempts
    FOR SELECT USING (user_id = auth.uid());

CREATE POLICY "Users can insert their own attempts" ON quiz_attempts
    FOR INSERT WITH CHECK (user_id = auth.uid());

CREATE POLICY "Users can update their own attempts" ON quiz_attempts
    FOR UPDATE USING (user_id = auth.uid());

CREATE POLICY "Teachers can view attempts for their quizzes" ON quiz_attempts
    FOR SELECT USING (
        quiz_id IN (SELECT id FROM quizzes WHERE created_by = auth.uid()::TEXT)
    );

-- Question bank policies
CREATE POLICY "Teachers can manage question bank" ON question_bank
    FOR ALL USING (created_by = auth.uid()::TEXT);

CREATE POLICY "Teachers can view school question bank" ON question_bank
    FOR SELECT USING (
        school_id IN (
            SELECT school_id::TEXT FROM teachers WHERE user_id = auth.uid()
        )
    );

-- Leaderboard policies
CREATE POLICY "Anyone can view leaderboard" ON quiz_leaderboard
    FOR SELECT USING (TRUE);

CREATE POLICY "System can manage leaderboard" ON quiz_leaderboard
    FOR ALL USING (TRUE);

-- ==================== FUNCTIONS ====================

-- Function to update quiz statistics
CREATE OR REPLACE FUNCTION update_quiz_stats()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE quizzes
    SET 
        total_questions = (SELECT COUNT(*) FROM quiz_questions WHERE quiz_id = NEW.quiz_id),
        total_points = (SELECT COALESCE(SUM(points), 0) FROM quiz_questions WHERE quiz_id = NEW.quiz_id),
        updated_at = NOW()
    WHERE id = NEW.quiz_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to update quiz stats when questions change
CREATE TRIGGER trigger_update_quiz_stats
    AFTER INSERT OR UPDATE OR DELETE ON quiz_questions
    FOR EACH ROW
    EXECUTE FUNCTION update_quiz_stats();

-- Function to update leaderboard after quiz attempt
CREATE OR REPLACE FUNCTION update_leaderboard_after_attempt()
RETURNS TRIGGER AS $$
DECLARE
    v_school_id TEXT;
BEGIN
    -- Get school_id from the quiz
    SELECT school_id INTO v_school_id FROM quizzes WHERE id = NEW.quiz_id;
    
    -- Update or insert leaderboard entry
    INSERT INTO quiz_leaderboard (user_id, school_id, total_quizzes_taken, total_score, total_points_possible, quizzes_passed, last_quiz_at)
    VALUES (NEW.user_id, v_school_id, 1, NEW.score, NEW.total_points, CASE WHEN NEW.passed THEN 1 ELSE 0 END, NOW())
    ON CONFLICT (user_id, school_id)
    DO UPDATE SET
        total_quizzes_taken = quiz_leaderboard.total_quizzes_taken + 1,
        total_score = quiz_leaderboard.total_score + NEW.score,
        total_points_possible = quiz_leaderboard.total_points_possible + NEW.total_points,
        quizzes_passed = quiz_leaderboard.quizzes_passed + CASE WHEN NEW.passed THEN 1 ELSE 0 END,
        average_score = (quiz_leaderboard.total_score + NEW.score)::DECIMAL / (quiz_leaderboard.total_quizzes_taken + 1),
        last_quiz_at = NOW(),
        updated_at = NOW();
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to update leaderboard after quiz completion
CREATE TRIGGER trigger_update_leaderboard
    AFTER INSERT ON quiz_attempts
    FOR EACH ROW
    WHEN (NEW.completed_at IS NOT NULL)
    EXECUTE FUNCTION update_leaderboard_after_attempt();

-- ==================== UPDATED_AT TRIGGERS ====================

CREATE TRIGGER update_quizzes_updated_at
    BEFORE UPDATE ON quizzes
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_quiz_questions_updated_at
    BEFORE UPDATE ON quiz_questions
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_question_bank_updated_at
    BEFORE UPDATE ON question_bank
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_quiz_leaderboard_updated_at
    BEFORE UPDATE ON quiz_leaderboard
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ==================== COMMENTS ====================
COMMENT ON TABLE quizzes IS 'Stores quiz metadata including settings and configuration';
COMMENT ON TABLE quiz_questions IS 'Stores individual questions for each quiz';
COMMENT ON TABLE quiz_attempts IS 'Records of user quiz attempts with scores and answers';
COMMENT ON TABLE question_bank IS 'Reusable question library for teachers';
COMMENT ON TABLE quiz_leaderboard IS 'Aggregated scores and rankings for users';
