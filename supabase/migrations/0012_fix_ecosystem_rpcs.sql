-- Catalyst Migration 0012: Fix Public Admissions RPCs against exact schema columns
CREATE OR REPLACE FUNCTION public.list_public_admission_programs(p_college_code text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_college record;
  v_cs record;
  v_programs jsonb;
BEGIN
  SELECT id, name, code INTO v_college
  FROM public.colleges
  WHERE lower(code) = lower(trim(p_college_code)) AND deleted_at IS NULL
  LIMIT 1;
  IF v_college IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'error', 'College code not found or inactive');
  END IF;

  SELECT * INTO v_cs FROM public.college_settings WHERE college_id = v_college.id;
  IF COALESCE(v_cs.status, 'active') <> 'active'
     OR COALESCE(v_cs.admissions_enabled, true) = false
     OR COALESCE(v_cs.maintenance_enabled, false) = true THEN
    RETURN jsonb_build_object('ok', false, 'error', 'Admissions portal is currently closed for this college');
  END IF;

  SELECT COALESCE(jsonb_agg(jsonb_build_object(
    'id', id,
    'name', name,
    'code', code,
    'duration_years', duration_years,
    'total_semesters', total_semesters
  )), '[]'::jsonb)
  INTO v_programs
  FROM public.programs WHERE college_id = v_college.id;

  RETURN jsonb_build_object(
    'ok', true,
    'college', jsonb_build_object('id', v_college.id, 'name', v_college.name, 'code', v_college.code),
    'programs', v_programs
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.submit_public_admission(
  p_college_code text,
  p_program_id uuid,
  p_applicant_name text,
  p_email text,
  p_phone text,
  p_dob date DEFAULT NULL,
  p_guardian_name text DEFAULT NULL,
  p_guardian_phone text DEFAULT NULL,
  p_previous_institution text DEFAULT NULL,
  p_qualifying_exam_pct numeric DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_college_id uuid;
  v_cs record;
  v_app_no text;
  v_id uuid;
BEGIN
  SELECT id INTO v_college_id
  FROM public.colleges
  WHERE lower(code) = lower(trim(p_college_code)) AND deleted_at IS NULL
  LIMIT 1;
  IF v_college_id IS NULL THEN
    RAISE EXCEPTION 'Invalid or inactive college code' USING ERRCODE = 'P0002';
  END IF;

  SELECT * INTO v_cs FROM public.college_settings WHERE college_id = v_college_id;
  IF COALESCE(v_cs.status, 'active') <> 'active'
     OR COALESCE(v_cs.admissions_enabled, true) = false
     OR COALESCE(v_cs.maintenance_enabled, false) = true THEN
    RAISE EXCEPTION 'Admissions closed' USING ERRCODE = 'P0001';
  END IF;

  v_app_no := 'ADM-' || to_char(now(), 'YYYY') || '-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 6));

  INSERT INTO public.admission_applications (
    college_id, program_id, application_no, applicant_name, email, phone, dob,
    guardian_name, guardian_phone, previous_institution, qualifying_exam_pct
  ) VALUES (
    v_college_id, p_program_id, v_app_no, trim(p_applicant_name), lower(trim(p_email)), trim(p_phone), p_dob,
    p_guardian_name, p_guardian_phone, p_previous_institution, p_qualifying_exam_pct
  ) RETURNING id INTO v_id;

  INSERT INTO public.domain_events (college_id, event_type, payload_json)
  VALUES (v_college_id, 'admission.submitted', jsonb_build_object(
    'application_id', v_id,
    'application_no', v_app_no,
    'applicant_name', trim(p_applicant_name)
  ));

  RETURN jsonb_build_object('ok', true, 'id', v_id, 'application_no', v_app_no, 'status', 'submitted');
END;
$$;
