-- ================================================
-- AttParStudents Database Schema
-- Academic Attendance Management System v2.0
-- ================================================

CREATE DATABASE IF NOT EXISTS attparstudents_db 
CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE attparstudents_db;

-- ================================================
-- STUDENTS TABLE
-- Stores student information and enrollment data
-- ================================================
CREATE TABLE IF NOT EXISTS students (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fullname VARCHAR(255) NOT NULL,
    matricule VARCHAR(50) NOT NULL UNIQUE,
    group_id VARCHAR(50) NOT NULL,
    email VARCHAR(255) DEFAULT NULL,
    phone VARCHAR(20) DEFAULT NULL,
    enrollment_date DATE DEFAULT (curdate()),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_matricule (matricule),
    INDEX idx_group (group_id),
    INDEX idx_active (is_active),
    INDEX idx_fullname (fullname)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================================
-- PROFESSORS TABLE
-- Stores professor information
-- ================================================
CREATE TABLE IF NOT EXISTS professors (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fullname VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    phone VARCHAR(20) DEFAULT NULL,
    department VARCHAR(100) DEFAULT NULL,
    specialization VARCHAR(255) DEFAULT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_email (email),
    INDEX idx_department (department),
    INDEX idx_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================================
-- ATTENDANCE SESSIONS TABLE
-- Manages class sessions and attendance periods
-- ================================================
CREATE TABLE IF NOT EXISTS attendance_sessions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    course_id VARCHAR(50) NOT NULL,
    course_name VARCHAR(255) DEFAULT NULL,
    group_id VARCHAR(50) NOT NULL,
    date DATE NOT NULL,
    time_slot VARCHAR(50) DEFAULT NULL,
    opened_by VARCHAR(100) NOT NULL,
    status ENUM('open', 'closed', 'cancelled') DEFAULT 'open',
    notes TEXT DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    closed_at TIMESTAMP NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_course (course_id),
    INDEX idx_group (group_id),
    INDEX idx_date (date),
    INDEX idx_status (status),
    INDEX idx_course_group_date (course_id, group_id, date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================================
-- ATTENDANCE RECORDS TABLE
-- Tracks individual student attendance per session
-- ================================================
CREATE TABLE IF NOT EXISTS attendance_records (
    id INT AUTO_INCREMENT PRIMARY KEY,
    session_id INT NOT NULL,
    student_id INT NOT NULL,
    status ENUM('present', 'absent', 'late', 'excused') DEFAULT 'absent',
    participated BOOLEAN DEFAULT FALSE,
    participation_score INT DEFAULT 0,
    remarks TEXT DEFAULT NULL,
    recorded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (session_id) REFERENCES attendance_sessions(id) ON DELETE CASCADE,
    FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
    
    UNIQUE KEY unique_session_student (session_id, student_id),
    INDEX idx_session (session_id),
    INDEX idx_student (student_id),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================================
-- SAMPLE DATA - PROFESSORS
-- ================================================
INSERT INTO professors (fullname, email, phone, department, specialization) VALUES
('Dr. Ahmed Mansouri', 'ahmed.mansouri@university.dz', '+213 555 123 456', 'Computer Science', 'Web Development & Databases'),
('Prof. Fatima Zohra Belkaid', 'fatima.belkaid@university.dz', '+213 555 234 567', 'Computer Science', 'Artificial Intelligence'),
('Dr. Karim Bencheikh', 'karim.bencheikh@university.dz', '+213 555 345 678', 'Mathematics', 'Applied Mathematics & Statistics'),
('Prof. Amina Djebar', 'amina.djebar@university.dz', '+213 555 456 789', 'Computer Science', 'Networks & Security'),
('Dr. Youcef Brahimi', 'youcef.brahimi@university.dz', '+213 555 567 890', 'Software Engineering', 'Mobile Development'),
('Prof. Nadia Kaci', 'nadia.kaci@university.dz', '+213 555 678 901', 'Computer Science', 'Data Science & Big Data'),
('Dr. Mehdi Zeroual', 'mehdi.zeroual@university.dz', '+213 555 789 012', 'Computer Science', 'Cloud Computing'),
('Prof. Samira Ouali', 'samira.ouali@university.dz', '+213 555 890 123', 'Computer Science', 'HCI & UX Design');

-- ================================================
-- SAMPLE DATA - STUDENTS
-- ================================================
INSERT INTO students (fullname, matricule, group_id, email) VALUES
-- Group G1
('Amira Benali', '211001', 'G1', 'amira.benali@university.dz'),
('Yacine Mahmoudi', '211002', 'G1', 'yacine.mahmoudi@university.dz'),
('Rayan Boudiaf', '211003', 'G1', 'rayan.boudiaf@university.dz'),
('Karim Meziane', '211004', 'G1', 'karim.meziane@university.dz'),
('Yasmine Hammadi', '211005', 'G1', 'yasmine.hammadi@university.dz'),
('Sofiane Aït Ahmed', '211006', 'G1', 'sofiane.aitahmed@university.dz'),
('Meriem Bouzid', '211007', 'G1', 'meriem.bouzid@university.dz'),
('Amine Laroui', '211008', 'G1', 'amine.laroui@university.dz'),
('Imane Djelloul', '211009', 'G1', 'imane.djelloul@university.dz'),
('Farid Benkhaled', '211010', 'G1', 'farid.benkhaled@university.dz'),

-- Group G2
('Salma Khelifa', '212001', 'G2', 'salma.khelifa@university.dz'),
('Nour Saidi', '212002', 'G2', 'nour.saidi@university.dz'),
('Lina Cherif', '212003', 'G2', 'lina.cherif@university.dz'),
('Bilal Zerrouki', '212004', 'G2', 'bilal.zerrouki@university.dz'),
('Houda Messaoudi', '212005', 'G2', 'houda.messaoudi@university.dz'),
('Walid Bouazza', '212006', 'G2', 'walid.bouazza@university.dz'),
('Nassima Chelghoum', '212007', 'G2', 'nassima.chelghoum@university.dz'),
('Riadh Belhadj', '212008', 'G2', 'riadh.belhadj@university.dz'),
('Zahra Boukhari', '212009', 'G2', 'zahra.boukhari@university.dz'),
('Tarek Slimani', '212010', 'G2', 'tarek.slimani@university.dz'),

-- Group G3
('Lydia Amrani', '213001', 'G3', 'lydia.amrani@university.dz'),
('Hichem Bouchair', '213002', 'G3', 'hichem.bouchair@university.dz'),
('Sarah Brahimi', '213003', 'G3', 'sarah.brahimi@university.dz'),
('Mohamed Ghazi', '213004', 'G3', 'mohamed.ghazi@university.dz'),
('Rania Mokrani', '213005', 'G3', 'rania.mokrani@university.dz'),
('Sami Djaballah', '213006', 'G3', 'sami.djaballah@university.dz'),
('Khadija Ould Ali', '213007', 'G3', 'khadija.ouldali@university.dz'),
('Yasser Belkacem', '213008', 'G3', 'yasser.belkacem@university.dz'),
('Nawel Touati', '213009', 'G3', 'nawel.touati@university.dz'),
('Rachid Mammeri', '213010', 'G3', 'rachid.mammeri@university.dz');

-- ================================================
-- SAMPLE SESSIONS
-- ================================================
INSERT INTO attendance_sessions (course_id, course_name, group_id, date, time_slot, opened_by, status) VALUES
('WEB301', 'Advanced Web Development', 'G1', '2025-01-20', '08:00-10:00', 'Dr. Ahmed Mansouri', 'closed'),
('WEB301', 'Advanced Web Development', 'G1', '2025-01-27', '08:00-10:00', 'Dr. Ahmed Mansouri', 'closed'),
('WEB301', 'Advanced Web Development', 'G2', '2025-01-21', '10:00-12:00', 'Dr. Ahmed Mansouri', 'open'),
('DB302', 'Database Management', 'G1', '2025-01-22', '14:00-16:00', 'Prof. Fatima Zohra Belkaid', 'closed'),
('AI305', 'Artificial Intelligence', 'G3', '2025-01-23', '10:00-12:00', 'Prof. Fatima Zohra Belkaid', 'open');

-- ================================================
-- SAMPLE ATTENDANCE RECORDS
-- ================================================
INSERT INTO attendance_records (session_id, student_id, status, participated, participation_score) VALUES
-- Session 1 (WEB301 - G1)
(1, 1, 'present', TRUE, 5),
(1, 2, 'present', TRUE, 4),
(1, 3, 'absent', FALSE, 0),
(1, 4, 'present', FALSE, 2),
(1, 5, 'present', TRUE, 5),
(1, 6, 'late', TRUE, 3),

-- Session 2 (WEB301 - G1)
(2, 1, 'present', TRUE, 5),
(2, 2, 'late', TRUE, 3),
(2, 3, 'present', TRUE, 4),
(2, 4, 'present', FALSE, 1),
(2, 5, 'present', TRUE, 5),
(2, 6, 'present', TRUE, 4);

-- ================================================
-- VIEWS FOR REPORTING
-- ================================================
CREATE OR REPLACE VIEW v_attendance_summary AS
SELECT 
    s.id,
    s.fullname,
    s.matricule,
    s.group_id,
    COUNT(ar.id) as total_sessions,
    SUM(CASE WHEN ar.status = 'present' THEN 1 ELSE 0 END) as present_count,
    SUM(CASE WHEN ar.status = 'absent' THEN 1 ELSE 0 END) as absent_count,
    SUM(CASE WHEN ar.participated = TRUE THEN 1 ELSE 0 END) as participation_count,
    ROUND(AVG(CASE WHEN ar.status = 'present' THEN 100 ELSE 0 END), 2) as attendance_rate
FROM students s
LEFT JOIN attendance_records ar ON s.id = ar.student_id
GROUP BY s.id, s.fullname, s.matricule, s.group_id;

-- ================================================
-- SYSTEM INFO
-- ================================================
SELECT 'AttParStudents Database Created Successfully!' as Status;
SELECT COUNT(*) as 'Total Students' FROM students;
SELECT COUNT(*) as 'Total Professors' FROM professors;
SELECT COUNT(*) as 'Total Sessions' FROM attendance_sessions;
SELECT COUNT(*) as 'Total Records' FROM attendance_records;