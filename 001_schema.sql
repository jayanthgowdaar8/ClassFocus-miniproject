BEGIN;

CREATE TABLE users (
    user_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    full_name text NOT NULL,
    username text NOT NULL UNIQUE,
    password_hash text NOT NULL,
    role text NOT NULL CHECK (role IN ('LECTURER', 'STUDENT')),
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE students (
    student_id uuid PRIMARY KEY REFERENCES users(user_id),
    roll_number text NOT NULL UNIQUE,
    class_or_section text NOT NULL
);

CREATE TABLE courses (
    course_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    course_code text NOT NULL UNIQUE,
    title text NOT NULL
);

CREATE TABLE sessions (
    session_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    lecturer_id uuid NOT NULL REFERENCES users(user_id),
    course_id uuid NOT NULL REFERENCES courses(course_id),
    title text NOT NULL,
    start_time timestamptz NOT NULL DEFAULT now(),
    end_time timestamptz,
    status text NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'ENDED')),
    join_code text NOT NULL UNIQUE CHECK (join_code ~ '^[A-Z0-9]{6}$'),
    CHECK ((status = 'ACTIVE' AND end_time IS NULL)
        OR (status = 'ENDED' AND end_time IS NOT NULL AND end_time >= start_time))
);

CREATE TABLE session_members (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    session_id uuid NOT NULL REFERENCES sessions(session_id),
    student_id uuid NOT NULL REFERENCES students(student_id),
    joined_at timestamptz NOT NULL DEFAULT now(),
    join_status text NOT NULL DEFAULT 'JOINED' CHECK (join_status = 'JOINED'),
    UNIQUE (session_id, student_id)
);

CREATE TABLE activity_events (
    event_id uuid PRIMARY KEY,
    session_id uuid NOT NULL,
    student_id uuid NOT NULL,
    event_type text NOT NULL CHECK (event_type IN
        ('APP_SWITCH', 'SCREEN_OFF', 'SCREEN_ON', 'CALL_START', 'CALL_END')),
    package_name text,
    event_time timestamptz NOT NULL,
    received_at timestamptz NOT NULL DEFAULT now(),
    metadata jsonb NOT NULL DEFAULT '{}',
    FOREIGN KEY (session_id, student_id) REFERENCES session_members(session_id, student_id)
);

CREATE TABLE connectivity_periods (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    session_id uuid NOT NULL,
    student_id uuid NOT NULL,
    disconnected_at timestamptz NOT NULL,
    reconnected_at timestamptz,
    duration_seconds numeric GENERATED ALWAYS AS
        (extract(epoch FROM reconnected_at - disconnected_at)) STORED,
    CHECK (reconnected_at >= disconnected_at),
    FOREIGN KEY (session_id, student_id) REFERENCES session_members(session_id, student_id)
);

CREATE UNIQUE INDEX one_open_connectivity_gap
    ON connectivity_periods (session_id, student_id) WHERE reconnected_at IS NULL;

CREATE TABLE heartbeats (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    session_id uuid NOT NULL,
    student_id uuid NOT NULL,
    received_at timestamptz NOT NULL DEFAULT now(),
    device_time timestamptz NOT NULL,
    FOREIGN KEY (session_id, student_id) REFERENCES session_members(session_id, student_id)
);

CREATE TABLE attendance (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    session_id uuid NOT NULL,
    student_id uuid NOT NULL,
    connectivity_percent numeric NOT NULL CHECK (connectivity_percent BETWEEN 0 AND 100),
    violation_count integer NOT NULL CHECK (violation_count >= 0),
    final_status text NOT NULL CHECK (final_status IN ('PRESENT', 'ABSENT', 'PENDING_REVIEW')),
    finalized_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (session_id, student_id),
    FOREIGN KEY (session_id, student_id) REFERENCES session_members(session_id, student_id)
);

CREATE INDEX activity_events_session_student_time
    ON activity_events (session_id, student_id, event_time);
CREATE INDEX heartbeats_session_student_received
    ON heartbeats (session_id, student_id, received_at);

COMMIT;
