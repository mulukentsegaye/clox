-- ==============================================================================
-- S-Tracker: Supabase Database Schema
-- Minimal, Modern Student Academics Tracker
-- ==============================================================================

-- 1. Create Extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 2. Courses Table
CREATE TABLE IF NOT EXISTS public.courses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    code TEXT,
    color_hex TEXT DEFAULT '#059669',
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- 3. Chapters Table (Checklist for course progress)
CREATE TABLE IF NOT EXISTS public.chapters (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    course_id UUID NOT NULL REFERENCES public.courses(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    chapter_number INTEGER NOT NULL DEFAULT 1,
    is_completed BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- 4. Tasks / Deliverables Table (Assignments, Quizzes, Midterms, Final Exams)
CREATE TABLE IF NOT EXISTS public.tasks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    course_id UUID NOT NULL REFERENCES public.courses(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    type TEXT NOT NULL CHECK (type IN ('assignment', 'quiz', 'mid_exam', 'final_exam', 'other')),
    due_date TIMESTAMPTZ NOT NULL,
    is_completed BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- 5. Performance Indexes
CREATE INDEX IF NOT EXISTS idx_chapters_course_id ON public.chapters(course_id);
CREATE INDEX IF NOT EXISTS idx_chapters_order ON public.chapters(course_id, chapter_number);
CREATE INDEX IF NOT EXISTS idx_tasks_course_id ON public.tasks(course_id);
CREATE INDEX IF NOT EXISTS idx_tasks_due_date ON public.tasks(due_date);
CREATE INDEX IF NOT EXISTS idx_tasks_upcoming ON public.tasks(due_date ASC) WHERE is_completed = false;

-- 6. Row Level Security (RLS)
-- Enables security while permitting access for anon and authenticated users
ALTER TABLE public.courses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.chapters ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tasks ENABLE ROW LEVEL SECURITY;

-- Permissive policies for active development / single-tenant or anon access
CREATE POLICY "Allow public read access to courses" ON public.courses FOR SELECT USING (true);
CREATE POLICY "Allow public insert to courses" ON public.courses FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow public update to courses" ON public.courses FOR UPDATE USING (true);
CREATE POLICY "Allow public delete to courses" ON public.courses FOR DELETE USING (true);

CREATE POLICY "Allow public read access to chapters" ON public.chapters FOR SELECT USING (true);
CREATE POLICY "Allow public insert to chapters" ON public.chapters FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow public update to chapters" ON public.chapters FOR UPDATE USING (true);
CREATE POLICY "Allow public delete to chapters" ON public.chapters FOR DELETE USING (true);

CREATE POLICY "Allow public read access to tasks" ON public.tasks FOR SELECT USING (true);
CREATE POLICY "Allow public insert to tasks" ON public.tasks FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow public update to tasks" ON public.tasks FOR UPDATE USING (true);
CREATE POLICY "Allow public delete to tasks" ON public.tasks FOR DELETE USING (true);

-- 7. Realtime configuration
-- Enable publication for realtime live streams if desired
ALTER PUBLICATION supabase_realtime ADD TABLE public.courses;
ALTER PUBLICATION supabase_realtime ADD TABLE public.chapters;
ALTER PUBLICATION supabase_realtime ADD TABLE public.tasks;

-- 8. Sample Seed Data
DO $$
DECLARE
    cs_id UUID := gen_random_uuid();
    math_id UUID := gen_random_uuid();
    ai_id UUID := gen_random_uuid();
BEGIN
    -- Only seed if table is currently empty
    IF NOT EXISTS (SELECT 1 FROM public.courses LIMIT 1) THEN
        -- Insert Courses
        INSERT INTO public.courses (id, name, code, color_hex) VALUES
            (cs_id, 'Data Structures & Algorithms', 'CS 301', '#059669'),
            (math_id, 'Probability & Linear Algebra', 'MATH 220', '#10B981'),
            (ai_id, 'Applied Machine Learning', 'AI 410', '#047857');

        -- Insert Chapters for CS 301
        INSERT INTO public.chapters (course_id, title, chapter_number, is_completed) VALUES
            (cs_id, 'Complexity & Big-O Notation', 1, true),
            (cs_id, 'Arrays, Stacks, and Queues', 2, true),
            (cs_id, 'Trees & Binary Search Trees', 3, true),
            (cs_id, 'Graph Traversals (BFS & DFS)', 4, false),
            (cs_id, 'Dynamic Programming Fundamentals', 5, false),
            (cs_id, 'Greedy Algorithms & Shortest Path', 6, false);

        -- Insert Deliverables for CS 301
        INSERT INTO public.tasks (course_id, title, type, due_date, is_completed) VALUES
            (cs_id, 'Problem Set 4: Graph Search', 'assignment', now() + interval '2 days', false),
            (cs_id, 'Midterm Examination', 'mid_exam', now() + interval '6 days', false),
            (cs_id, 'Final Capstone Project', 'final_exam', now() + interval '24 days', false);

        -- Insert Chapters for MATH 220
        INSERT INTO public.chapters (course_id, title, chapter_number, is_completed) VALUES
            (math_id, 'Vector Spaces & Subspaces', 1, true),
            (math_id, 'Matrix Factorization & SVD', 2, true),
            (math_id, 'Conditional Probability & Bayes', 3, false),
            (math_id, 'Random Variables & Distributions', 4, false);

        -- Insert Deliverables for MATH 220
        INSERT INTO public.tasks (course_id, title, type, due_date, is_completed) VALUES
            (math_id, 'Weekly Quiz: Matrix Inversion', 'quiz', now() + interval '1 day', false),
            (math_id, 'Midterm 2 (Vectors & SVD)', 'mid_exam', now() + interval '11 days', false);

        -- Insert Chapters for AI 410
        INSERT INTO public.chapters (course_id, title, chapter_number, is_completed) VALUES
            (ai_id, 'Linear & Logistic Regression', 1, true),
            (ai_id, 'Neural Networks & Backprop', 2, false),
            (ai_id, 'Convolutional Networks for Vision', 3, false),
            (ai_id, 'Transformer Architectures & Attention', 4, false);

        -- Insert Deliverables for AI 410
        INSERT INTO public.tasks (course_id, title, type, due_date, is_completed) VALUES
            (ai_id, 'Lab 2: PyTorch Model Training', 'assignment', now() + interval '4 days', false),
            (ai_id, 'Final Comprehensive Exam', 'final_exam', now() + interval '30 days', false);
    END IF;
END $$;
