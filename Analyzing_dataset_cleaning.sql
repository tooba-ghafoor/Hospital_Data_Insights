
-- ANALYZING DATASET FOR CLEANING

-- ************* Hospitals table ****************
SELECT * FROM hospitals;

-- 1. Finding hospital id's if have any more than 1 count -duplicating
SELECT hospital_id, COUNT(*) count 
FROM hospitals
GROUP BY hospital_id
HAVING count > 1;

-- 2. Null / missing checks: 
SELECT COUNT(*) AS total_rows,
		SUM(CASE WHEN hospital_id IS NULL OR TRIM(hospital_id)='' THEN 1 ELSE 0 END) AS null_hopital_id,
		SUM(CASE WHEN name IS NULL OR TRIM(name) = '' THEN 1 ELSE 0 END) AS null_names,
		SUM(CASE WHEN address IS NULL OR TRIM(address) = '' THEN 1 ELSE 0 END) AS null_address,
		SUM(CASE WHEN phone IS NULL OR TRIM(phone) = '' THEN 1 ELSE 0 END) AS null_phone
FROM hospitals;

-- 3. Finding rows with duplicating data excluding hospital_id
SELECT name, address, phone, COUNT(*) AS duplicate_count
FROM hospitals
GROUP BY name, address, phone
HAVING duplicate_count > 1;

-- 4. Phone length check 
SELECT * FROM hospitals WHERE LENGTH(phone) < 10;

-- 5. Validating consistent Phone format
SELECT hospital_id, phone
FROM hospitals
WHERE phone NOT REGEXP '^[0-9]{3}-[0-9]{3}-[0-9]{4}$';

-- 6. Finding if Duplicate Phone no's exist
SELECT phone, COUNT(*) AS duplicate_count FROM hospitals
GROUP BY phone
HAVING duplicate_count >1;

-- 7. Finding if Duplicate hopital's name exist
SELECT name, COUNT(*) AS duplicate_count FROM hospitals
GROUP BY name
HAVING duplicate_count >1;

-- 8. Finding if Duplicate addresses found in dataset
SELECT address, COUNT(*) as hospital_count
FROM hospitals
GROUP BY address
HAVING COUNT(*) > 1;

-- ************* Doctors table ****************
SELECT * FROM doctors;

-- 1. Finding doctor id's if have any more than 1 count -duplicating
SELECT doctor_id, COUNT(*) count 
FROM doctors
GROUP BY doctor_id
HAVING count > 1;

-- 2. Null / missing checks: 
SELECT COUNT(*) AS total_rows,
		SUM(CASE WHEN doctor_id IS NULL OR TRIM(doctor_id)='' THEN 1 ELSE 0 END) AS null_doctor_id,
		SUM(CASE WHEN name IS NULL OR TRIM(name) = '' THEN 1 ELSE 0 END) AS null_names,
		SUM(CASE WHEN specialty IS NULL OR TRIM(specialty) = '' THEN 1 ELSE 0 END) AS null_specialties,
		SUM(CASE WHEN hospital_id IS NULL OR TRIM(hospital_id) = '' THEN 1 ELSE 0 END) AS null_hospital_id,
        SUM(CASE WHEN email IS NULL OR TRIM(email) = '' THEN 1 ELSE 0 END) AS null_email
FROM doctors;

-- 3. Finding rows with duplicating data excluding doctor_id
SELECT name, specialty, hospital_id, email, COUNT(*) AS duplicate_count
FROM doctors
GROUP BY name, specialty, hospital_id, email
HAVING duplicate_count > 1;

-- 4. verifying f.k.integrity -doctors table hospital_id pointing towards existing hospital_id's in hospital table
SELECT d.hospital_id
FROM doctors d
LEFT JOIN hospitals h ON d.hospital_id = h.hospital_id
WHERE h.hospital_id IS NULL;

-- Email validity check
SELECT * FROM doctors WHERE email NOT LIKE '%@%.%';

-- Check for Duplicate Emails
SELECT email, COUNT(*) AS count
FROM doctors
GROUP BY email
HAVING count > 1;

-- ************* Patients table ****************
SELECT * FROM patients;

-- 1. Finding patient id's if have any more than 1 count -duplicating
SELECT patient_id, COUNT(*) count 
FROM patients
GROUP BY patient_id
HAVING count > 1;

-- 2. Null / missing checks: 
SELECT COUNT(*) AS total_rows,
		SUM(CASE WHEN patient_id IS NULL OR TRIM(patient_id)='' THEN 1 ELSE 0 END) AS null_patient_id,
		SUM(CASE WHEN name IS NULL OR TRIM(name) = '' THEN 1 ELSE 0 END) AS null_names,
		SUM(CASE WHEN dob IS NULL OR TRIM(dob) = '' THEN 1 ELSE 0 END) AS null_dob,
		SUM(CASE WHEN address IS NULL OR TRIM(address) = '' THEN 1 ELSE 0 END) AS null_address,
        SUM(CASE WHEN phone IS NULL OR TRIM(phone) = '' THEN 1 ELSE 0 END) AS null_phone
FROM patients;

-- 3. Checking duplicate patients
SELECT name, dob, COUNT(*) AS duplicate_count
FROM patients
GROUP BY name, dob
HAVING duplicate_count > 1;

-- 4. DOB check (future date)
SELECT * FROM patients WHERE dob > CURRENT_DATE;

-- 5. Verifying dob where not in 'YYYY-MM-DD' format 
SELECT patient_id, dob 
FROM patients 
WHERE dob NOT REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$';

-- 6. Phone Numbers with Unexpected Formats 
SELECT patient_id, phone
FROM patients
WHERE phone NOT LIKE '%-%';

-- ************* Appointments table ****************
SELECT * FROM appointments;

-- 1. checking uniqueness of appointment_id
SELECT appointment_id, COUNT(*) as count
FROM appointments 
GROUP BY appointment_id 
HAVING COUNT(*) > 1;

-- 2. Null / missing checks: 
SELECT COUNT(*) AS total_rows,
		SUM(CASE WHEN appointment_id IS NULL OR TRIM(appointment_id)='' THEN 1 ELSE 0 END) AS null_appointment_id,
		SUM(CASE WHEN patient_id IS NULL OR TRIM(patient_id) = '' THEN 1 ELSE 0 END) AS null_patient_id,
		SUM(CASE WHEN doctor_id IS NULL OR TRIM(doctor_id) = '' THEN 1 ELSE 0 END) AS null_doctor_id,
		SUM(CASE WHEN appointment_date IS NULL OR TRIM(appointment_date) = '' THEN 1 ELSE 0 END) AS null_appointment_date,
        SUM(CASE WHEN reason IS NULL OR TRIM(reason) = '' THEN 1 ELSE 0 END) AS null_reason
FROM appointments;

-- 3. f.k integrity ensure- Checking which patient_id's doen not exist in their respective table patients
SELECT a.patient_id 
FROM appointments a 
LEFT JOIN patients p ON a.patient_id = p.patient_id 
WHERE p.patient_id IS NULL;

-- 4. f.k integrity ensure- Checking which doctor_id's doen not exist in their respective table doctors
SELECT a.doctor_id 
FROM appointments a 
LEFT JOIN doctors d ON a.doctor_id = d.doctor_id 
WHERE d.doctor_id IS NULL;

-- 5. Verifying appointment_date where not following 'YYYY-MM-DD' format 
SELECT appointment_id, appointment_date 
FROM appointments 
WHERE appointment_date IS NULL OR appointment_date NOT REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$';

-- 6. Checking appointments if past or future or both
SELECT *
FROM appointments 
WHERE appointment_date < CURDATE(); 

-- 7. to check consistency of values in reason column
SELECT DISTINCT reason, COUNT(*) count
FROM appointments 
GROUP BY reason;

-- ************* Departments table ****************
SELECT * FROM departments;

-- 1. checking uniqueness of department_id
SELECT department_id, COUNT(*) as count
FROM departments 
GROUP BY department_id 
HAVING COUNT(*) > 1;

-- 2. Null / missing checks: 
SELECT COUNT(*) AS total_rows,
		SUM(CASE WHEN department_id IS NULL OR TRIM(department_id)='' THEN 1 ELSE 0 END) AS null_department_id,
		SUM(CASE WHEN hospital_id IS NULL OR TRIM(hospital_id) = '' THEN 1 ELSE 0 END) AS null_hospital_id,
		SUM(CASE WHEN name IS NULL OR TRIM(name) = '' THEN 1 ELSE 0 END) AS null_name
FROM departments;

-- 3. f.k integrity ensure- Checking which hospital_id's doen not exist in their respective table hospitals
SELECT d.hospital_id 
FROM departments d 
LEFT JOIN hospitals h ON d.hospital_id = h.hospital_id 
WHERE h.hospital_id IS NULL;

-- 4. Checking consistency of name column
SELECT DISTINCT name, count(*)count FROM departments
GROUP BY name;

-- 5. checking inconsistency, duplicate departments in each hopital 
SELECT hospital_id, name, COUNT(*) count
FROM departments 
GROUP BY hospital_id, name 
HAVING COUNT(*) > 1;

-- ************* Medications table ****************
SELECT * FROM medications;

-- 1. Verifying uniqueness of medication_id
SELECT medication_id, COUNT(*) count
FROM medications 
GROUP BY medication_id 
HAVING count > 1;

-- 2. Null / missing checks: 
SELECT COUNT(*) AS total_rows,
		SUM(CASE WHEN medication_id IS NULL OR TRIM(medication_id)='' THEN 1 ELSE 0 END) AS null_medication_id,
		SUM(CASE WHEN name IS NULL OR TRIM(name) = '' THEN 1 ELSE 0 END) AS null_names,
		SUM(CASE WHEN description IS NULL OR TRIM(description) = '' THEN 1 ELSE 0 END) AS null_descriptions
FROM medications;

-- 3. Verifying uniqueness of medication name 
SELECT name, COUNT(*) count
FROM medications 
GROUP BY name 
HAVING count > 1;

-- ************* Prescriptions table ****************
SELECT * FROM prescriptions;

-- 1. Verifying if unique prescription_id
SELECT prescription_id, COUNT(*) count
FROM prescriptions 
GROUP BY prescription_id 
HAVING count > 1;

-- 2. Null / missing checks: 
SELECT COUNT(*) AS total_rows,
		SUM(CASE WHEN prescription_id IS NULL OR TRIM(prescription_id)='' THEN 1 ELSE 0 END) AS null_prescription_id,
		SUM(CASE WHEN patient_id IS NULL OR TRIM(patient_id) = '' THEN 1 ELSE 0 END) AS null_patient_id,
		SUM(CASE WHEN doctor_id IS NULL OR TRIM(doctor_id) = '' THEN 1 ELSE 0 END) AS null_doctor_id,
        SUM(CASE WHEN medication_id IS NULL OR TRIM(medication_id) = '' THEN 1 ELSE 0 END) AS null_medication_id,
		SUM(CASE WHEN prescribed_date IS NULL OR TRIM(prescribed_date) = '' THEN 1 ELSE 0 END) AS null_prescribed_date
FROM prescriptions;

-- 3. f.k integrity ensure- Checking which patient_id's doen not exist in their respective table patients
SELECT p.patient_id 
FROM prescriptions p 
LEFT JOIN patients pt ON p.patient_id = pt.patient_id 
WHERE pt.patient_id IS NULL;

-- 4. f.k integrity ensure- Checking which doctor_id's doen not exist in their respective table doctors
SELECT p.doctor_id 
FROM prescriptions p 
LEFT JOIN doctors d ON p.doctor_id = d.doctor_id 
WHERE d.doctor_id IS NULL;

-- 5. f.k integrity ensure- Checking which medication_id's doen not exist in their respective table medications
SELECT p.medication_id 
FROM prescriptions p 
LEFT JOIN medications m ON p.medication_id = m.medication_id 
WHERE m.medication_id IS NULL;

-- 6. checking for duplicates 
SELECT patient_id, doctor_id, medication_id, prescribed_date, COUNT(*) count
FROM prescriptions 
GROUP BY patient_id, doctor_id, medication_id, prescribed_date 
HAVING COUNT(*) > 1;

-- 7. Verifying date format
SELECT * FROM prescriptions 
WHERE prescribed_date NOT REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$';

-- 8. Verifying If prescriptions not be dated beyond today:
SELECT * FROM prescriptions 
WHERE prescribed_date > CURDATE();

-- ************* Rooms table ****************
SELECT * FROM rooms;

-- 1. verifying no duplicate room_id
SELECT room_id , count(*) as count
FROM rooms
GROUP BY room_id
HAVING count > 1;

-- 2. Null / missing checks: 
SELECT COUNT(*) AS total_rows,
		SUM(CASE WHEN room_id IS NULL OR TRIM(room_id)='' THEN 1 ELSE 0 END) AS null_room_id,
		SUM(CASE WHEN room_no IS NULL OR TRIM(room_no) = '' THEN 1 ELSE 0 END) AS null_room_no,
		SUM(CASE WHEN department_id IS NULL OR TRIM(department_id) = '' THEN 1 ELSE 0 END) AS null_department_id,
        SUM(CASE WHEN capacity IS NULL OR TRIM(capacity) = '' THEN 1 ELSE 0 END) AS null_capacity
FROM rooms;

-- 3. duplicate records
SELECT room_no , department_id, capacity, COUNT(*) as count
from rooms
group by room_no , department_id, capacity
having count > 1;

-- 4. verifying department_id exist in department table
SELECT r.department_id 
FROM rooms r 
LEFT JOIN departments d ON r.department_id = d.department_id 
WHERE d.department_id IS NULL;

-- 5. checking if need standardizing room no's
SELECT DISTINCT room_no FROM rooms;

-- 6. checking duplicate rooms within departments
SELECT room_no , department_id, COUNT(*) as count
from rooms
group by room_no, department_id
having count > 1;

-- 7. checking capacity with negative, null, zero 
SELECT capacity from rooms
where capacity <1 OR capacity IS NULL;
