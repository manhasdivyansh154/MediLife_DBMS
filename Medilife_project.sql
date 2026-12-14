/*create database Medilife;*/
 DROP DATABASE IF EXISTS medilife;
CREATE DATABASE medilife;
USE medilife;
 
CREATE TABLE HOSPITAL (
  Hospital_ID    INT AUTO_INCREMENT PRIMARY KEY,
  Hospital_Name  VARCHAR(100) NOT NULL,
  Address        VARCHAR(200),
  Contact_Number VARCHAR(15),
  Hospital_Type  VARCHAR(10) NOT NULL,
  CHECK (Hospital_Type IN ('Hospital','Clinic'))
);
 
CREATE TABLE DOCTOR (
  Doctor_ID      INT AUTO_INCREMENT PRIMARY KEY,
  Doctor_Name    VARCHAR(100) NOT NULL,
  Specialization VARCHAR(60) NOT NULL,
  License_Number VARCHAR(30) NOT NULL UNIQUE,
  Contact_Number VARCHAR(15),
  Email          VARCHAR(100) UNIQUE,
  Hospital_ID    INT NOT NULL,
  FOREIGN KEY (Hospital_ID) REFERENCES HOSPITAL(Hospital_ID)
    ON UPDATE CASCADE ON DELETE RESTRICT
);
 
CREATE TABLE PATIENT (
  Patient_ID    INT AUTO_INCREMENT PRIMARY KEY,
  First_Name    VARCHAR(50) NOT NULL,
  Last_Name     VARCHAR(50) NOT NULL,
  Date_of_Birth DATE NOT NULL,
  Gender        VARCHAR(10),
  Blood_Group   VARCHAR(3),
  Email         VARCHAR(100) NOT NULL UNIQUE,
  Street        VARCHAR(100),
  City          VARCHAR(50),
  State         VARCHAR(50),
  Pin_Code      CHAR(6),
  CHECK (Gender IN ('Male','Female','Other')),
  CHECK (Blood_Group IN ('A+','A-','B+','B-','AB+','AB-','O+','O-'))
);
 
CREATE TABLE PATIENT_CONTACT (
  Patient_ID     INT NOT NULL,
  Contact_Number VARCHAR(15) NOT NULL,
  PRIMARY KEY (Patient_ID, Contact_Number),
  FOREIGN KEY (Patient_ID) REFERENCES PATIENT(Patient_ID) ON DELETE CASCADE
);
 
CREATE TABLE MEDICAL_RECORD (
  Record_ID    INT AUTO_INCREMENT PRIMARY KEY,
  Patient_ID   INT NOT NULL UNIQUE,
  Date_Created DATE NOT NULL DEFAULT (CURRENT_DATE),
  Record_Type  VARCHAR(15) NOT NULL DEFAULT 'General',
  FOREIGN KEY (Patient_ID) REFERENCES PATIENT(Patient_ID) ON DELETE CASCADE,
  CHECK (Record_Type IN ('General','Chronic','Emergency'))
);
 
CREATE TABLE HEALTH_QR_CODE (
  Patient_ID     INT NOT NULL,
  QR_Code_ID     INT NOT NULL,
  Generated_Date DATE NOT NULL,
  Expiry_Date    DATE NOT NULL,
  QR_Status      VARCHAR(10) NOT NULL DEFAULT 'Active',
  PRIMARY KEY (Patient_ID, QR_Code_ID),
  UNIQUE (Patient_ID),
  FOREIGN KEY (Patient_ID) REFERENCES PATIENT(Patient_ID) ON DELETE CASCADE,
  CHECK (QR_Status IN ('Active','Expired')),
  CHECK (Expiry_Date > Generated_Date)
);
 
CREATE TABLE ALLERGY (
  Patient_ID   INT NOT NULL,
  Allergy_ID   INT NOT NULL,
  Allergy_Name VARCHAR(80) NOT NULL,
  Severity     VARCHAR(10) NOT NULL,
  Notes        VARCHAR(255),
  PRIMARY KEY (Patient_ID, Allergy_ID),
  FOREIGN KEY (Patient_ID) REFERENCES PATIENT(Patient_ID) ON DELETE CASCADE,
  CHECK (Severity IN ('Mild','Moderate','Severe'))
);
 
CREATE TABLE APPOINTMENT (
  Appointment_ID   INT AUTO_INCREMENT PRIMARY KEY,
  Patient_ID       INT NOT NULL,
  Doctor_ID        INT NOT NULL,
  Appointment_Date DATE NOT NULL,
  Time_Slot        TIME NOT NULL,
  Status           VARCHAR(10) NOT NULL DEFAULT 'Scheduled',
  Reason_For_Visit VARCHAR(200),
  UNIQUE (Doctor_ID, Appointment_Date, Time_Slot),
  FOREIGN KEY (Patient_ID) REFERENCES PATIENT(Patient_ID) ON DELETE CASCADE,
  FOREIGN KEY (Doctor_ID) REFERENCES DOCTOR(Doctor_ID) ON DELETE RESTRICT,
  CHECK (Status IN ('Scheduled','Completed','Cancelled'))
);
 
CREATE TABLE REPORT (
  Report_ID   INT AUTO_INCREMENT PRIMARY KEY,
  Record_ID   INT NOT NULL,
  Doctor_ID   INT NOT NULL,
  Report_Type VARCHAR(12) NOT NULL,
  Date_Issued DATE NOT NULL,
  File_URL    VARCHAR(255),
  Findings    TEXT,
  FOREIGN KEY (Record_ID) REFERENCES MEDICAL_RECORD(Record_ID) ON DELETE CASCADE,
  FOREIGN KEY (Doctor_ID) REFERENCES DOCTOR(Doctor_ID) ON DELETE RESTRICT,
  CHECK (Report_Type IN ('Lab','Pathology','Radiology'))
);
 
CREATE TABLE IMAGING_SCAN (
  Scan_ID            INT AUTO_INCREMENT PRIMARY KEY,
  Record_ID          INT NOT NULL,
  Scan_Type          VARCHAR(12) NOT NULL,
  Body_Part_Examined VARCHAR(50),
  Date_Taken         DATE NOT NULL,
  Image_File_URL     VARCHAR(255) NOT NULL,
  FOREIGN KEY (Record_ID) REFERENCES MEDICAL_RECORD(Record_ID) ON DELETE CASCADE,
  CHECK (Scan_Type IN ('X-Ray','MRI','CT','Ultrasound')),
  CHECK (LOWER(Image_File_URL) LIKE '%.dcm' OR LOWER(Image_File_URL) LIKE '%.jpg'
      OR LOWER(Image_File_URL) LIKE '%.jpeg' OR LOWER(Image_File_URL) LIKE '%.png')
);
 
CREATE TABLE PRESCRIPTION (
  Prescription_ID INT AUTO_INCREMENT PRIMARY KEY,
  Doctor_ID       INT NOT NULL,
  Record_ID       INT NOT NULL,
  Date_Issued     DATE NOT NULL,
  Notes           VARCHAR(255),
  FOREIGN KEY (Doctor_ID) REFERENCES DOCTOR(Doctor_ID) ON DELETE RESTRICT,
  FOREIGN KEY (Record_ID) REFERENCES MEDICAL_RECORD(Record_ID) ON DELETE CASCADE
);
 
CREATE TABLE MEDICATION (
  Medication_ID   INT AUTO_INCREMENT PRIMARY KEY,
  Medicine_Name   VARCHAR(100) NOT NULL,
  Manufacturer    VARCHAR(100),
  Medication_Type VARCHAR(12) NOT NULL,
  CHECK (Medication_Type IN ('Tablet','Syrup','Injection'))
);
 
CREATE TABLE PRESCRIPTION_MEDICATION (
  Prescription_ID INT NOT NULL,
  Medication_ID   INT NOT NULL,
  Dosage          VARCHAR(50) NOT NULL,
  Frequency       VARCHAR(50) NOT NULL,
  Duration_Days   INT NOT NULL,
  PRIMARY KEY (Prescription_ID, Medication_ID),
  FOREIGN KEY (Prescription_ID) REFERENCES PRESCRIPTION(Prescription_ID) ON DELETE CASCADE,
  FOREIGN KEY (Medication_ID) REFERENCES MEDICATION(Medication_ID) ON DELETE RESTRICT,
  CHECK (Duration_Days > 0)
);
 
CREATE TABLE ACCESS_LOG (
  Doctor_ID        INT NOT NULL,
  Patient_ID       INT NOT NULL,
  Log_ID           INT NOT NULL,
  Access_Date_Time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  Action_Type      VARCHAR(5) NOT NULL,
  PRIMARY KEY (Doctor_ID, Patient_ID, Log_ID),
  FOREIGN KEY (Doctor_ID) REFERENCES DOCTOR(Doctor_ID) ON DELETE RESTRICT,
  FOREIGN KEY (Patient_ID) REFERENCES PATIENT(Patient_ID) ON DELETE CASCADE,
  CHECK (Action_Type IN ('View','Add','Edit'))
);

-- ============================================================
-- APPENDIX A.2: SAMPLE DATA
-- ============================================================

USE medilife;
INSERT INTO HOSPITAL (Hospital_Name, Address, Contact_Number, Hospital_Type) VALUES
 ('City Care Hospital','12 Mall Road, Chandigarh','0172-4001122','Hospital'),
 ('Green Valley Clinic','45 Sector 17, Chandigarh','0172-4003344','Clinic');
 
INSERT INTO DOCTOR (Doctor_Name, Specialization, License_Number, Contact_Number, Email, Hospital_ID) VALUES
 ('Dr. Ananya Sharma','Cardiology','PMC-10021','9876500011','ananya.sharma@citycare.in',1),
 ('Dr. Rohit Verma','General Medicine','PMC-10022','9876500012','rohit.verma@citycare.in',1),
 ('Dr. Meera Kapoor','Dermatology','PMC-10023','9876500013','meera.kapoor@greenvalley.in',2);
 
INSERT INTO PATIENT (First_Name, Last_Name, Date_of_Birth, Gender, Blood_Group, Email, Street, City, State, Pin_Code) VALUES
 ('Aarav','Singh','1998-04-12','Male','B+','aarav.singh@mail.com','Sector 22','Chandigarh','Punjab','160022'),
 ('Simran','Kaur','2001-09-30','Female','O+','simran.kaur@mail.com','Phase 7','Mohali','Punjab','160062'),
 ('Karan','Mehta','1985-01-18','Male','A-','karan.mehta@mail.com','Sector 15','Panchkula','Haryana','134113'),
 ('Neha','Gupta','1992-07-05','Female','AB+','neha.gupta@mail.com','Sector 9','Chandigarh','Punjab','160009');
 
INSERT INTO PATIENT_CONTACT VALUES (1,'9810000001'),(1,'9810000011'),(2,'9810000002'),(3,'9810000003'),(4,'9810000004');
 
INSERT INTO MEDICAL_RECORD (Patient_ID, Date_Created, Record_Type) VALUES
 (1,'2025-01-10','General'),(2,'2025-03-15','General'),(3,'2024-06-20','Chronic'),(4,'2024-02-01','General');
 
-- QR codes: patients 1 and 2 valid, patient 3 is Active but past its expiry date, patient 4 already Expired
INSERT INTO HEALTH_QR_CODE VALUES
 (1,1,'2025-01-10', DATE_ADD(CURDATE(), INTERVAL 200 DAY),'Active'),
 (2,1,'2025-03-15', DATE_ADD(CURDATE(), INTERVAL 300 DAY),'Active'),
 (3,1,'2024-06-20', DATE_SUB(CURDATE(), INTERVAL 40 DAY),'Active'),
 (4,1,'2024-02-01', DATE_SUB(CURDATE(), INTERVAL 100 DAY),'Expired');
 
INSERT INTO ALLERGY VALUES (1,1,'Penicillin','Severe','Causes rash'),(3,1,'Dust','Mild',NULL);
 
INSERT INTO APPOINTMENT (Patient_ID, Doctor_ID, Appointment_Date, Time_Slot, Status, Reason_For_Visit) VALUES
 (1,1,DATE_ADD(CURDATE(), INTERVAL 2 DAY),'10:00:00','Scheduled','Chest pain check'),
 (2,1,DATE_ADD(CURDATE(), INTERVAL 2 DAY),'10:30:00','Scheduled','Routine ECG'),
 (3,2,DATE_ADD(CURDATE(), INTERVAL 3 DAY),'11:00:00','Scheduled','Fever'),
 (4,2,DATE_SUB(CURDATE(), INTERVAL 5 DAY),'09:30:00','Completed','Cold and cough'),
 (1,3,DATE_SUB(CURDATE(), INTERVAL 10 DAY),'15:00:00','Cancelled','Skin allergy'),
 (2,2,DATE_ADD(CURDATE(), INTERVAL 5 DAY),'12:00:00','Scheduled','Blood pressure follow-up');
 
INSERT INTO REPORT (Record_ID, Doctor_ID, Report_Type, Date_Issued, File_URL, Findings) VALUES
 (1,1,'Lab',DATE_SUB(CURDATE(), INTERVAL 30 DAY),'files/aarav_cbc.pdf','Normal blood count'),
 (3,2,'Radiology',DATE_SUB(CURDATE(), INTERVAL 20 DAY),'files/karan_chest.pdf','Mild congestion');
 
INSERT INTO IMAGING_SCAN (Record_ID, Scan_Type, Body_Part_Examined, Date_Taken, Image_File_URL) VALUES
 (3,'X-Ray','Chest',DATE_SUB(CURDATE(), INTERVAL 20 DAY),'scans/karan_chest.png');
 
INSERT INTO MEDICATION (Medicine_Name, Manufacturer, Medication_Type) VALUES
 ('Paracetamol 500','Cipla','Tablet'),('Amoxicillin 250','Sun Pharma','Syrup'),('Cetirizine 10','Dr. Reddys','Tablet');
 
INSERT INTO PRESCRIPTION (Doctor_ID, Record_ID, Date_Issued, Notes) VALUES
 (2,4,DATE_SUB(CURDATE(), INTERVAL 5 DAY),'Rest and fluids'),
 (1,1,DATE_SUB(CURDATE(), INTERVAL 30 DAY),'Review after the course');
INSERT INTO PRESCRIPTION_MEDICATION VALUES
 (1,1,'500 mg','Twice a day',5),(1,3,'10 mg','Once at night',7),(2,1,'500 mg','Three times a day',3);
 
INSERT INTO ACCESS_LOG VALUES
 (1,1,1,DATE_SUB(NOW(), INTERVAL 3 DAY),'View'),
 (1,1,2,DATE_SUB(NOW(), INTERVAL 1 DAY),'Add');

-- ============================================================
-- PHASE 4: CREATE ALL 8 STORED PROGRAMS
-- ============================================================

DELIMITER $$
CREATE PROCEDURE sp_expire_old_qr_codes(
    OUT p_expired_count    INT,
    OUT p_expired_patients VARCHAR(200))
BEGIN
    DECLARE v_patient_id INT;
    DECLARE v_qr_id      INT;
    DECLARE v_done       BOOLEAN DEFAULT FALSE;
 
    DECLARE cur_old_qr CURSOR FOR
        SELECT Patient_ID, QR_Code_ID
        FROM HEALTH_QR_CODE
        WHERE QR_Status = 'Active' AND Expiry_Date < CURDATE();
 
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_expired_count = -1;
        SET p_expired_patients = 'Error: no QR code was changed';
    END;
 
    SET p_expired_count = 0;
    SET p_expired_patients = '';
 
    START TRANSACTION;
    OPEN cur_old_qr;
    read_loop: LOOP
        FETCH cur_old_qr INTO v_patient_id, v_qr_id;
        IF v_done THEN
            LEAVE read_loop;
        END IF;
 
        UPDATE HEALTH_QR_CODE
        SET QR_Status = 'Expired'
        WHERE Patient_ID = v_patient_id AND QR_Code_ID = v_qr_id;
 
        SET p_expired_count = p_expired_count + 1;
        SET p_expired_patients = CONCAT_WS(',', NULLIF(p_expired_patients, ''), v_patient_id);
    END LOOP;
    CLOSE cur_old_qr;
    COMMIT;
END$$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE sp_doctor_workload_report(IN p_from DATE, IN p_to DATE)
BEGIN
    DECLARE v_doctor_id   INT;
    DECLARE v_doctor_name VARCHAR(100);
    DECLARE v_hospital    VARCHAR(100);
    DECLARE v_scheduled   INT;
    DECLARE v_completed   INT;
    DECLARE v_cancelled   INT;
    DECLARE v_done        BOOLEAN DEFAULT FALSE;
    DECLARE v_error_text  VARCHAR(200);
 
    DECLARE cur_doctors CURSOR FOR
        SELECT D.Doctor_ID, D.Doctor_Name, H.Hospital_Name
        FROM DOCTOR D JOIN HOSPITAL H ON H.Hospital_ID = D.Hospital_ID
        ORDER BY D.Doctor_ID;
 
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_error_text = MESSAGE_TEXT;
        SELECT CONCAT('Report not generated: ', v_error_text) AS Message;
    END;
 
    IF p_from IS NULL OR p_to IS NULL OR p_from > p_to THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid date range: From date must not be after To date';
    END IF;
 
    DROP TEMPORARY TABLE IF EXISTS tmp_workload;
    CREATE TEMPORARY TABLE tmp_workload (
        Doctor_ID INT, Doctor_Name VARCHAR(100), Hospital VARCHAR(100),
        Scheduled INT, Completed INT, Cancelled INT, Total INT
    );
 
    OPEN cur_doctors;
    doctor_loop: LOOP
        FETCH cur_doctors INTO v_doctor_id, v_doctor_name, v_hospital;
        IF v_done THEN
            LEAVE doctor_loop;
        END IF;
 
        SELECT COUNT(*) INTO v_scheduled FROM APPOINTMENT
         WHERE Doctor_ID = v_doctor_id AND Status = 'Scheduled'
           AND Appointment_Date BETWEEN p_from AND p_to;
        SELECT COUNT(*) INTO v_completed FROM APPOINTMENT
         WHERE Doctor_ID = v_doctor_id AND Status = 'Completed'
           AND Appointment_Date BETWEEN p_from AND p_to;
        SELECT COUNT(*) INTO v_cancelled FROM APPOINTMENT
         WHERE Doctor_ID = v_doctor_id AND Status = 'Cancelled'
           AND Appointment_Date BETWEEN p_from AND p_to;
 
        INSERT INTO tmp_workload
        VALUES (v_doctor_id, v_doctor_name, v_hospital, v_scheduled, v_completed,
                v_cancelled, v_scheduled + v_completed + v_cancelled);
    END LOOP;
    CLOSE cur_doctors;
 
    SELECT * FROM tmp_workload ORDER BY Total DESC, Doctor_ID;
    DROP TEMPORARY TABLE tmp_workload;
END$$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE sp_register_patient(
    IN  p_first   VARCHAR(50),  IN p_last   VARCHAR(50),
    IN  p_dob     DATE,         IN p_gender VARCHAR(10),
    IN  p_blood   VARCHAR(3),   IN p_email  VARCHAR(100),
    IN  p_phone   VARCHAR(15),  IN p_street VARCHAR(100),
    IN  p_city    VARCHAR(50),  IN p_state  VARCHAR(50),
    IN  p_pin     CHAR(6),
    OUT p_patient_id INT,
    OUT p_message    VARCHAR(150))
BEGIN
    DECLARE v_err VARCHAR(150);
 
    DECLARE EXIT HANDLER FOR 1062
    BEGIN
        ROLLBACK;
        SET p_patient_id = NULL;
        SET p_message = 'Registration failed: this email is already registered';
    END;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        ROLLBACK;
        SET p_patient_id = NULL;
        SET p_message = CONCAT('Registration failed: ', v_err);
    END;
 
    START TRANSACTION;
 
    IF p_dob > CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Date of birth cannot be in the future';
    END IF;
 
    INSERT INTO PATIENT (First_Name, Last_Name, Date_of_Birth, Gender, Blood_Group,
                         Email, Street, City, State, Pin_Code)
    VALUES (p_first, p_last, p_dob, p_gender, p_blood, p_email,
            p_street, p_city, p_state, p_pin);
    SET p_patient_id = LAST_INSERT_ID();
 
    INSERT INTO PATIENT_CONTACT (Patient_ID, Contact_Number) VALUES (p_patient_id, p_phone);
 
    INSERT INTO MEDICAL_RECORD (Patient_ID) VALUES (p_patient_id);
 
    INSERT INTO HEALTH_QR_CODE (Patient_ID, QR_Code_ID, Generated_Date, Expiry_Date, QR_Status)
    VALUES (p_patient_id, 1, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 1 YEAR), 'Active');
 
    COMMIT;
    SET p_message = 'Patient registered successfully with record and QR code';
END$$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE sp_scan_qr_access(
    IN  p_doctor_id  INT,
    IN  p_patient_id INT,
    IN  p_action     VARCHAR(5),
    OUT p_log_id     INT,
    OUT p_message    VARCHAR(150))
BEGIN
    DECLARE v_doctor_count  INT DEFAULT 0;
    DECLARE v_valid_qr      INT DEFAULT 0;
    DECLARE v_patient_name  VARCHAR(50);
    DECLARE v_err           VARCHAR(150);
 
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        ROLLBACK;
        SET p_log_id = NULL;
        SET p_message = CONCAT('Access failed: ', v_err);
    END;
 
    SET p_log_id = NULL;
 
    SELECT COUNT(*) INTO v_doctor_count FROM DOCTOR WHERE Doctor_ID = p_doctor_id;
    SELECT COUNT(*), MAX(P.First_Name) INTO v_valid_qr, v_patient_name
      FROM PATIENT P
      JOIN HEALTH_QR_CODE Q ON Q.Patient_ID = P.Patient_ID
     WHERE P.Patient_ID = p_patient_id
       AND Q.QR_Status = 'Active' AND Q.Expiry_Date >= CURDATE();
 
    IF v_doctor_count = 0 THEN
        SET p_message = 'Access denied: doctor not found';
    ELSEIF v_valid_qr = 0 THEN
        SET p_message = 'Access denied: QR code is missing, expired or patient not found';
    ELSE
        START TRANSACTION;
        SELECT COALESCE(MAX(Log_ID), 0) + 1 INTO p_log_id
          FROM ACCESS_LOG
         WHERE Doctor_ID = p_doctor_id AND Patient_ID = p_patient_id;
 
        INSERT INTO ACCESS_LOG (Doctor_ID, Patient_ID, Log_ID, Action_Type)
        VALUES (p_doctor_id, p_patient_id, p_log_id, p_action);
        COMMIT;
 
        SET p_message = CONCAT('Access granted to the record of ', v_patient_name);
    END IF;
END$$
DELIMITER ;

DELIMITER $$
CREATE FUNCTION fn_patient_age(p_patient_id INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_dob DATE;
 
    DECLARE EXIT HANDLER FOR NOT FOUND RETURN -1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN NULL;
 
    IF p_patient_id IS NULL THEN
        RETURN -1;
    END IF;
 
    SELECT Date_of_Birth INTO v_dob FROM PATIENT WHERE Patient_ID = p_patient_id;
    RETURN TIMESTAMPDIFF(YEAR, v_dob, CURDATE());
END$$
DELIMITER ;

DELIMITER $$
CREATE FUNCTION fn_prescription_valid_until(p_prescription_id INT)
RETURNS DATE
READS SQL DATA
BEGIN
    DECLARE v_issued DATE;
    DECLARE v_days   INT;
 
    DECLARE EXIT HANDLER FOR NOT FOUND RETURN NULL;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN NULL;
 
    SELECT Date_Issued INTO v_issued
      FROM PRESCRIPTION WHERE Prescription_ID = p_prescription_id;
 
    SELECT MAX(Duration_Days) INTO v_days
      FROM PRESCRIPTION_MEDICATION WHERE Prescription_ID = p_prescription_id;
 
    IF v_days IS NULL THEN
        RETURN NULL;
    END IF;
    RETURN DATE_ADD(v_issued, INTERVAL v_days DAY);
END$$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_access_log_before_insert
BEFORE INSERT ON ACCESS_LOG
FOR EACH ROW
BEGIN
    DECLARE v_valid_qr INT DEFAULT 0;
 
    SELECT COUNT(*) INTO v_valid_qr
      FROM HEALTH_QR_CODE
     WHERE Patient_ID = NEW.Patient_ID
       AND QR_Status = 'Active'
       AND Expiry_Date >= CURDATE();
 
    IF v_valid_qr = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Access denied: patient has no active and unexpired QR code';
    END IF;
END$$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_appointment_before_update
BEFORE UPDATE ON APPOINTMENT
FOR EACH ROW
BEGIN
    IF NEW.Patient_ID <> OLD.Patient_ID OR NEW.Doctor_ID <> OLD.Doctor_ID THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Patient and doctor of an appointment cannot be changed';
    END IF;
 
    IF OLD.Status IN ('Completed', 'Cancelled') AND NEW.Status = 'Scheduled' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A completed or cancelled appointment cannot be scheduled again';
    END IF;
 
    IF NEW.Status = 'Scheduled' AND NEW.Appointment_Date <> OLD.Appointment_Date
       AND NEW.Appointment_Date < CURDATE() THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'An appointment cannot be moved to a past date';
    END IF;
END$$
DELIMITER ;

-- ============================================================
-- EXECUTION: SUCCESS-PATH TESTS
-- Run these after all definitions have been created.
-- ============================================================

-- Cursor 1: expire old QR codes (patient 3 should be updated)
SELECT Patient_ID, QR_Code_ID, Expiry_Date, QR_Status
FROM HEALTH_QR_CODE
ORDER BY Patient_ID;

CALL sp_expire_old_qr_codes(@cnt, @ids);
SELECT @cnt AS Expired_Count, @ids AS Patient_IDs;

SELECT Patient_ID, QR_Code_ID, Expiry_Date, QR_Status
FROM HEALTH_QR_CODE
ORDER BY Patient_ID;

-- Cursor 2: doctor workload for the last 30 days through next 30 days
CALL sp_doctor_workload_report(
    DATE_SUB(CURDATE(), INTERVAL 30 DAY),
    DATE_ADD(CURDATE(), INTERVAL 30 DAY)
);

-- Stored procedure 1: register a new patient
CALL sp_register_patient(
    'Riya', 'Malhotra', '2000-11-23', 'Female', 'O-',
    'riya.malhotra@mail.com', '9810000005', 'Sector 35',
    'Chandigarh', 'Punjab', '160035', @new_id, @msg
);
SELECT @new_id AS Patient_ID, @msg AS Message;

SELECT P.Patient_ID, P.First_Name, C.Contact_Number, M.Record_ID,
       Q.QR_Status, Q.Expiry_Date
FROM PATIENT P
JOIN PATIENT_CONTACT C ON C.Patient_ID = P.Patient_ID
JOIN MEDICAL_RECORD M ON M.Patient_ID = P.Patient_ID
JOIN HEALTH_QR_CODE Q ON Q.Patient_ID = P.Patient_ID
WHERE P.Email = 'riya.malhotra@mail.com';

-- Stored procedure 2: valid QR scan by doctor 2 for patient 2
CALL sp_scan_qr_access(2, 2, 'View', @log, @msg);
SELECT @log AS Log_ID, @msg AS Message;
-- Function 1: patient age
SELECT fn_patient_age(1) AS Age_Of_Patient_1;
SELECT Patient_ID, First_Name, Date_of_Birth,
       fn_patient_age(Patient_ID) AS Age
FROM PATIENT;
SELECT fn_patient_age(999) AS Unknown_Patient;
-- Function 2: prescription valid-until date
SELECT Prescription_ID, Date_Issued,
       fn_prescription_valid_until(Prescription_ID) AS Valid_Until
FROM PRESCRIPTION;
SELECT fn_prescription_valid_until(99) AS Unknown_Prescription;
-- Trigger 1: valid access-log insert (patient 1 has an active QR)
INSERT INTO ACCESS_LOG (Doctor_ID, Patient_ID, Log_ID, Action_Type)
VALUES (3, 1, 1, 'View');
SELECT Doctor_ID, Patient_ID, Log_ID, Action_Type
FROM ACCESS_LOG
WHERE Doctor_ID = 3;
-- Trigger 2: valid appointment update (Scheduled -> Completed)
SELECT Appointment_ID, Patient_ID, Doctor_ID, Appointment_Date, Status
FROM APPOINTMENT
WHERE Appointment_ID IN (1, 3, 4);
UPDATE APPOINTMENT
SET Status = 'Completed'
WHERE Appointment_ID = 1;
SELECT Appointment_ID, Status
FROM APPOINTMENT
WHERE Appointment_ID = 1;
-- ============================================================
-- NEGATIVE TESTS: RUN ONE AT A TIME.
-- Each statement below is EXPECTED to raise an error.
-- Do not uncomment/run all together if your SQL client stops on errors.
-- ============================================================
-- Duplicate patient email handler:
-- CALL sp_register_patient(
--   'Riya', 'Malhotra', '2000-11-23', 'Female', 'O-',
--   'riya.malhotra@mail.com', '9810000005', 'Sector 35',
--   'Chandigarh', 'Punjab', '160035', @new_id, @msg
-- );
-- SELECT @new_id AS Patient_ID, @msg AS Message;
-- Future DOB handler:
-- CALL sp_register_patient(
--   'Tina', 'Das', '2035-01-01', 'Female', 'A+',
--   'tina.das@mail.com', '9810000006', 'Sector 10',
--   'Chandigarh', 'Punjab', '160010', @new_id, @msg
-- );
-- SELECT @new_id AS Patient_ID, @msg AS Message;
-- Invalid QR scan (patient 3's QR is expired after Cursor 1):
-- CALL sp_scan_qr_access(2, 3, 'View', @log, @msg);
-- SELECT @log AS Log_ID, @msg AS Message;
-- Unknown doctor:
-- CALL sp_scan_qr_access(99, 2, 'View', @log, @msg);
-- SELECT @log AS Log_ID, @msg AS Message;
-- Invalid date range for Cursor 2:
-- CALL sp_doctor_workload_report(
-- CURDATE(), DATE_SUB(CURDATE(), INTERVAL 7 DAY)
-- );
-- Trigger 1 must reject this because patient 4's QR is expired:
-- INSERT INTO ACCESS_LOG (Doctor_ID, Patient_ID, Log_ID, Action_Type)
-- VALUES (3, 4, 1, 'View');
-- Trigger 2 must reject reopening a completed appointment:
-- UPDATE APPOINTMENT SET Status = 'Scheduled' WHERE Appointment_ID = 4;
-- Trigger 2 must reject changing an appointment's doctor:
-- UPDATE APPOINTMENT SET Doctor_ID = 3 WHERE Appointment_ID = 1;
-- Trigger 2 must reject moving a scheduled appointment into the past:
-- UPDATE APPOINTMENT
-- SET Appointment_Date = DATE_SUB(CURDATE(), INTERVAL 2 DAY)
-- WHERE Appointment_ID = 3;
-- Final table row counts for a quick data-load check
SELECT 'HOSPITAL' AS Table_Name, COUNT(*) AS Row_Count FROM HOSPITAL
UNION ALL SELECT 'DOCTOR', COUNT(*) FROM DOCTOR
UNION ALL SELECT 'PATIENT', COUNT(*) FROM PATIENT
UNION ALL SELECT 'PATIENT_CONTACT', COUNT(*) FROM PATIENT_CONTACT
UNION ALL SELECT 'MEDICAL_RECORD', COUNT(*) FROM MEDICAL_RECORD
UNION ALL SELECT 'HEALTH_QR_CODE', COUNT(*) FROM HEALTH_QR_CODE
UNION ALL SELECT 'ALLERGY', COUNT(*) FROM ALLERGY
UNION ALL SELECT 'APPOINTMENT', COUNT(*) FROM APPOINTMENT
UNION ALL SELECT 'REPORT', COUNT(*) FROM REPORT
UNION ALL SELECT 'IMAGING_SCAN', COUNT(*) FROM IMAGING_SCAN
UNION ALL SELECT 'PRESCRIPTION', COUNT(*) FROM PRESCRIPTION
UNION ALL SELECT 'MEDICATION', COUNT(*) FROM MEDICATION
UNION ALL SELECT 'PRESCRIPTION_MEDICATION', COUNT(*) FROM PRESCRIPTION_MEDICATION
UNION ALL SELECT 'ACCESS_LOG', COUNT(*) FROM ACCESS_LOG;