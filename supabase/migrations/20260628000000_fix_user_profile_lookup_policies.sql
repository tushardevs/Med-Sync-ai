/*
  # Fix appointment profile lookups

  The app stores display names and emails in public.users, while appointment
  and doctor details live in separate tables. Existing RLS only allowed users
  to read their own public.users row, which made dashboards fall back to
  "Unknown Doctor" and "Unknown Patient".

  These policies expose only the profile rows needed for normal care workflows:
  - authenticated users can read verified doctor profile rows for booking
  - patients can read doctor profile rows for their own appointments
  - doctors can read patient profile rows for their own appointments
  - users can insert their own profile row during signup
*/

DROP POLICY IF EXISTS "Users can create own profile" ON users;
DROP POLICY IF EXISTS "Authenticated users can read verified doctor profiles" ON users;
DROP POLICY IF EXISTS "Patients can read appointed doctor profiles" ON users;
DROP POLICY IF EXISTS "Doctors can read appointed patient profiles" ON users;

CREATE POLICY "Users can create own profile"
  ON users
  FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = id);

CREATE POLICY "Authenticated users can read verified doctor profiles"
  ON users
  FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM doctors
      WHERE doctors.user_id = users.id
        AND doctors.is_verified = true
    )
  );

CREATE POLICY "Patients can read appointed doctor profiles"
  ON users
  FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM appointments
      WHERE appointments.patient_id = auth.uid()
        AND appointments.doctor_id = users.id
    )
  );

CREATE POLICY "Doctors can read appointed patient profiles"
  ON users
  FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM appointments
      WHERE appointments.doctor_id = auth.uid()
        AND appointments.patient_id = users.id
    )
  );
