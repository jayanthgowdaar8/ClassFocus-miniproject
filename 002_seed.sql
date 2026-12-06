BEGIN;
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Shared password for local demo accounts only.
INSERT INTO users (full_name, username, password_hash, role)
VALUES ('Demo Lecturer', 'lecturer1', crypt('ClassFocusDemo1!', gen_salt('bf', 10)), 'LECTURER')
ON CONFLICT (username) DO NOTHING;

INSERT INTO users (full_name, username, password_hash, role)
SELECT 'Demo Student ' || n, 'student' || n,
       crypt('ClassFocusDemo1!', gen_salt('bf', 10)), 'STUDENT'
FROM generate_series(1, 5) AS demo(n)
ON CONFLICT (username) DO NOTHING;

INSERT INTO students (student_id, roll_number, class_or_section)
SELECT u.user_id, 'DEMO0' || n, 'Demo A'
FROM generate_series(1, 5) AS demo(n)
JOIN users u ON u.username = 'student' || n AND u.role = 'STUDENT'
ON CONFLICT (student_id) DO NOTHING;

INSERT INTO courses (course_code, title)
VALUES ('CSE101', 'ClassFocus Demo Course')
ON CONFLICT (course_code) DO NOTHING;
COMMIT;
