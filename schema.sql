create database cb1;

USE cb1;

CREATE TABLE patient (
    patient_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    birth_date DATE NOT NULL,
    gender CHAR(1) NOT NULL CHECK (gender IN ('L', 'P')),
    phone VARCHAR(15) NOT NULL
);

CREATE TABLE doctor (
    doctor_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    specialty VARCHAR(50) NOT NULL,
    phone VARCHAR(15) NOT NULL
);

CREATE TABLE appointment (
    appt_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appt_date DATE NOT NULL,
    appt_time TIME NOT NULL,
    status VARCHAR(20) NOT NULL CHECK (status IN ('Scheduled', 'Completed', 'Cancelled', 'No-Show')),
    FOREIGN KEY (patient_id) REFERENCES patient(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES doctor(doctor_id)
);

CREATE TABLE diagnosis (
    diag_id INT PRIMARY KEY AUTO_INCREMENT,
    appt_id INT NOT NULL,
    diag_text TEXT NOT NULL,
    FOREIGN KEY (appt_id) REFERENCES appointment(appt_id)
);

CREATE TABLE prescription (
    presc_id INT PRIMARY KEY AUTO_INCREMENT,
    appt_id INT NOT NULL,
    medicine_name VARCHAR(100) NOT NULL,
    qty INT NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (appt_id) REFERENCES appointment(appt_id)
);

CREATE TABLE payment (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    appt_id INT NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    pay_date DATE NOT NULL,
    pay_method VARCHAR(20) NOT NULL,
    FOREIGN KEY (appt_id) REFERENCES appointment(appt_id)
);
