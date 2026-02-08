# HW1: Dental Practice ER Diagram

## Design Decisions

### ER vs EER
Chose **plain ER** over EER because:
- Small practice (~100 patients) doesn't warrant the added complexity
- Staff hierarchy can be modeled with a `role` attribute instead of subtype entities
- Licenses can be a separate entity linked only to medical staff
- More flexible if staff roles change over time
- Simpler queries for daily reporting (see example in appendix)

### Patient States
Modeled as a **simple attribute (enum)** on the Patient entity rather than a separate state history table because:
- Assignment lists states to track (contacted, scheduled, recently_visited, up_for_next_visit, dormant) but no reporting on state transitions
- Keeps the model simple without sacrificing required functionality

### Procedures and Dental Codes
Modeled `Procedure` as a **catalog entity** with:
- `code` - CDT dental code (e.g., D0120, D1110, D2140)
- `category` - procedure category (Diagnostic Services, Preventive Services, Restorative Dentistry, Endodontics, Periodontics, etc.)
- `description` - what the procedure is
- `standard_cost` - default price

`AppointmentProcedure` junction table tracks which procedures were performed in each appointment with `actual_cost` (may differ from standard) and `notes`.

### Insurance Provider List
Modeled as a **separate InsuranceProvider entity** because:
- Assignment requires staff to maintain a list of insurance providers
- Provides referential integrity when linking patients to providers
- Stores provider contact info and billing address for claim submissions

### Patient Insurance (PatientInsurance)
Modeled as a **junction table** between Patient and InsuranceProvider rather than attributes on Patient because:
- Properly normalizes the relationship between patients and providers

### Billing and Payments
Modeled with **separate Invoice and Payment entities** rather than fields on Appointment because:
- Cleaner separation of scheduling (Appointment) from billing (Invoice)
- Supports multiple payments per invoice (partial payments, installments)

**Invoice** captures: total_amount, amount_owed, status (pending/partial/paid)
**Payment** captures: payment_type (insurance/patient), amount, payment_date

### Insurance Claims (InsuranceClaim)
Modeled as a **separate entity** to track billing to insurance providers:
- Links to Invoice and InsuranceProvider
- `amount_claimed` is the requested/claimed amount, and `amount_paid` is what the insurer actually pays

### Expenses
Single **Expense entity with type attribute** (lease, supplies, operating) rather than separate entities per expense type because:
- Avoids EER hierarchy (same reasoning as Staff decision)
- Lease payments are just recurring expense records like any other expense

### License Tracking
Modeled as a **separate License entity** linked to Staff rather than attributes on Staff because:
- Medical staff may have multiple licenses (general dental + specialty + DEA)
- Avoids NULL fields on Staff for non-licensed employees

### Treatment Rooms
Modeled as a **simple Room entity** with just id and room_number, linked to Appointment via foreign key because:
- Provides referential integrity for room bookings

### Expense Table (No Foreign Keys)
The Expense table has no foreign key relationships because it tracks **general business overhead** (lease, supplies, operating costs) not tied to specific patients, appointments, or staff. The `type` field categorizes expenses and `description` provides detail.

---

## Report Generation

The assignment requires the following reports. Here's how each is generated from the schema:

### Daily Schedule
**Purpose:** Show all appointments for a given day with patient, staff, and room info.
```sql
SELECT a.date, a.start_time, a.end_time,
       p.name AS patient, s.name AS staff, r.room_number
FROM Appointment a
JOIN Patient p ON a.patient_id = p.id
JOIN Staff s ON a.staff_id = s.id
JOIN Room r ON a.room_id = r.id
WHERE a.date = :target_date
ORDER BY a.start_time;
```

### End-of-Day Billable Income
**Purpose:** Total revenue for a specific day.
```sql
SELECT SUM(i.total_amount) AS daily_income
FROM Invoice i
JOIN Appointment a ON i.appointment_id = a.id
WHERE a.date = :target_date;
```

### Patient Billing Record
**Purpose:** Show amount owed, paid by insurance, paid by patient for each patient.
```sql
SELECT p.name,
       i.total_amount,
       COALESCE(SUM(CASE WHEN pay.payment_type = 'insurance' THEN pay.amount END), 0) AS paid_by_insurance,
       COALESCE(SUM(CASE WHEN pay.payment_type = 'patient' THEN pay.amount END), 0) AS paid_by_patient,
       i.amount_owed
FROM Patient p
JOIN Invoice i ON i.patient_id = p.id
LEFT JOIN Payment pay ON pay.invoice_id = i.id
GROUP BY p.name, i.id, i.total_amount, i.amount_owed;
```

### Monthly Staff Salaries
**Purpose:** Total salary expense for a month.
```sql
SELECT SUM(monthly_salary) AS total_salaries
FROM Staff;
```

### Monthly Expenses by Type
**Purpose:** Breakdown of lease, supplies, and operating costs for a month.
```sql
SELECT type, SUM(amount) AS total
FROM Expense
WHERE date BETWEEN :month_start AND :month_end
GROUP BY type;
```

### Monthly Profit/Loss
**Purpose:** Net profit or loss for a month.
```sql
-- Income: sum of all invoice totals for the month
SELECT SUM(i.total_amount) AS monthly_income
FROM Invoice i
JOIN Appointment a ON i.appointment_id = a.id
WHERE a.date BETWEEN :month_start AND :month_end;

-- Expenses: sum of all expenses + staff salaries
SELECT SUM(amount) AS monthly_expenses FROM Expense
WHERE date BETWEEN :month_start AND :month_end;

SELECT SUM(monthly_salary) AS monthly_salaries FROM Staff;

-- Profit/Loss = monthly_income - monthly_expenses - monthly_salaries
```

### Insurance Claims Report
**Purpose:** Track claims submitted to insurance providers.
```sql
SELECT ip.name AS provider,
       ic.treatment_code,
       ic.treatment_date,
       ic.amount_billed,
       ic.amount_paid,
       ic.claim_status
FROM InsuranceClaim ic
JOIN InsuranceProvider ip ON ic.insurance_provider_id = ip.id
WHERE ic.treatment_date BETWEEN :start_date AND :end_date;
```


### Appendix

#### Simplified Query Generation With ER

**Query simplicity example:**

With EER (class table inheritance), a daily billable income report requires JOINs across hierarchy:
```sql
SELECT s.name, SUM(i.total_amount)
FROM Staff s
LEFT JOIN MedicalProfessional mp ON s.id = mp.staff_id
LEFT JOIN Dentist d ON mp.id = d.medical_prof_id
LEFT JOIN Hygienist h ON s.id = h.staff_id
JOIN Appointment a ON a.staff_id = s.id
JOIN Invoice i ON i.appointment_id = a.id
WHERE a.date = CURRENT_DATE
GROUP BY s.name;
```

With plain ER (single Staff table with role attribute):
```sql
SELECT s.name, s.role, SUM(i.total_amount)
FROM Staff s
JOIN Appointment a ON a.staff_id = s.id
JOIN Invoice i ON i.appointment_id = a.id
WHERE a.date = CURRENT_DATE
GROUP BY s.name, s.role;
```