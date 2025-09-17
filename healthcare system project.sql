DROP DATABASE IF EXISTS HealthcareSystem;
CREATE DATABASE HealthcareSystem;
USE HealthcareSystem;

-- 1. Patients Table

CREATE TABLE Patients (
    patient_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    gender ENUM('Male','Female','Other'),
    dob DATE,
    phone VARCHAR(20),
    address VARCHAR(200)
);


-- 2. Doctors Table

CREATE TABLE Doctors (
    doctor_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    specialization VARCHAR(100),
    phone VARCHAR(20),
    email VARCHAR(150)
);


-- 3. Appointments Table

CREATE TABLE Appointments (
    appointment_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT,
    doctor_id INT,
    appointment_date DATE,
    appointment_time TIME,
    status ENUM('Scheduled','Completed','Cancelled') DEFAULT 'Scheduled',
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES Doctors(doctor_id)
);


-- 4. MedicalRecords Table

CREATE TABLE MedicalRecords (
    record_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT,
    doctor_id INT,
    diagnosis VARCHAR(500),
    prescription VARCHAR(500),
    record_date DATE,
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES Doctors(doctor_id)
);


-- 5. Billing Table

CREATE TABLE Billing (
    bill_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT,
    amount DECIMAL(10,2),
    bill_date DATE,
    status ENUM('Paid','Unpaid') DEFAULT 'Unpaid',
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);


-- Insert Sample Data

-- Patients
INSERT INTO Patients (name, gender, dob, phone, address) VALUES
('Manju', 'Female', '1990-05-12', '9876543210', 'Chennai'),
('Dinesh', 'Male', '1985-07-20', '8765432109', 'Bangalore'),
('Santhosh', 'Male', '1992-03-15', '7654321098', 'Delhi');

-- Doctors
INSERT INTO Doctors (name, specialization, phone, email) VALUES
('Kalaiyarasi', 'Cardiologist', '9123456780', 'kalaiyarasi@example.com'),
('Rajamani', 'Orthopedic', '9234567890', 'rajamani@example.com'),
('Ishwarya', 'General Physician', '9345678901', 'ishwarya@example.com');

-- Appointments
INSERT INTO Appointments (patient_id, doctor_id, appointment_date, appointment_time, status) VALUES
(1, 1, '2025-09-20', '10:00:00', 'Scheduled'),
(2, 2, '2025-09-21', '11:30:00', 'Completed'),
(3, 3, '2025-09-22', '09:00:00', 'Scheduled');

-- Medical Records
INSERT INTO MedicalRecords (patient_id, doctor_id, diagnosis, prescription, record_date) VALUES
(1, 1, 'Hypertension', 'Medication A 10mg daily', '2025-09-20'),
(2, 2, 'Fractured Arm', 'Cast for 6 weeks', '2025-09-21'),
(3, 3, 'Fever & Cold', 'Paracetamol 500mg', '2025-09-22');

-- Billing
INSERT INTO Billing (patient_id, amount, bill_date, status) VALUES
(1, 1500.00, '2025-09-20', 'Unpaid'),
(2, 3000.00, '2025-09-21', 'Paid'),
(3, 500.00, '2025-09-22', 'Unpaid');

-- Useful Queries
-- all patients with their latest appointment
SELECT p.name AS Patient, d.name AS Doctor, a.appointment_date, a.appointment_time, a.status
FROM Patients p
JOIN Appointments a ON p.patient_id = a.patient_id
JOIN Doctors d ON a.doctor_id = d.doctor_id;

-- medical records of a patient
SELECT p.name AS Patient, d.name AS Doctor, m.diagnosis, m.prescription, m.record_date
FROM MedicalRecords m
JOIN Patients p ON m.patient_id = p.patient_id
JOIN Doctors d ON m.doctor_id = d.doctor_id
WHERE p.name = 'Manju';

-- unpaid bills
SELECT p.name AS Patient, b.amount, b.bill_date, b.status
FROM Billing b
JOIN Patients p ON b.patient_id = p.patient_id
WHERE b.status = 'Unpaid';

-- Total billing amount 
SELECT p.name AS Patient, SUM(b.amount) AS Total_Billing
FROM Billing b
JOIN Patients p ON b.patient_id = p.patient_id
GROUP BY p.name;
