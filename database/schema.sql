
-- ============================================================================
-- GYM - YOGA MANAGEMENT SYSTEM (TOPIC 19 - INT4211)
-- File: schema.sql (PostgreSQL / Supabase)
-- Recreate all 14 tables, primary keys, foreign keys, constraints and indexes
-- ============================================================================

DROP TABLE IF EXISTS body_metrics CASCADE;
DROP TABLE IF EXISTS workout_logs CASCADE;
DROP TABLE IF EXISTS check_ins CASCADE;
DROP TABLE IF EXISTS bookings CASCADE;
DROP TABLE IF EXISTS class_sessions CASCADE;
DROP TABLE IF EXISTS classes CASCADE;
DROP TABLE IF EXISTS member_subscriptions CASCADE;
DROP TABLE IF EXISTS membership_plans CASCADE;
DROP TABLE IF EXISTS disciplines CASCADE;
DROP TABLE IF EXISTS training_rooms CASCADE;
DROP TABLE IF EXISTS branches CASCADE;
DROP TABLE IF EXISTS trainers CASCADE;
DROP TABLE IF EXISTS members CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- 1. User accounts (shared by members and administrators)
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    email VARCHAR(150) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(20),
    role VARCHAR(20) NOT NULL
        CHECK (role IN ('MEMBER', 'ADMIN')),
    created_at TIMESTAMP DEFAULT NOW()
);

-- 2. Member profiles
CREATE TABLE members (
    id SERIAL PRIMARY KEY,
    user_id INT UNIQUE NOT NULL
        REFERENCES users(id) ON DELETE CASCADE,
    qr_code VARCHAR(100) UNIQUE NOT NULL,
    date_of_birth DATE,
    gender VARCHAR(10),
    status VARCHAR(20) DEFAULT 'ACTIVE'
);

-- 3. Trainers
CREATE TABLE trainers (
    id SERIAL PRIMARY KEY,
    user_id INT
        REFERENCES users(id) ON DELETE SET NULL,
    full_name VARCHAR(100) NOT NULL,
    specialization VARCHAR(100),
    certifications VARCHAR(200),
    years_of_experience INT DEFAULT 1,
    avatar_url TEXT
);

-- 4. Gym branches
CREATE TABLE branches (
    id SERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    address TEXT NOT NULL,
    phone_number VARCHAR(20)
);

-- 5. Training rooms belonging to branches
CREATE TABLE training_rooms (
    id SERIAL PRIMARY KEY,
    branch_id INT NOT NULL
        REFERENCES branches(id) ON DELETE CASCADE,
    room_name VARCHAR(100) NOT NULL,
    capacity INT NOT NULL CHECK (capacity > 0)
);

-- 6. Training disciplines (Gym, Yoga, Zumba, Pilates, Boxing...)
CREATE TABLE disciplines (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL,
    description TEXT
);

-- 7. Membership plans
CREATE TABLE membership_plans (
    id SERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    type VARCHAR(20) NOT NULL
        CHECK (type IN ('MONTHLY', 'SESSION', 'PERSONAL')),
    duration_days INT NOT NULL CHECK (duration_days > 0),
    total_sessions INT NOT NULL CHECK (total_sessions > 0),
    price NUMERIC(12,0) NOT NULL CHECK (price >= 0),
    status VARCHAR(20) DEFAULT 'ON_SALE'
);

-- 8. Member subscriptions
CREATE TABLE member_subscriptions (
    id SERIAL PRIMARY KEY,
    member_id INT NOT NULL
        REFERENCES members(id) ON DELETE CASCADE,
    membership_plan_id INT NOT NULL
        REFERENCES membership_plans(id),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    remaining_sessions INT NOT NULL
        CHECK (remaining_sessions >= 0),
    status VARCHAR(20) DEFAULT 'ACTIVE'
);

-- 9. Recurring classes (2 = Monday ... 8 = Sunday)
CREATE TABLE classes (
    id SERIAL PRIMARY KEY,
    training_room_id INT NOT NULL
        REFERENCES training_rooms(id),
    trainer_id INT NOT NULL
        REFERENCES trainers(id),
    discipline_id INT NOT NULL
        REFERENCES disciplines(id),
    name VARCHAR(150) NOT NULL,
    day_of_week INT NOT NULL
        CHECK (day_of_week BETWEEN 2 AND 8),
    start_time TIME NOT NULL,
    end_time TIME NOT NULL
);

-- 10. Individual class sessions scheduled on specific dates
CREATE TABLE class_sessions (
    id SERIAL PRIMARY KEY,
    class_id INT NOT NULL
        REFERENCES classes(id) ON DELETE CASCADE,
    session_date DATE NOT NULL,
    status VARCHAR(20) DEFAULT 'UPCOMING'
        CHECK (status IN ('UPCOMING', 'COMPLETED', 'CANCELLED')),
    UNIQUE (class_id, session_date)
);

-- 11. Class bookings (supports waitlist)
CREATE TABLE bookings (
    id SERIAL PRIMARY KEY,
    class_session_id INT NOT NULL
        REFERENCES class_sessions(id) ON DELETE CASCADE,
    member_id INT NOT NULL
        REFERENCES members(id) ON DELETE CASCADE,
    status VARCHAR(20) NOT NULL
        CHECK (status IN ('BOOKED', 'WAITLISTED', 'CANCELLED', 'ABSENT')),
    booked_at TIMESTAMP DEFAULT NOW()
);

-- 12. QR code check-in history at gym branches
CREATE TABLE check_ins (
    id SERIAL PRIMARY KEY,
    member_id INT NOT NULL
        REFERENCES members(id) ON DELETE CASCADE,
    branch_id INT NOT NULL
        REFERENCES branches(id),
    class_session_id INT
        REFERENCES class_sessions(id) ON DELETE SET NULL,
    checked_in_at TIMESTAMP DEFAULT NOW(),
    status VARCHAR(20) DEFAULT 'VALID'
);

-- 13. Personal workout logs
CREATE TABLE workout_logs (
    id SERIAL PRIMARY KEY,
    member_id INT NOT NULL
        REFERENCES members(id) ON DELETE CASCADE,
    workout_date DATE NOT NULL DEFAULT CURRENT_DATE,
    exercise_name VARCHAR(150) NOT NULL,
    sets INT NOT NULL CHECK (sets > 0),
    reps INT NOT NULL CHECK (reps > 0),
    weight_kg NUMERIC(6,2) DEFAULT 0,
    notes TEXT
);

-- 14. Member body metrics
CREATE TABLE body_metrics (
    id SERIAL PRIMARY KEY,
    member_id INT NOT NULL
        REFERENCES members(id) ON DELETE CASCADE,
    measured_at DATE NOT NULL DEFAULT CURRENT_DATE,
    height_cm NUMERIC(5,2),
    weight_kg NUMERIC(5,2) NOT NULL,
    body_fat_percentage NUMERIC(5,2),
    bmi NUMERIC(5,2)
);

-- ============================================================================
-- INDEXES: Optimize common database queries
-- ============================================================================

CREATE INDEX idx_members_qr_code
    ON members(qr_code);

CREATE INDEX idx_member_subscriptions_member_status_end_date
    ON member_subscriptions(member_id, status, end_date);

CREATE INDEX idx_classes_day_of_week
    ON classes(day_of_week);

CREATE INDEX idx_class_sessions_date_status
    ON class_sessions(session_date, status);

CREATE INDEX idx_bookings_session_status_booked_at
    ON bookings(class_session_id, status, booked_at);

CREATE INDEX idx_bookings_member
    ON bookings(member_id);

CREATE INDEX idx_check_ins_member_checked_in_at
    ON check_ins(member_id, checked_in_at);

CREATE INDEX idx_workout_logs_member_date
    ON workout_logs(member_id, workout_date);

CREATE INDEX idx_body_metrics_member_date
    ON body_metrics(member_id, measured_at);
