-- ============================================================
-- HW2 Database Setup: Seed data + missing tables
-- Current date context: 2026-02-25
-- ============================================================

-- ---- Existing tables: insert seed data ----

INSERT INTO Patient (name, phone, email, address, status) VALUES
('Alice Johnson',  '555-0101', 'alice@email.com',  '123 Main St',      'scheduled'),
('Bob Smith',      '555-0102', 'bob@email.com',    '456 Oak Ave',       'recently_visited'),
('Carol White',    '555-0103', 'carol@email.com',  '789 Pine Rd',       'up_for_next_visit'),
('David Brown',    '555-0104', 'david@email.com',  '321 Elm St',        'scheduled'),
('Eva Martinez',   '555-0105', 'eva@email.com',    '654 Maple Dr',      'contacted'),
('Frank Lee',      '555-0106', 'frank@email.com',  '987 Cedar Ln',      'dormant'),
('Grace Kim',      '555-0107', 'grace@email.com',  '147 Birch Blvd',    'scheduled'),
('Henry Davis',    '555-0108', 'henry@email.com',  '258 Walnut Way',    'recently_visited'),
('Isabel Clark',   '555-0109', 'isabel@email.com', '369 Spruce St',     'scheduled'),
('James Wilson',   '555-0110', 'james@email.com',  '741 Ash Ave',       'up_for_next_visit');

INSERT INTO Staff (name, role, monthly_salary, phone, email) VALUES
('Dr. Sarah Parker',   'dentist',        8500.00, '555-1001', 'sparker@clinic.com'),
('Dr. Michael Chen',   'dentist',        8200.00, '555-1002', 'mchen@clinic.com'),
('Lisa Rodriguez',     'hygienist',      4500.00, '555-1003', 'lrodriguez@clinic.com'),
('Tom Anderson',       'hygienist',      4200.00, '555-1004', 'tanderson@clinic.com'),
('Nancy Taylor',       'receptionist',   3000.00, '555-1005', 'ntaylor@clinic.com'),
('Kevin Harris',       'office_manager', 4800.00, '555-1006', 'kharris@clinic.com'),
('Dr. Emily Johnson',  'orthodontist',   9000.00, '555-1007', 'ejohnson@clinic.com'),
('Rachel Green',       'hygienist',      4300.00, '555-1008', 'rgreen@clinic.com'),
('Dr. Paul Martinez',  'dentist',        7800.00, '555-1009', 'pmartinez@clinic.com'),
('Susan Lee',          'receptionist',   2900.00, '555-1010', 'slee@clinic.com');

INSERT INTO Room (room_number) VALUES ('R01'), ('R02'), ('R03'), ('R04'), ('R05');

INSERT INTO `Procedure` (code, category, description, standard_cost) VALUES
('D0120', 'Diagnostic',   'Periodic oral evaluation',              65.00),
('D0210', 'Diagnostic',   'Complete series of radiographic images',150.00),
('D1110', 'Preventive',   'Prophylaxis - adult cleaning',           95.00),
('D1120', 'Preventive',   'Prophylaxis - child cleaning',           75.00),
('D2140', 'Restorative',  'Amalgam restoration, one surface',      165.00),
('D2160', 'Restorative',  'Amalgam restoration, three surfaces',   265.00),
('D3310', 'Endodontics',  'Root canal - anterior tooth',           750.00),
('D4341', 'Periodontics', 'Periodontal scaling, per quadrant',     225.00),
('D7140', 'Oral Surgery', 'Extraction, erupted tooth',             185.00),
('D8080', 'Orthodontics', 'Comprehensive orthodontic treatment',  4500.00);

-- ---- New tables ----

CREATE TABLE License (
  id               INT          NOT NULL AUTO_INCREMENT,
  staff_id         INT          NOT NULL,
  license_type     VARCHAR(100) NOT NULL,
  license_number   VARCHAR(50)  NOT NULL,
  expiry_date      DATE         NOT NULL,
  issuing_authority VARCHAR(100),
  PRIMARY KEY (id),
  FOREIGN KEY (staff_id) REFERENCES Staff(id)
);

-- Some expire in 2027 ("next year" from 2026-02-25)
INSERT INTO License (staff_id, license_type, license_number, expiry_date, issuing_authority) VALUES
(1, 'General Dentistry',          'DDS-10234',  '2027-03-15', 'California Dental Board'),
(2, 'General Dentistry',          'DDS-10587',  '2026-11-30', 'California Dental Board'),
(3, 'Dental Hygiene',             'RDH-20345',  '2027-06-01', 'California Dental Board'),
(4, 'Dental Hygiene',             'RDH-20891',  '2028-01-20', 'California Dental Board'),
(7, 'Orthodontics',               'ORTH-30112', '2027-09-10', 'American Board of Orthodontics'),
(7, 'General Dentistry',          'DDS-30445',  '2026-05-15', 'California Dental Board'),
(8, 'Dental Hygiene',             'RDH-20654',  '2027-12-01', 'California Dental Board'),
(9, 'General Dentistry',          'DDS-10932',  '2028-07-22', 'California Dental Board'),
(1, 'DEA Controlled Substances',  'DEA-40123',  '2027-04-30', 'DEA'),
(2, 'Sedation Permit',            'SED-50678',  '2029-02-14', 'California Dental Board');

CREATE TABLE Appointment (
  id         INT  NOT NULL AUTO_INCREMENT,
  patient_id INT  NOT NULL,
  staff_id   INT  NOT NULL,
  room_id    INT  NOT NULL,
  date       DATE NOT NULL,
  start_time TIME NOT NULL,
  end_time   TIME NOT NULL,
  PRIMARY KEY (id),
  FOREIGN KEY (patient_id) REFERENCES Patient(id),
  FOREIGN KEY (staff_id)   REFERENCES Staff(id),
  FOREIGN KEY (room_id)    REFERENCES Room(id)
);

-- 2025 appointments (last year) + 2026 within next 3 months (by 2026-05-25) + one beyond
INSERT INTO Appointment (patient_id, staff_id, room_id, date, start_time, end_time) VALUES
(1,  1, 1, '2025-03-10', '09:00:00', '10:00:00'),
(2,  2, 2, '2025-05-15', '10:30:00', '11:30:00'),
(3,  3, 3, '2025-07-20', '11:00:00', '12:00:00'),
(4,  1, 1, '2025-09-05', '14:00:00', '15:00:00'),
(5,  7, 2, '2025-11-12', '09:30:00', '11:00:00'),
(6,  2, 3, '2025-12-01', '15:00:00', '16:00:00'),
(1,  3, 4, '2026-03-05', '09:00:00', '10:00:00'),
(2,  1, 1, '2026-03-18', '10:00:00', '11:00:00'),
(7,  2, 2, '2026-04-10', '13:00:00', '14:00:00'),
(8,  4, 3, '2026-05-02', '11:30:00', '12:30:00'),
(9,  1, 1, '2026-05-20', '09:00:00', '10:00:00'),
(10, 3, 4, '2026-06-15', '14:00:00', '15:00:00');

CREATE TABLE AppointmentProcedure (
  id             INT          NOT NULL AUTO_INCREMENT,
  appointment_id INT          NOT NULL,
  procedure_id   INT          NOT NULL,
  actual_cost    DECIMAL(10,2) NOT NULL,
  notes          TEXT,
  PRIMARY KEY (id),
  FOREIGN KEY (appointment_id) REFERENCES Appointment(id),
  FOREIGN KEY (procedure_id)   REFERENCES `Procedure`(id)
);

-- Procedures performed in 2025 appointments (ids 1-6)
INSERT INTO AppointmentProcedure (appointment_id, procedure_id, actual_cost, notes) VALUES
(1, 1,   65.00, 'Routine evaluation'),
(1, 3,   95.00, 'Adult cleaning performed'),
(2, 1,   65.00, 'Routine evaluation'),
(2, 5,  165.00, 'Filled cavity on molar'),
(3, 3,   95.00, 'Cleaning, no issues'),
(4, 2,  150.00, 'Full X-rays taken'),
(4, 6,  265.00, 'Three-surface restoration'),
(5, 10,4500.00, 'Started orthodontic treatment'),
(6, 7,  750.00, 'Root canal completed'),
(6, 9,  185.00, 'Extraction of wisdom tooth');

CREATE TABLE InsuranceProvider (
  id              INT          NOT NULL AUTO_INCREMENT,
  name            VARCHAR(100) NOT NULL,
  contact_info    VARCHAR(100),
  billing_address VARCHAR(255),
  PRIMARY KEY (id)
);

INSERT INTO InsuranceProvider (name, contact_info, billing_address) VALUES
('Delta Dental',     '1-800-932-0783', 'PO Box 9085, Farmington Hills, MI 48333'),
('Cigna Dental',     '1-800-997-1654', '900 Cottage Grove Rd, Bloomfield, CT 06002'),
('Aetna Dental',     '1-877-238-6200', '151 Farmington Ave, Hartford, CT 06156'),
('MetLife Dental',   '1-800-942-0854', '200 Park Ave, New York, NY 10166'),
('Guardian Dental',  '1-800-541-7846', '7 Hanover Square, New York, NY 10004'),
('Humana Dental',    '1-877-877-1051', '500 W Main St, Louisville, KY 40202'),
('United Concordia', '1-800-332-0366', '4401 Deer Path Rd, Harrisburg, PA 17110'),
('Ameritas Life',    '1-800-487-5553', 'PO Box 81889, Lincoln, NE 68501');

CREATE TABLE PatientInsurance (
  id                    INT         NOT NULL AUTO_INCREMENT,
  patient_id            INT         NOT NULL,
  insurance_provider_id INT         NOT NULL,
  subscriber_id         VARCHAR(50),
  patient_id_on_plan    VARCHAR(50),
  coverage_type         VARCHAR(50),
  coverage_amount       DECIMAL(10,2),
  is_primary            BOOLEAN     DEFAULT TRUE,
  PRIMARY KEY (id),
  FOREIGN KEY (patient_id)            REFERENCES Patient(id),
  FOREIGN KEY (insurance_provider_id) REFERENCES InsuranceProvider(id)
);

INSERT INTO PatientInsurance (patient_id, insurance_provider_id, subscriber_id, patient_id_on_plan, coverage_type, coverage_amount, is_primary) VALUES
(1,  1, 'DD-10001', 'P-10001',   'comprehensive', 2000.00, TRUE),
(2,  2, 'CG-20002', 'P-20002',   'basic',         1500.00, TRUE),
(3,  3, 'AE-30003', 'P-30003',   'comprehensive', 1800.00, TRUE),
(4,  4, 'ML-40004', 'P-40004',   'basic',         1200.00, TRUE),
(5,  1, 'DD-10005', 'P-10005',   'comprehensive', 2000.00, TRUE),
(6,  5, 'GD-50006', 'P-50006',   'orthodontic',   3000.00, TRUE),
(7,  2, 'CG-20007', 'P-20007',   'comprehensive', 1500.00, TRUE),
(8,  6, 'HU-60008', 'P-60008',   'basic',         1000.00, TRUE),
(9,  1, 'DD-10009', 'P-10009',   'comprehensive', 2000.00, TRUE),
(10, 7, 'UC-70010', 'P-70010',   'basic',         1200.00, TRUE),
(3,  4, 'ML-40003', 'P-40003-B', 'supplemental',   500.00, FALSE);

CREATE TABLE Invoice (
  id             INT           NOT NULL AUTO_INCREMENT,
  appointment_id INT           NOT NULL,
  patient_id     INT           NOT NULL,
  total_amount   DECIMAL(10,2) NOT NULL,
  amount_owed    DECIMAL(10,2) NOT NULL,
  status         ENUM('pending','partial','paid') DEFAULT 'pending',
  created_date   DATE          NOT NULL,
  PRIMARY KEY (id),
  FOREIGN KEY (appointment_id) REFERENCES Appointment(id),
  FOREIGN KEY (patient_id)     REFERENCES Patient(id)
);

INSERT INTO Invoice (appointment_id, patient_id, total_amount, amount_owed, status, created_date) VALUES
(1, 1,  160.00,    0.00, 'paid',    '2025-03-10'),
(2, 2,  230.00,    0.00, 'paid',    '2025-05-15'),
(3, 3,   95.00,    0.00, 'paid',    '2025-07-20'),
(4, 4,  415.00,  115.00, 'partial', '2025-09-05'),
(5, 5, 4500.00, 2000.00, 'partial', '2025-11-12'),
(6, 6,  935.00,  435.00, 'partial', '2025-12-01');

CREATE TABLE Payment (
  id           INT           NOT NULL AUTO_INCREMENT,
  invoice_id   INT           NOT NULL,
  payment_type ENUM('insurance','patient') NOT NULL,
  amount       DECIMAL(10,2) NOT NULL,
  payment_date DATE          NOT NULL,
  PRIMARY KEY (id),
  FOREIGN KEY (invoice_id) REFERENCES Invoice(id)
);

INSERT INTO Payment (invoice_id, payment_type, amount, payment_date) VALUES
(1, 'insurance',  128.00, '2025-03-25'),
(1, 'patient',     32.00, '2025-03-25'),
(2, 'insurance',  184.00, '2025-06-01'),
(2, 'patient',     46.00, '2025-06-01'),
(3, 'patient',     95.00, '2025-07-20'),
(4, 'insurance',  200.00, '2025-09-20'),
(4, 'patient',    100.00, '2025-10-01'),
(5, 'insurance', 2000.00, '2025-11-30'),
(5, 'patient',    500.00, '2025-12-15'),
(6, 'insurance',  350.00, '2025-12-15'),
(6, 'patient',    150.00, '2026-01-10');

CREATE TABLE InsuranceClaim (
  id                    INT           NOT NULL AUTO_INCREMENT,
  invoice_id            INT           NOT NULL,
  insurance_provider_id INT           NOT NULL,
  subscriber_id         VARCHAR(50),
  treatment_code        VARCHAR(10),
  treatment_date        DATE,
  amount_claimed        DECIMAL(10,2),
  amount_billed         DECIMAL(10,2),
  amount_paid           DECIMAL(10,2),
  claim_status          ENUM('submitted','approved','denied','partial') DEFAULT 'submitted',
  PRIMARY KEY (id),
  FOREIGN KEY (invoice_id)            REFERENCES Invoice(id),
  FOREIGN KEY (insurance_provider_id) REFERENCES InsuranceProvider(id)
);

INSERT INTO InsuranceClaim (invoice_id, insurance_provider_id, subscriber_id, treatment_code, treatment_date, amount_claimed, amount_billed, amount_paid, claim_status) VALUES
(1, 1, 'DD-10001', 'D1110', '2025-03-10', 128.00,  160.00,  128.00, 'approved'),
(2, 2, 'CG-20002', 'D2140', '2025-05-15', 184.00,  230.00,  184.00, 'approved'),
(4, 4, 'ML-40004', 'D0210', '2025-09-05', 200.00,  415.00,  200.00, 'partial'),
(5, 1, 'DD-10005', 'D8080', '2025-11-12',2000.00, 4500.00, 2000.00, 'approved'),
(6, 5, 'GD-50006', 'D3310', '2025-12-01', 350.00,  935.00,  350.00, 'approved');

CREATE TABLE Expense (
  id          INT           NOT NULL AUTO_INCREMENT,
  type        ENUM('lease','supplies','operating') NOT NULL,
  amount      DECIMAL(10,2) NOT NULL,
  date        DATE          NOT NULL,
  description VARCHAR(255),
  PRIMARY KEY (id)
);

INSERT INTO Expense (type, amount, date, description) VALUES
('lease',     5500.00, '2025-01-01', 'Monthly office lease - January'),
('lease',     5500.00, '2025-02-01', 'Monthly office lease - February'),
('supplies',  1200.00, '2025-02-10', 'Dental supplies order'),
('operating',  850.00, '2025-02-15', 'Utilities and internet'),
('lease',     5500.00, '2025-03-01', 'Monthly office lease - March'),
('supplies',   980.00, '2025-03-22', 'Sterilization equipment'),
('operating', 1100.00, '2025-04-05', 'Software subscriptions and maintenance'),
('supplies',  2200.00, '2025-06-14', 'Orthodontic materials'),
('operating',  750.00, '2025-08-20', 'Office cleaning and maintenance'),
('supplies',  1500.00, '2025-10-05', 'X-ray equipment supplies');

-- Loan table (new — not in HW1 schema, added for HW2 query 1)
CREATE TABLE Loan (
  id               INT            NOT NULL AUTO_INCREMENT,
  description      VARCHAR(255)   NOT NULL,
  principal_amount DECIMAL(12,2)  NOT NULL,
  interest_rate    DECIMAL(5,2)   NOT NULL,  -- annual %
  start_date       DATE           NOT NULL,
  term_months      INT            NOT NULL,
  PRIMARY KEY (id)
);

INSERT INTO Loan (description, principal_amount, interest_rate, start_date, term_months) VALUES
('Practice equipment and renovation loan', 300000.00, 4.50, '2023-01-01', 120);

CREATE TABLE LoanPayment (
  id             INT           NOT NULL AUTO_INCREMENT,
  loan_id        INT           NOT NULL,
  payment_date   DATE          NOT NULL,
  amount         DECIMAL(10,2) NOT NULL,
  principal_paid DECIMAL(10,2) NOT NULL,
  interest_paid  DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (id),
  FOREIGN KEY (loan_id) REFERENCES Loan(id)
);

-- 25 monthly payments: Feb 2023 through Feb 2025
-- $300k at 4.5% / 120 months => ~$3,109.14/mo
INSERT INTO LoanPayment (loan_id, payment_date, amount, principal_paid, interest_paid) VALUES
(1, '2023-02-01', 3109.14, 1984.14, 1125.00),
(1, '2023-03-01', 3109.14, 1991.57, 1117.57),
(1, '2023-04-01', 3109.14, 1999.04, 1110.10),
(1, '2023-05-01', 3109.14, 2006.54, 1102.60),
(1, '2023-06-01', 3109.14, 2014.08, 1095.06),
(1, '2023-07-01', 3109.14, 2021.66, 1087.48),
(1, '2023-08-01', 3109.14, 2029.27, 1079.87),
(1, '2023-09-01', 3109.14, 2036.92, 1072.22),
(1, '2023-10-01', 3109.14, 2044.61, 1064.53),
(1, '2023-11-01', 3109.14, 2052.33, 1056.81),
(1, '2023-12-01', 3109.14, 2060.09, 1049.05),
(1, '2024-01-01', 3109.14, 2067.89, 1041.25),
(1, '2024-02-01', 3109.14, 2075.73, 1033.41),
(1, '2024-03-01', 3109.14, 2083.61, 1025.53),
(1, '2024-04-01', 3109.14, 2091.52, 1017.62),
(1, '2024-05-01', 3109.14, 2099.47, 1009.67),
(1, '2024-06-01', 3109.14, 2107.46, 1001.68),
(1, '2024-07-01', 3109.14, 2115.49,  993.65),
(1, '2024-08-01', 3109.14, 2123.56,  985.58),
(1, '2024-09-01', 3109.14, 2131.67,  977.47),
(1, '2024-10-01', 3109.14, 2139.81,  969.33),
(1, '2024-11-01', 3109.14, 2148.00,  961.14),
(1, '2024-12-01', 3109.14, 2156.22,  952.92),
(1, '2025-01-01', 3109.14, 2164.49,  944.65),
(1, '2025-02-01', 3109.14, 2172.79,  936.35);
