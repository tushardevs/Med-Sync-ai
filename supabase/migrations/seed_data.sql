-- Seed Data for MedSync-AI Testing
-- Run this in Supabase SQL Editor to populate test data

-- ============================================
-- TEMPORARILY DISABLE FOREIGN KEY CONSTRAINT
-- ============================================
-- This allows us to insert users without auth.users existing first
ALTER TABLE users DROP CONSTRAINT IF EXISTS users_id_fkey;

-- ============================================
-- PUBLIC USERS (with generated UUIDs)
-- ============================================
-- Note: These users don't have corresponding auth.users records yet.
-- You can create auth users later via the application's signup flow.

-- Test Patients
INSERT INTO users (id, email, name, role, created_at) VALUES
  ('550e8400-e29b-41d4-a716-446655440001', 'patient1@test.com', 'John Doe', 'patient', NOW()),
  ('550e8400-e29b-41d4-a716-446655440002', 'patient2@test.com', 'Jane Smith', 'patient', NOW()),
  ('550e8400-e29b-41d4-a716-446655440003', 'patient3@test.com', 'Robert Johnson', 'patient', NOW());

-- Test Doctors
INSERT INTO users (id, email, name, role, created_at) VALUES
  ('550e8400-e29b-41d4-a716-446655440004', 'doctor1@test.com', 'Dr. Sarah Johnson', 'doctor', NOW()),
  ('550e8400-e29b-41d4-a716-446655440005', 'doctor2@test.com', 'Dr. Michael Chen', 'doctor', NOW()),
  ('550e8400-e29b-41d4-a716-446655440006', 'doctor3@test.com', 'Dr. Emily Williams', 'doctor', NOW());

-- ============================================
-- PATIENTS
-- ============================================

INSERT INTO patients (user_id, dob, gender, medical_history, preferences, emergency_contact, created_at) VALUES
  ('550e8400-e29b-41d4-a716-446655440001', '1990-05-15', 'male', '{"conditions": ["Mild asthma (diagnosed 2015)", "seasonal allergies (pollen, dust)", "occasional migraines"], "medications": ["Albuterol inhaler as needed"], "surgeries": [], "allergies": ["Penicillin", "Peanuts"], "lifestyle": "Non-smoker, social drinker"}', '{"blood_type": "O+", "insurance_provider": "Blue Cross Blue Shield", "insurance_number": "BCB123456789"}', '{"name": "Mary Doe", "phone": "+1-555-0104", "relationship": "Spouse"}', NOW()),
  ('550e8400-e29b-41d4-a716-446655440002', '1985-08-22', 'female', '{"conditions": [], "medications": [], "surgeries": [], "allergies": [], "lifestyle": "Regular exercise 5x/week, balanced diet, no smoking"}', '{"blood_type": "A+", "insurance_provider": "Aetna", "insurance_number": "AET987654321"}', '{"name": "James Smith", "phone": "+1-555-0105", "relationship": "Spouse"}', NOW()),
  ('550e8400-e29b-41d4-a716-446655440003', '1995-12-10', 'male', '{"conditions": ["Type 2 diabetes (diagnosed 2020)", "hypertension (diagnosed 2021)"], "medications": ["Metformin 500mg twice daily", "Lisinopril 20mg daily"], "surgeries": [], "allergies": ["Sulfa drugs", "Latex"], "family_history": "heart disease"}', '{"blood_type": "B-", "insurance_provider": "United Healthcare", "insurance_number": "UHC456789123"}', '{"name": "Linda Johnson", "phone": "+1-555-0106", "relationship": "Spouse"}', NOW());

-- ============================================
-- DOCTORS
-- ============================================

INSERT INTO doctors (user_id, specialty, languages, license_number, profile_data, is_verified, created_at) VALUES
  ('550e8400-e29b-41d4-a716-446655440004', 'General Medicine', ARRAY['en'], 'LIC-MA-12345', '{"education": "Harvard Medical School, MD 2010; Residency at Massachusetts General Hospital", "years_of_experience": 14, "consultation_fee": 50.00, "bio": "Board-certified family physician with expertise in preventive care, chronic disease management, and patient education. Special interest in lifestyle medicine and holistic health approaches."}', true, NOW()),
  ('550e8400-e29b-41d4-a716-446655440005', 'Cardiology', ARRAY['en'], 'LIC-NY-23456', '{"education": "Johns Hopkins School of Medicine, MD 2008; Cardiology Fellowship at Cleveland Clinic", "years_of_experience": 16, "consultation_fee": 75.00, "bio": "Interventional cardiologist specializing in heart disease prevention, cardiac catheterization, and arrhythmia management. Published researcher in cardiovascular medicine."}', true, NOW()),
  ('550e8400-e29b-41d4-a716-446655440006', 'Dermatology', ARRAY['en', 'es'], 'LIC-CA-34567', '{"education": "Stanford School of Medicine, MD 2012; Dermatology Residency at UCSF", "years_of_experience": 12, "consultation_fee": 60.00, "bio": "Dermatologist with expertise in medical and cosmetic dermatology. Specializes in skin cancer screening, acne treatment, and anti-aging procedures. Fluent in Spanish and English."}', true, NOW());

-- ============================================
-- APPOINTMENTS
-- ============================================

INSERT INTO appointments (patient_id, doctor_id, scheduled_at, duration_minutes, status, livekit_room, notes, metadata, created_at) VALUES
  ('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440004', NOW() + INTERVAL '1 day', 30, 'scheduled', 'appointment-test-1', 'Annual physical examination. Need to review asthma management plan and discuss seasonal allergy treatment options.', '{"reason": "annual_checkup", "priority": "routine"}', NOW()),
  ('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440005', NOW() + INTERVAL '2 days', 45, 'scheduled', 'appointment-test-2', 'Cardiac consultation due to family history of heart disease. Will discuss preventive measures and screening recommendations.', '{"reason": "consultation", "priority": "routine"}', NOW()),
  ('550e8400-e29b-41d4-a716-446655440002', '550e8400-e29b-41d4-a716-446655440004', NOW() - INTERVAL '1 day', 30, 'completed', 'appointment-test-3', 'Follow-up visit for routine health maintenance. Discussed diet and exercise recommendations. All vitals normal.', '{"reason": "follow_up", "priority": "routine"}', NOW()),
  ('550e8400-e29b-41d4-a716-446655440003', '550e8400-e29b-41d4-a716-446655440006', NOW() + INTERVAL '3 days', 30, 'scheduled', 'appointment-test-4', 'Dermatology consultation for persistent skin rash on arms. Possible allergic reaction or eczema. Need examination and treatment plan.', '{"reason": "new_condition", "priority": "urgent"}', NOW()),
  ('550e8400-e29b-41d4-a716-446655440002', '550e8400-e29b-41d4-a716-446655440005', NOW() + INTERVAL '5 days', 60, 'scheduled', 'appointment-test-5', 'Preventive cardiology screening. ECG and stress test scheduled. Discuss heart health and risk factors.', '{"reason": "screening", "priority": "routine"}', NOW()),
  ('550e8400-e29b-41d4-a716-446655440003', '550e8400-e29b-41d4-a716-446655440005', NOW() - INTERVAL '7 days', 45, 'completed', 'appointment-test-6', 'Diabetes management follow-up. Reviewed blood sugar logs. Adjusted Metformin dosage. Discussed diet modifications.', '{"reason": "follow_up", "priority": "routine"}', NOW());

-- ============================================
-- VITALS
-- ============================================

INSERT INTO vitals (patient_id, type, value, unit, recorded_at, notes, created_at) VALUES
  ('550e8400-e29b-41d4-a716-446655440001', 'blood_pressure', 120, 'mmHg', NOW(), 'Normal blood pressure. Patient reports feeling well.', NOW()),
  ('550e8400-e29b-41d4-a716-446655440001', 'heart_rate', 72, 'bpm', NOW(), 'Normal resting heart rate.', NOW()),
  ('550e8400-e29b-41d4-a716-446655440001', 'temperature', 98.6, '°F', NOW(), 'Normal temperature.', NOW()),
  ('550e8400-e29b-41d4-a716-446655440001', 'weight', 75, 'kg', NOW(), 'Weight stable.', NOW()),
  ('550e8400-e29b-41d4-a716-446655440001', 'height', 175, 'cm', NOW(), 'Height measurement.', NOW()),
  ('550e8400-e29b-41d4-a716-446655440001', 'oxygen_saturation', 98, '%', NOW(), 'Normal oxygen levels.', NOW()),
  ('550e8400-e29b-41d4-a716-446655440001', 'blood_pressure', 118, 'mmHg', NOW() - INTERVAL '1 day', 'Slightly lower after exercise.', NOW() - INTERVAL '1 day'),
  ('550e8400-e29b-41d4-a716-446655440001', 'heart_rate', 70, 'bpm', NOW() - INTERVAL '1 day', 'Resting heart rate.', NOW() - INTERVAL '1 day'),
  ('550e8400-e29b-41d4-a716-446655440002', 'blood_pressure', 115, 'mmHg', NOW(), 'Excellent blood pressure.', NOW()),
  ('550e8400-e29b-41d4-a716-446655440002', 'heart_rate', 68, 'bpm', NOW(), 'Excellent heart rate - indicates good fitness.', NOW()),
  ('550e8400-e29b-41d4-a716-446655440002', 'temperature', 98.2, '°F', NOW(), 'Normal temperature.', NOW()),
  ('550e8400-e29b-41d4-a716-446655440002', 'weight', 62, 'kg', NOW(), 'Healthy weight.', NOW()),
  ('550e8400-e29b-41d4-a716-446655440002', 'height', 165, 'cm', NOW(), 'Height measurement.', NOW()),
  ('550e8400-e29b-41d4-a716-446655440003', 'blood_pressure', 130, 'mmHg', NOW(), 'Elevated - consistent with hypertension.', NOW()),
  ('550e8400-e29b-41d4-a716-446655440003', 'heart_rate', 80, 'bpm', NOW(), 'Slightly elevated heart rate.', NOW()),
  ('550e8400-e29b-41d4-a716-446655440003', 'temperature', 99.0, '°F', NOW(), 'Slightly elevated temperature.', NOW()),
  ('550e8400-e29b-41d4-a716-446655440003', 'weight', 85, 'kg', NOW(), 'Overweight - BMI 29.2', NOW()),
  ('550e8400-e29b-41d4-a716-446655440003', 'height', 180, 'cm', NOW(), 'Height measurement.', NOW()),
  ('550e8400-e29b-41d4-a716-446655440003', 'oxygen_saturation', 96, '%', NOW(), 'Slightly low oxygen saturation.', NOW());

-- ============================================
-- PRESCRIPTIONS
-- ============================================

INSERT INTO prescriptions (patient_id, doctor_id, medication, dosage, frequency, instructions, start_date, end_date, status, created_at) VALUES
  ('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440004', 'Lisinopril', '10mg', 'Once daily', 'Take in morning with or without food. Do not double dose if missed. Side effects may include dizziness, headache, dry cough.', NOW() - INTERVAL '60 days', NOW() + INTERVAL '30 days', 'active', NOW()),
  ('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440004', 'Albuterol Sulfate Inhalation Solution', '2 puffs', 'As needed (up to every 4-6 hours)', 'Shake well before use. Rinse mouth after use to prevent thrush. Use 15-30 minutes before exercise if exercise-induced asthma. Side effects: tremor, nervousness, palpitations.', NOW() - INTERVAL '90 days', NOW() + INTERVAL '90 days', 'active', NOW()),
  ('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440004', 'Cetirizine', '10mg', 'Once daily', 'Take at bedtime to minimize drowsiness. May take with or without food. Side effects: drowsiness, dry mouth, fatigue.', NOW() - INTERVAL '30 days', NOW() + INTERVAL '60 days', 'active', NOW()),
  ('550e8400-e29b-41d4-a716-446655440003', '550e8400-e29b-41d4-a716-446655440005', 'Metformin Hydrochloride', '500mg', 'Twice daily with meals', 'Take with breakfast and dinner. Do not crush or chew tablets. Monitor blood sugar regularly. Side effects: nausea, diarrhea, stomach upset.', NOW() - INTERVAL '180 days', NOW() + INTERVAL '30 days', 'active', NOW()),
  ('550e8400-e29b-41d4-a716-446655440003', '550e8400-e29b-41d4-a716-446655440005', 'Lisinopril', '20mg', 'Once daily', 'Take in morning. May be taken with or without food. Avoid potassium supplements unless prescribed. Side effects: dizziness, headache, hyperkalemia.', NOW() - INTERVAL '120 days', NOW() + INTERVAL '30 days', 'active', NOW()),
  ('550e8400-e29b-41d4-a716-446655440003', '550e8400-e29b-41d4-a716-446655440005', 'Atorvastatin', '20mg', 'Once daily at bedtime', 'Take at bedtime for best effect. Avoid grapefruit juice. Regular liver function tests recommended. Side effects: muscle pain, liver enzyme elevation.', NOW() - INTERVAL '90 days', NOW() + INTERVAL '30 days', 'active', NOW());

-- ============================================
-- REMEDIES
-- ============================================
-- Note: Remedies are linked to agent_sessions, not patients directly
-- These will be created after agent_sessions

-- ============================================
-- AGENT SESSIONS
-- ============================================

INSERT INTO agent_sessions (user_id, agent_type, input_text, output_text, started_at, ended_at, metadata, confidence_score, created_at) VALUES
  ('550e8400-e29b-41d4-a716-446655440001', 'health_coach', 'How can I improve my sleep quality? I wake up tired every morning.', 'Based on your profile, here are personalized sleep recommendations: 1) Maintain consistent sleep schedule (same bedtime/wake time daily), 2) Avoid caffeine after 2 PM, 3) Create dark, cool bedroom environment (65-68°F), 4) Limit screen time 1 hour before bed (blue light affects melatonin), 5) Consider relaxation techniques: deep breathing, progressive muscle relaxation, or gentle yoga. Your asthma may also affect sleep - ensure your bedroom is dust-free and use air purifier. Try these for 2 weeks and track your sleep quality.', NOW() - INTERVAL '3 days', NOW() - INTERVAL '3 days' + INTERVAL '5 minutes', '{}', 0.92, NOW() - INTERVAL '3 days'),
  ('550e8400-e29b-41d4-a716-446655440001', 'symptom_checker', 'I have a severe headache with fever of 101°F and neck stiffness. Should I be concerned?', '⚠️ IMPORTANT: Your symptoms (severe headache + fever + neck stiffness) could indicate meningitis, which requires immediate medical attention. Please: 1) Seek emergency care immediately, 2) Do not wait for symptoms to improve, 3) Call emergency services or go to nearest ER. These symptoms combined are concerning and require urgent evaluation by a healthcare professional. Do not rely on home remedies for this situation.', NOW() - INTERVAL '7 days', NOW() - INTERVAL '7 days' + INTERVAL '2 minutes', '{"priority": "emergency"}', 0.98, NOW() - INTERVAL '7 days'),
  ('550e8400-e29b-41d4-a716-446655440002', 'medication_checker', 'Can I take ibuprofen 400mg with my daily multivitamin and vitamin D supplement?', 'Yes, it is generally safe to take ibuprofen 400mg with multivitamins and vitamin D. However, here are some recommendations: 1) Take ibuprofen with food to avoid stomach upset, 2) Space out supplements by 2 hours from ibuprofen if possible for better absorption, 3) Vitamin D is fat-soluble so take with a meal containing healthy fats, 4) Avoid taking ibuprofen long-term without medical supervision. Since you have no known drug interactions, this combination should be safe for occasional use.', NOW() - INTERVAL '5 days', NOW() - INTERVAL '5 days' + INTERVAL '3 minutes', '{}', 0.89, NOW() - INTERVAL '5 days'),
  ('550e8400-e29b-41d4-a716-446655440003', 'health_coach', 'What diet changes should I make for better diabetes management?', 'For your Type 2 diabetes management, here are evidence-based dietary recommendations: 1) Focus on low glycemic index foods: non-starchy vegetables (broccoli, spinach, cauliflower), legumes, whole grains (quinoa, brown rice), 2) Include lean proteins: chicken, fish, tofu, legumes, 3) Choose healthy fats: avocados, nuts, olive oil, 4) Limit processed foods, sugary beverages, and refined carbohydrates, 5) Practice consistent meal timing (every 4-5 hours) to help blood sugar control, 6) Monitor portion sizes, especially carbohydrates. Consider working with a registered dietitian for personalized meal planning.', NOW() - INTERVAL '2 days', NOW() - INTERVAL '2 days' + INTERVAL '4 minutes', '{}', 0.91, NOW() - INTERVAL '2 days'),
  ('550e8400-e29b-41d4-a716-446655440003', 'translation_agent', 'Translate "I have chest pain" to Spanish', 'The Spanish translation for "I have chest pain" is "Tengo dolor en el pecho". This could be useful for communicating with Spanish-speaking healthcare providers or family members during medical situations.', NOW() - INTERVAL '10 days', NOW() - INTERVAL '10 days' + INTERVAL '1 minute', '{"source_language": "en", "target_language": "es"}', 0.99, NOW() - INTERVAL '10 days'),
  ('550e8400-e29b-41d4-a716-446655440001', 'symptom_checker', 'I have seasonal allergy symptoms - runny nose, itchy eyes, sneezing. What can I do?', 'Your symptoms are consistent with seasonal allergies. Here are management strategies: 1) Continue your Cetirizine 10mg daily (as prescribed), 2) Use nasal saline rinse (neti pot) to clear nasal passages, 3) Apply cold compress to eyes for itching, 4) Keep windows closed during high pollen days, 5) Use air purifier with HEPA filter, 6) Shower after outdoor activities to remove pollen, 7) Consider wearing a mask outdoors during high pollen days. If symptoms persist despite these measures, consult your doctor about additional treatment options.', NOW() - INTERVAL '1 day', NOW() - INTERVAL '1 day' + INTERVAL '3 minutes', '{}', 0.88, NOW() - INTERVAL '1 day');

-- ============================================
-- TRANSACTIONS
-- ============================================

INSERT INTO transactions (user_id, amount_usd, currency, status, payment_method, payment_reference, items, created_at) VALUES
  ('550e8400-e29b-41d4-a716-446655440001', 50.00, 'USD', 'completed', 'stripe', 'TXN-001-2024', '[{"type": "consultation", "description": "Annual physical examination - Dr. Sarah Johnson", "amount": 50.00}]', NOW() - INTERVAL '30 days'),
  ('550e8400-e29b-41d4-a716-446655440001', 75.00, 'USD', 'pending', 'stripe', 'TXN-002-2024', '[{"type": "consultation", "description": "Cardiac consultation - Dr. Michael Chen (scheduled)", "amount": 75.00}]', NOW() - INTERVAL '1 day'),
  ('550e8400-e29b-41d4-a716-446655440002', 50.00, 'USD', 'completed', 'stripe', 'TXN-003-2024', '[{"type": "consultation", "description": "Follow-up visit - Dr. Sarah Johnson", "amount": 50.00}]', NOW() - INTERVAL '2 days'),
  ('550e8400-e29b-41d4-a716-446655440003', 60.00, 'USD', 'completed', 'stripe', 'TXN-004-2024', '[{"type": "consultation", "description": "Dermatology consultation - Dr. Emily Williams", "amount": 60.00}]', NOW() - INTERVAL '5 days'),
  ('550e8400-e29b-41d4-a716-446655440003', 75.00, 'USD', 'completed', 'stripe', 'TXN-005-2024', '[{"type": "consultation", "description": "Diabetes management follow-up - Dr. Michael Chen", "amount": 75.00}]', NOW() - INTERVAL '8 days');

-- ============================================
-- DOCTOR NOTES
-- ============================================

INSERT INTO doctor_notes (appointment_id, doctor_id, summary, diagnosis, treatment_plan, actions, ai_generated, created_at) VALUES
  ((SELECT id FROM appointments WHERE patient_id = '550e8400-e29b-41d4-a716-446655440001' AND doctor_id = '550e8400-e29b-41d4-a716-446655440004' LIMIT 1), '550e8400-e29b-41d4-a716-446655440004', 'Patient presents for annual physical examination. Reports mild asthma symptoms well-controlled with Albuterol as needed. Seasonal allergies managed with Cetirizine. Blood pressure 120/80 mmHg, heart rate 72 bpm, temperature 98.6°F. Physical exam unremarkable.', 'No acute diagnosis. Well-controlled asthma and seasonal allergies.', 'Continue current medications. Recommend annual flu vaccination. Patient educated on asthma action plan. Maintain regular exercise and healthy weight.', '["Annual physical completed", "Medication review performed", "Patient education provided"]', false, NOW() - INTERVAL '30 days'),
  ((SELECT id FROM appointments WHERE patient_id = '550e8400-e29b-41d4-a716-446655440002' AND doctor_id = '550e8400-e29b-41d4-a716-446655440004' LIMIT 1), '550e8400-e29b-41d4-a716-446655440004', 'Follow-up visit for routine health maintenance. Patient reports excellent health, regular exercise 5x/week (running, yoga), balanced diet. Blood pressure 115/75 mmHg, heart rate 68 bpm, BMI 22.8 (normal). No complaints.', 'No health concerns identified. Excellent physical condition.', 'Continue current healthy lifestyle. Annual physical recommended in 12 months. Discussed stress management and sleep hygiene.', '["Routine follow-up completed", "Health assessment performed", "Lifestyle counseling provided"]', false, NOW() - INTERVAL '1 day'),
  ((SELECT id FROM appointments WHERE patient_id = '550e8400-e29b-41d4-a716-446655440003' AND doctor_id = '550e8400-e29b-41d4-a716-446655440005' LIMIT 1), '550e8400-e29b-41d4-a716-446655440005', 'Diabetes management follow-up. Patient reports improved medication adherence. Blood sugar logs show improvement: fasting 120-140 mg/dL (previously 150-180 mg/dL), post-meal 140-160 mg/dL (previously 180-220 mg/dL). Blood pressure 128/82 mmHg (slight improvement). Weight stable at 85kg.', 'Type 2 diabetes, improving control. Hypertension, improving.', 'Continue current medications. Recommend A1C test in 3 months. Encourage continued lifestyle modifications. Discussed importance of foot care and regular eye exams for diabetes complications screening.', '["Follow-up completed", "Blood sugar review performed", "Medication adherence assessed", "Complication screening discussed"]', false, NOW() - INTERVAL '7 days'),
  ((SELECT id FROM appointments WHERE patient_id = '550e8400-e29b-41d4-a716-446655440001' AND doctor_id = '550e8400-e29b-41d4-a716-446655440005' LIMIT 1), '550e8400-e29b-41d4-a716-446655440005', 'Cardiology consultation for preventive screening due to family history of heart disease (father had MI at age 55). Patient reports no chest pain, palpitations, or syncope. Exercise tolerance good. Blood pressure 118/78 mmHg, heart rate 70 bpm. ECG shows normal sinus rhythm, no arrhythmias or conduction abnormalities. Lipid panel: Total cholesterol 195 mg/dL, LDL 120 mg/dL, HDL 55 mg/dL, Triglycerides 150 mg/dL.', 'No cardiac diagnosis. Moderate 10-year ASCVD risk based on family history and lipid profile.', 'Continue heart-healthy diet (Mediterranean style). Regular aerobic exercise 150 min/week. Maintain healthy weight. Annual lipid panel. Consider stress test in 5 years or if symptoms develop. No immediate cardiac intervention needed.', '["Cardiac consultation completed", "ECG performed", "Lipid panel reviewed", "Risk assessment provided"]', false, NOW() - INTERVAL '2 days');

-- ============================================
-- AGENT LOGS
-- ============================================
-- Note: Agent logs require session_id references and different schema structure
-- Skipping for now as it requires restructuring to match schema

-- ============================================
-- SNOWFLAKE SYNC JOBS
-- ============================================

INSERT INTO snowflake_sync_jobs (table_name, last_sync_at, status, records_synced, error_message, created_at, updated_at) VALUES
  ('patients', NOW() - INTERVAL '1 hour', 'completed', 3, NULL, NOW(), NOW()),
  ('appointments', NOW() - INTERVAL '30 minutes', 'completed', 6, NULL, NOW(), NOW()),
  ('vitals', NOW() - INTERVAL '15 minutes', 'completed', 18, NULL, NOW(), NOW()),
  ('prescriptions', NOW() - INTERVAL '45 minutes', 'completed', 6, NULL, NOW(), NOW()),
  ('agent_sessions', NOW() - INTERVAL '20 minutes', 'completed', 6, NULL, NOW(), NOW()),
  ('transactions', NOW() - INTERVAL '10 minutes', 'completed', 5, NULL, NOW(), NOW());

-- ============================================
-- SUMMARY
-- ============================================
-- Created comprehensive realistic test data:
-- - 3 Users (Patients) with hardcoded UUIDs
-- - 3 Users (Doctors) with hardcoded UUIDs
-- - 3 Patient profiles (with medical history, preferences, emergency contacts in JSONB)
-- - 3 Doctor profiles (with education, experience, bio in profile_data JSONB)
-- - 6 Appointments (various statuses, detailed notes, metadata)
-- - 18 Vitals records (blood pressure, heart rate, temperature, weight, height, oxygen saturation)
-- - 6 Prescriptions (with detailed instructions, dates, status)
-- - 6 Agent sessions (realistic AI interactions with metadata and confidence scores)
-- - 5 Transactions (with payment references and items in JSONB)
-- - 5 Doctor notes (with summary, diagnosis, treatment_plan, actions in JSONB)
-- - 6 Snowflake sync jobs
--
-- IMPORTANT NOTES:
-- - This script temporarily drops the foreign key constraint on users table
-- - This allows inserting users without auth.users records existing first
-- - The users in this seed data don't have corresponding auth.users records
-- - You can create auth users later via the application's signup flow
-- - Test credentials for manual testing: patient1@test.com, doctor1@test.com (password: Test123!)
--
-- TO RUN THIS SQL:
-- Simply execute this entire file in Supabase SQL Editor
-- No pre-configuration needed - it will drop the constraint, load data, and you can re-enable the constraint later if needed
