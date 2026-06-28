-- MedSync AI end-to-end workflow test data
-- Paste this into the Supabase SQL Editor after running the schema migrations.
--
-- Test login password for every account below:
--   Test123!
--
-- Patient accounts:
--   patient.alex@medsync.test
--   patient.maya@medsync.test
--   patient.robert@medsync.test
--
-- Doctor accounts:
--   doctor.sarah@medsync.test
--   doctor.michael@medsync.test
--   doctor.emily@medsync.test
--
-- Admin account:
--   admin@medsync.test

CREATE EXTENSION IF NOT EXISTS pgcrypto;

DO $$
DECLARE
  password_hash text := crypt('Test123!', gen_salt('bf'));
BEGIN
  INSERT INTO auth.users (
    id,
    instance_id,
    aud,
    role,
    email,
    encrypted_password,
    email_confirmed_at,
    raw_app_meta_data,
    raw_user_meta_data,
    created_at,
    updated_at,
    confirmation_token,
    email_change,
    email_change_token_new,
    recovery_token
  )
  VALUES
    ('11111111-1111-4111-8111-111111111111', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'patient.alex@medsync.test', password_hash, now(), '{"provider":"email","providers":["email"]}', '{"name":"Alex Morgan","role":"patient"}', now(), now(), '', '', '', ''),
    ('22222222-2222-4222-8222-222222222222', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'patient.maya@medsync.test', password_hash, now(), '{"provider":"email","providers":["email"]}', '{"name":"Maya Patel","role":"patient"}', now(), now(), '', '', '', ''),
    ('33333333-3333-4333-8333-333333333333', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'patient.robert@medsync.test', password_hash, now(), '{"provider":"email","providers":["email"]}', '{"name":"Robert Chen","role":"patient"}', now(), now(), '', '', '', ''),
    ('44444444-4444-4444-8444-444444444444', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'doctor.sarah@medsync.test', password_hash, now(), '{"provider":"email","providers":["email"]}', '{"name":"Dr. Sarah Johnson","role":"doctor"}', now(), now(), '', '', '', ''),
    ('55555555-5555-4555-8555-555555555555', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'doctor.michael@medsync.test', password_hash, now(), '{"provider":"email","providers":["email"]}', '{"name":"Dr. Michael Chen","role":"doctor"}', now(), now(), '', '', '', ''),
    ('66666666-6666-4666-8666-666666666666', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'doctor.emily@medsync.test', password_hash, now(), '{"provider":"email","providers":["email"]}', '{"name":"Dr. Emily Williams","role":"doctor"}', now(), now(), '', '', '', ''),
    ('77777777-7777-4777-8777-777777777777', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'admin@medsync.test', password_hash, now(), '{"provider":"email","providers":["email"]}', '{"name":"Admin User","role":"admin"}', now(), now(), '', '', '', '')
  ON CONFLICT (id) DO UPDATE SET
    email = EXCLUDED.email,
    encrypted_password = EXCLUDED.encrypted_password,
    email_confirmed_at = EXCLUDED.email_confirmed_at,
    raw_app_meta_data = EXCLUDED.raw_app_meta_data,
    raw_user_meta_data = EXCLUDED.raw_user_meta_data,
    updated_at = now();
END $$;

INSERT INTO auth.identities (
  id,
  user_id,
  provider_id,
  identity_data,
  provider,
  last_sign_in_at,
  created_at,
  updated_at
)
VALUES
  ('11111111-1111-4111-8111-111111111111', '11111111-1111-4111-8111-111111111111', 'patient.alex@medsync.test', '{"sub":"11111111-1111-4111-8111-111111111111","email":"patient.alex@medsync.test","email_verified":true,"phone_verified":false}', 'email', now(), now(), now()),
  ('22222222-2222-4222-8222-222222222222', '22222222-2222-4222-8222-222222222222', 'patient.maya@medsync.test', '{"sub":"22222222-2222-4222-8222-222222222222","email":"patient.maya@medsync.test","email_verified":true,"phone_verified":false}', 'email', now(), now(), now()),
  ('33333333-3333-4333-8333-333333333333', '33333333-3333-4333-8333-333333333333', 'patient.robert@medsync.test', '{"sub":"33333333-3333-4333-8333-333333333333","email":"patient.robert@medsync.test","email_verified":true,"phone_verified":false}', 'email', now(), now(), now()),
  ('44444444-4444-4444-8444-444444444444', '44444444-4444-4444-8444-444444444444', 'doctor.sarah@medsync.test', '{"sub":"44444444-4444-4444-8444-444444444444","email":"doctor.sarah@medsync.test","email_verified":true,"phone_verified":false}', 'email', now(), now(), now()),
  ('55555555-5555-4555-8555-555555555555', '55555555-5555-4555-8555-555555555555', 'doctor.michael@medsync.test', '{"sub":"55555555-5555-4555-8555-555555555555","email":"doctor.michael@medsync.test","email_verified":true,"phone_verified":false}', 'email', now(), now(), now()),
  ('66666666-6666-4666-8666-666666666666', '66666666-6666-4666-8666-666666666666', 'doctor.emily@medsync.test', '{"sub":"66666666-6666-4666-8666-666666666666","email":"doctor.emily@medsync.test","email_verified":true,"phone_verified":false}', 'email', now(), now(), now()),
  ('77777777-7777-4777-8777-777777777777', '77777777-7777-4777-8777-777777777777', 'admin@medsync.test', '{"sub":"77777777-7777-4777-8777-777777777777","email":"admin@medsync.test","email_verified":true,"phone_verified":false}', 'email', now(), now(), now())
ON CONFLICT (provider, provider_id) DO UPDATE SET
  user_id = EXCLUDED.user_id,
  identity_data = EXCLUDED.identity_data,
  updated_at = now();

INSERT INTO public.users (id, email, name, role, locale)
VALUES
  ('11111111-1111-4111-8111-111111111111', 'patient.alex@medsync.test', 'Alex Morgan', 'patient', 'en'),
  ('22222222-2222-4222-8222-222222222222', 'patient.maya@medsync.test', 'Maya Patel', 'patient', 'en'),
  ('33333333-3333-4333-8333-333333333333', 'patient.robert@medsync.test', 'Robert Chen', 'patient', 'en'),
  ('44444444-4444-4444-8444-444444444444', 'doctor.sarah@medsync.test', 'Dr. Sarah Johnson', 'doctor', 'en'),
  ('55555555-5555-4555-8555-555555555555', 'doctor.michael@medsync.test', 'Dr. Michael Chen', 'doctor', 'en'),
  ('66666666-6666-4666-8666-666666666666', 'doctor.emily@medsync.test', 'Dr. Emily Williams', 'doctor', 'en'),
  ('77777777-7777-4777-8777-777777777777', 'admin@medsync.test', 'Admin User', 'admin', 'en')
ON CONFLICT (id) DO UPDATE SET
  email = EXCLUDED.email,
  name = EXCLUDED.name,
  role = EXCLUDED.role,
  locale = EXCLUDED.locale,
  updated_at = now();

INSERT INTO public.patients (user_id, dob, gender, medical_history, preferences, emergency_contact)
VALUES
  (
    '11111111-1111-4111-8111-111111111111',
    '1990-05-15',
    'male',
    '{"conditions":["mild asthma","seasonal allergies"],"medications":["Albuterol inhaler as needed","Cetirizine 10mg daily"],"allergies":["Penicillin","Peanuts"],"surgeries":[],"family_history":["father: coronary artery disease"]}',
    '{"blood_type":"O+","preferred_language":"English","notification_channel":"email","insurance_provider":"Blue Cross"}',
    '{"name":"Jordan Morgan","phone":"+1-555-0101","relationship":"Spouse"}'
  ),
  (
    '22222222-2222-4222-8222-222222222222',
    '1985-08-22',
    'female',
    '{"conditions":[],"medications":["Vitamin D 1000 IU daily"],"allergies":[],"surgeries":["appendectomy 2012"],"lifestyle":"Runs three times per week"}',
    '{"blood_type":"A+","preferred_language":"English","notification_channel":"sms","insurance_provider":"Aetna"}',
    '{"name":"Nina Patel","phone":"+1-555-0102","relationship":"Sister"}'
  ),
  (
    '33333333-3333-4333-8333-333333333333',
    '1978-12-10',
    'male',
    '{"conditions":["type 2 diabetes","hypertension"],"medications":["Metformin 500mg twice daily","Lisinopril 20mg daily"],"allergies":["Sulfa drugs"],"family_history":["mother: diabetes"]}',
    '{"blood_type":"B-","preferred_language":"English","notification_channel":"email","insurance_provider":"United Healthcare"}',
    '{"name":"Linda Chen","phone":"+1-555-0103","relationship":"Spouse"}'
  )
ON CONFLICT (user_id) DO UPDATE SET
  dob = EXCLUDED.dob,
  gender = EXCLUDED.gender,
  medical_history = EXCLUDED.medical_history,
  preferences = EXCLUDED.preferences,
  emergency_contact = EXCLUDED.emergency_contact,
  updated_at = now();

INSERT INTO public.doctors (user_id, specialty, languages, license_number, profile_data, is_verified)
VALUES
  (
    '44444444-4444-4444-8444-444444444444',
    'General Medicine',
    ARRAY['en'],
    'MED-GM-1001',
    '{"education":"Harvard Medical School, MD","years_of_experience":14,"consultation_fee":50,"bio":"Family physician focused on preventive care, asthma, allergies, and chronic disease management.","availability":["Mon 09:00-17:00","Wed 09:00-17:00","Fri 09:00-15:00"]}',
    true
  ),
  (
    '55555555-5555-4555-8555-555555555555',
    'Cardiology',
    ARRAY['en'],
    'MED-CD-2002',
    '{"education":"Johns Hopkins School of Medicine, MD","years_of_experience":16,"consultation_fee":75,"bio":"Cardiologist specializing in preventive cardiology, hypertension, arrhythmia evaluation, and cardiac risk assessment.","availability":["Tue 10:00-18:00","Thu 10:00-18:00"]}',
    true
  ),
  (
    '66666666-6666-4666-8666-666666666666',
    'Dermatology',
    ARRAY['en','es'],
    'MED-DM-3003',
    '{"education":"Stanford School of Medicine, MD","years_of_experience":12,"consultation_fee":60,"bio":"Dermatologist focused on acne, eczema, rash evaluation, and skin cancer screening.","availability":["Mon 12:00-18:00","Wed 12:00-18:00"]}',
    true
  )
ON CONFLICT (user_id) DO UPDATE SET
  specialty = EXCLUDED.specialty,
  languages = EXCLUDED.languages,
  license_number = EXCLUDED.license_number,
  profile_data = EXCLUDED.profile_data,
  is_verified = EXCLUDED.is_verified,
  updated_at = now();

INSERT INTO public.appointments (id, patient_id, doctor_id, scheduled_at, duration_minutes, status, livekit_room, notes, metadata)
VALUES
  ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', '11111111-1111-4111-8111-111111111111', '44444444-4444-4444-8444-444444444444', now() + interval '1 day', 30, 'scheduled', 'appointment-alex-sarah-1', 'Annual checkup and asthma medication review.', '{"reason":"annual_checkup","priority":"routine"}'),
  ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa2', '11111111-1111-4111-8111-111111111111', '55555555-5555-4555-8555-555555555555', now() + interval '3 days', 45, 'scheduled', 'appointment-alex-michael-1', 'Preventive cardiology consult due to family history.', '{"reason":"cardiac_risk_screening","priority":"routine"}'),
  ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa3', '22222222-2222-4222-8222-222222222222', '44444444-4444-4444-8444-444444444444', now() - interval '2 days', 30, 'completed', 'appointment-maya-sarah-1', 'Routine wellness follow-up. Vitals normal.', '{"reason":"wellness_follow_up","priority":"routine"}'),
  ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa4', '33333333-3333-4333-8333-333333333333', '55555555-5555-4555-8555-555555555555', now() - interval '7 days', 45, 'completed', 'appointment-robert-michael-1', 'Diabetes and hypertension follow-up. Medication adherence reviewed.', '{"reason":"chronic_care_follow_up","priority":"routine"}'),
  ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa5', '33333333-3333-4333-8333-333333333333', '66666666-6666-4666-8666-666666666666', now() + interval '2 days', 30, 'scheduled', 'appointment-robert-emily-1', 'Rash on forearm, possible eczema flare.', '{"reason":"rash_evaluation","priority":"soon"}'),
  ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa6', '11111111-1111-4111-8111-111111111111', '44444444-4444-4444-8444-444444444444', now(), 30, 'in_progress', 'appointment-alex-sarah-live-now', 'Live test consultation: Alex wants to discuss cough, wheezing, and asthma inhaler use.', '{"reason":"live_test_consultation","priority":"now"}')
ON CONFLICT (id) DO UPDATE SET
  patient_id = EXCLUDED.patient_id,
  doctor_id = EXCLUDED.doctor_id,
  scheduled_at = EXCLUDED.scheduled_at,
  duration_minutes = EXCLUDED.duration_minutes,
  status = EXCLUDED.status,
  livekit_room = EXCLUDED.livekit_room,
  notes = EXCLUDED.notes,
  metadata = EXCLUDED.metadata,
  updated_at = now();

INSERT INTO public.agent_sessions (id, user_id, agent_type, input_text, output_text, started_at, ended_at, metadata, confidence_score)
VALUES
  ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1', '11111111-1111-4111-8111-111111111111', 'symptom_checker', 'Runny nose, itchy eyes, sneezing after walking outside.', 'Symptoms are consistent with seasonal allergies. Continue Cetirizine as directed, rinse nasal passages with saline, shower after outdoor exposure, and seek care if wheezing or shortness of breath develops.', now() - interval '1 day', now() - interval '1 day' + interval '2 minutes', '{"severity":"mild"}', 0.88),
  ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb2', '11111111-1111-4111-8111-111111111111', 'health_coach', 'How can I sleep better with asthma?', 'Keep your bedroom dust-free, use a HEPA filter if available, wash bedding weekly, avoid late caffeine, and review nighttime asthma symptoms with your doctor if they occur more than twice monthly.', now() - interval '3 days', now() - interval '3 days' + interval '3 minutes', '{"topic":"sleep"}', 0.90),
  ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb3', '22222222-2222-4222-8222-222222222222', 'medication_checker', 'Can I take ibuprofen with vitamin D?', 'Ibuprofen and vitamin D generally do not have a direct interaction. Take ibuprofen with food and avoid frequent use unless advised by a clinician.', now() - interval '5 days', now() - interval '5 days' + interval '2 minutes', '{"topic":"drug_interaction"}', 0.86),
  ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb4', '33333333-3333-4333-8333-333333333333', 'health_coach', 'What diet changes help diabetes?', 'Prioritize high-fiber vegetables, lean protein, consistent carbohydrate portions, and avoid sugary drinks. Track fasting and post-meal glucose and share logs at follow-up.', now() - interval '2 days', now() - interval '2 days' + interval '4 minutes', '{"topic":"diabetes"}', 0.91)
ON CONFLICT (id) DO UPDATE SET
  user_id = EXCLUDED.user_id,
  agent_type = EXCLUDED.agent_type,
  input_text = EXCLUDED.input_text,
  output_text = EXCLUDED.output_text,
  started_at = EXCLUDED.started_at,
  ended_at = EXCLUDED.ended_at,
  metadata = EXCLUDED.metadata,
  confidence_score = EXCLUDED.confidence_score;

INSERT INTO public.vitals (id, patient_id, type, value, unit, recorded_at, recorded_by, notes)
VALUES
  ('cccccccc-cccc-4ccc-8ccc-ccccccccccc1', '11111111-1111-4111-8111-111111111111', 'blood_pressure', 120, 'mmHg', now() - interval '1 day', '44444444-4444-4444-8444-444444444444', 'Normal systolic reading. Diastolic captured in notes as 78.'),
  ('cccccccc-cccc-4ccc-8ccc-ccccccccccc2', '11111111-1111-4111-8111-111111111111', 'heart_rate', 72, 'bpm', now() - interval '1 day', '44444444-4444-4444-8444-444444444444', 'Resting heart rate.'),
  ('cccccccc-cccc-4ccc-8ccc-ccccccccccc3', '22222222-2222-4222-8222-222222222222', 'blood_pressure', 115, 'mmHg', now() - interval '2 days', '44444444-4444-4444-8444-444444444444', 'Normal systolic reading. Diastolic captured in notes as 75.'),
  ('cccccccc-cccc-4ccc-8ccc-ccccccccccc4', '33333333-3333-4333-8333-333333333333', 'blood_pressure', 130, 'mmHg', now() - interval '7 days', '55555555-5555-4555-8555-555555555555', 'Elevated systolic reading. Diastolic captured in notes as 82.'),
  ('cccccccc-cccc-4ccc-8ccc-ccccccccccc5', '33333333-3333-4333-8333-333333333333', 'weight', 85, 'kg', now() - interval '7 days', '55555555-5555-4555-8555-555555555555', 'Weight stable.')
ON CONFLICT (id) DO UPDATE SET
  patient_id = EXCLUDED.patient_id,
  type = EXCLUDED.type,
  value = EXCLUDED.value,
  unit = EXCLUDED.unit,
  recorded_at = EXCLUDED.recorded_at,
  recorded_by = EXCLUDED.recorded_by,
  notes = EXCLUDED.notes;

INSERT INTO public.prescriptions (id, patient_id, doctor_id, medication, dosage, frequency, instructions, start_date, end_date, status)
VALUES
  ('dddddddd-dddd-4ddd-8ddd-ddddddddddd1', '11111111-1111-4111-8111-111111111111', '44444444-4444-4444-8444-444444444444', 'Albuterol inhaler', '2 puffs', 'As needed every 4-6 hours', 'Use for wheezing or shortness of breath. Seek urgent care if symptoms do not improve.', current_date - interval '60 days', current_date + interval '90 days', 'active'),
  ('dddddddd-dddd-4ddd-8ddd-ddddddddddd2', '33333333-3333-4333-8333-333333333333', '55555555-5555-4555-8555-555555555555', 'Metformin', '500mg', 'Twice daily with meals', 'Take with breakfast and dinner. Monitor glucose as advised.', current_date - interval '180 days', current_date + interval '180 days', 'active'),
  ('dddddddd-dddd-4ddd-8ddd-ddddddddddd3', '33333333-3333-4333-8333-333333333333', '55555555-5555-4555-8555-555555555555', 'Lisinopril', '20mg', 'Once daily', 'Take in the morning. Report dizziness, swelling, or persistent cough.', current_date - interval '120 days', current_date + interval '120 days', 'active')
ON CONFLICT (id) DO UPDATE SET
  patient_id = EXCLUDED.patient_id,
  doctor_id = EXCLUDED.doctor_id,
  medication = EXCLUDED.medication,
  dosage = EXCLUDED.dosage,
  frequency = EXCLUDED.frequency,
  instructions = EXCLUDED.instructions,
  start_date = EXCLUDED.start_date,
  end_date = EXCLUDED.end_date,
  status = EXCLUDED.status;

INSERT INTO public.doctor_notes (id, appointment_id, doctor_id, summary, diagnosis, treatment_plan, actions, ai_generated)
VALUES
  ('eeeeeeee-eeee-4eee-8eee-eeeeeeeeeee1', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa3', '44444444-4444-4444-8444-444444444444', 'Routine wellness follow-up. Patient is active, vitals normal, no acute complaints.', 'No acute condition.', 'Continue current wellness routine. Annual preventive labs recommended.', '["Reviewed vitals","Discussed preventive care","Scheduled annual follow-up"]', false),
  ('eeeeeeee-eeee-4eee-8eee-eeeeeeeeeee2', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa4', '55555555-5555-4555-8555-555555555555', 'Diabetes and hypertension follow-up. Patient reports improved adherence and stable home readings.', 'Type 2 diabetes and hypertension, improving control.', 'Continue Metformin and Lisinopril. Repeat A1C in 3 months. Continue dietary changes.', '["Reviewed glucose logs","Medication adherence counseling","Ordered A1C follow-up"]', false)
ON CONFLICT (id) DO UPDATE SET
  appointment_id = EXCLUDED.appointment_id,
  doctor_id = EXCLUDED.doctor_id,
  summary = EXCLUDED.summary,
  diagnosis = EXCLUDED.diagnosis,
  treatment_plan = EXCLUDED.treatment_plan,
  actions = EXCLUDED.actions,
  ai_generated = EXCLUDED.ai_generated,
  updated_at = now();

INSERT INTO public.transactions (id, user_id, amount_usd, currency, status, payment_method, payment_reference, items)
VALUES
  ('ffffffff-ffff-4fff-8fff-fffffffffff1', '11111111-1111-4111-8111-111111111111', 50.00, 'USD', 'completed', 'stripe', 'WFLOW-STRIPE-001', '[{"type":"consultation","description":"General Medicine appointment","amount":50}]'),
  ('ffffffff-ffff-4fff-8fff-fffffffffff2', '33333333-3333-4333-8333-333333333333', 75.00, 'USD', 'completed', 'stripe', 'WFLOW-STRIPE-002', '[{"type":"consultation","description":"Cardiology follow-up","amount":75}]')
ON CONFLICT (id) DO UPDATE SET
  user_id = EXCLUDED.user_id,
  amount_usd = EXCLUDED.amount_usd,
  currency = EXCLUDED.currency,
  status = EXCLUDED.status,
  payment_method = EXCLUDED.payment_method,
  payment_reference = EXCLUDED.payment_reference,
  items = EXCLUDED.items,
  updated_at = now();

INSERT INTO public.snowflake_sync_jobs (id, table_name, last_sync_at, status, records_synced, error_message)
VALUES
  ('99999999-9999-4999-8999-999999999991', 'users', now() - interval '20 minutes', 'completed', 7, null),
  ('99999999-9999-4999-8999-999999999992', 'appointments', now() - interval '15 minutes', 'completed', 5, null),
  ('99999999-9999-4999-8999-999999999993', 'agent_sessions', now() - interval '10 minutes', 'completed', 4, null)
ON CONFLICT (id) DO UPDATE SET
  table_name = EXCLUDED.table_name,
  last_sync_at = EXCLUDED.last_sync_at,
  status = EXCLUDED.status,
  records_synced = EXCLUDED.records_synced,
  error_message = EXCLUDED.error_message,
  updated_at = now();

SELECT
  'MedSync workflow seed complete. Login with any test email above and password Test123!' AS message;
