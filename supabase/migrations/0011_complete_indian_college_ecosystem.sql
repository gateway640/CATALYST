-- Catalyst Migration 0011: Complete Indian College Ecosystem
-- Covers Admissions Portal, Course Registration, Syllabus Progress, Assignments & Materials,
-- Mentoring, Document Requests, Grievance Helpdesk, Anonymous Surveys, Exam Seating & Invigilation,
-- Backlogs, Hostel & QR Gate Passes & Mess, Transport & Live Bus Tracking, Library Circulation,
-- Clubs, Events, Placements, Scholarships, Student Online Fee Payment, and Feature Flags.

-- 1. Extend college_settings feature flags
ALTER TABLE public.college_settings
  ADD COLUMN IF NOT EXISTS admissions_enabled boolean NOT NULL DEFAULT true,
  ADD COLUMN IF NOT EXISTS hostel_enabled boolean NOT NULL DEFAULT true,
  ADD COLUMN IF NOT EXISTS transport_enabled boolean NOT NULL DEFAULT true,
  ADD COLUMN IF NOT EXISTS library_enabled boolean NOT NULL DEFAULT true,
  ADD COLUMN IF NOT EXISTS placements_enabled boolean NOT NULL DEFAULT true;

-- 2. Admissions Portal
CREATE TABLE IF NOT EXISTS public.admission_applications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  program_id uuid REFERENCES public.programs(id) ON DELETE SET NULL,
  academic_year_id uuid REFERENCES public.academic_years(id) ON DELETE SET NULL,
  application_no text NOT NULL,
  applicant_name text NOT NULL CHECK (char_length(applicant_name) BETWEEN 2 AND 150),
  email text NOT NULL,
  phone text NOT NULL,
  dob date,
  gender text,
  guardian_name text,
  guardian_phone text,
  previous_institution text,
  qualifying_exam_pct numeric(5,2),
  entrance_score numeric(7,2),
  category text DEFAULT 'general',
  address text,
  status text NOT NULL DEFAULT 'submitted' CHECK (status IN ('submitted','shortlisted','allotted','admitted','rejected','waitlisted')),
  remarks text,
  allotted_section_id uuid REFERENCES public.sections(id) ON DELETE SET NULL,
  converted_student_id uuid REFERENCES public.students(id) ON DELETE SET NULL,
  reviewed_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  reviewed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (college_id, application_no)
);

-- 3. Course Registration, Syllabus Progress, Materials, Assignments & Mentoring
CREATE TABLE IF NOT EXISTS public.course_registrations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  student_id uuid NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
  term_id uuid NOT NULL REFERENCES public.terms(id) ON DELETE CASCADE,
  subject_id uuid NOT NULL REFERENCES public.subjects(id) ON DELETE CASCADE,
  registration_type text NOT NULL DEFAULT 'core' CHECK (registration_type IN ('core','elective','open_elective','audit','backlog')),
  status text NOT NULL DEFAULT 'registered' CHECK (status IN ('registered','approved','dropped')),
  approved_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (student_id, term_id, subject_id)
);

CREATE TABLE IF NOT EXISTS public.syllabus_progress (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  teaching_assignment_id uuid NOT NULL REFERENCES public.teaching_assignments(id) ON DELETE CASCADE,
  syllabus_unit_id uuid NOT NULL REFERENCES public.syllabus_units(id) ON DELETE CASCADE,
  status text NOT NULL DEFAULT 'not_started' CHECK (status IN ('not_started','in_progress','completed')),
  completed_hours numeric(5,1) NOT NULL DEFAULT 0,
  last_covered_topic text,
  updated_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (teaching_assignment_id, syllabus_unit_id)
);

CREATE TABLE IF NOT EXISTS public.study_materials (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  subject_id uuid NOT NULL REFERENCES public.subjects(id) ON DELETE CASCADE,
  section_id uuid REFERENCES public.sections(id) ON DELETE SET NULL,
  uploaded_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  title text NOT NULL CHECK (char_length(title) BETWEEN 2 AND 180),
  description text,
  material_type text NOT NULL DEFAULT 'notes' CHECK (material_type IN ('notes','slides','video_link','lab_manual','reference')),
  storage_path text,
  external_url text,
  unit_no integer,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.assignments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  subject_id uuid NOT NULL REFERENCES public.subjects(id) ON DELETE CASCADE,
  section_id uuid NOT NULL REFERENCES public.sections(id) ON DELETE CASCADE,
  faculty_id uuid REFERENCES public.faculty(id) ON DELETE SET NULL,
  created_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  title text NOT NULL CHECK (char_length(title) BETWEEN 2 AND 180),
  instructions text,
  due_at timestamptz NOT NULL,
  max_marks numeric(6,2) NOT NULL DEFAULT 20,
  attachment_path text,
  is_published boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.assignment_submissions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  assignment_id uuid NOT NULL REFERENCES public.assignments(id) ON DELETE CASCADE,
  student_id uuid NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
  submission_text text,
  attachment_path text,
  submitted_at timestamptz NOT NULL DEFAULT now(),
  marks_awarded numeric(6,2),
  feedback text,
  graded_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  graded_at timestamptz,
  status text NOT NULL DEFAULT 'submitted' CHECK (status IN ('submitted','graded','late','returned')),
  UNIQUE (assignment_id, student_id)
);

CREATE TABLE IF NOT EXISTS public.mentor_groups (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  faculty_id uuid NOT NULL REFERENCES public.faculty(id) ON DELETE CASCADE,
  student_id uuid NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
  academic_year_id uuid REFERENCES public.academic_years(id) ON DELETE SET NULL,
  notes text,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (college_id, faculty_id, student_id)
);

CREATE TABLE IF NOT EXISTS public.mentor_meetings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  mentor_group_id uuid NOT NULL REFERENCES public.mentor_groups(id) ON DELETE CASCADE,
  meeting_date date NOT NULL DEFAULT CURRENT_DATE,
  summary text NOT NULL,
  action_items text,
  created_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- 4. Student Services & Indian Exam Cell
CREATE TABLE IF NOT EXISTS public.document_requests (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  student_id uuid NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
  document_type text NOT NULL CHECK (document_type IN ('bonafide','transfer_certificate','study_conduct','custodian','fee_structure','migration')),
  purpose text NOT NULL,
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','approved','issued','rejected')),
  admin_remark text,
  issued_certificate_id uuid REFERENCES public.issued_certificates(id) ON DELETE SET NULL,
  processed_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.helpdesk_tickets (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  requester_profile_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  category text NOT NULL CHECK (category IN ('academics','exams','fees','hostel','transport','it','general')),
  subject text NOT NULL CHECK (char_length(subject) BETWEEN 3 AND 160),
  description text NOT NULL,
  priority text NOT NULL DEFAULT 'normal' CHECK (priority IN ('low','normal','high','urgent')),
  status text NOT NULL DEFAULT 'open' CHECK (status IN ('open','in_progress','resolved','closed')),
  assigned_to uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  resolution_note text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.feedback_surveys (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  title text NOT NULL,
  target_role text NOT NULL DEFAULT 'student' CHECK (target_role IN ('student','faculty','all')),
  subject_id uuid REFERENCES public.subjects(id) ON DELETE SET NULL,
  faculty_id uuid REFERENCES public.faculty(id) ON DELETE SET NULL,
  questions_json jsonb NOT NULL DEFAULT '[]'::jsonb,
  is_active boolean NOT NULL DEFAULT true,
  closes_at timestamptz,
  created_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.feedback_responses (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  survey_id uuid NOT NULL REFERENCES public.feedback_surveys(id) ON DELETE CASCADE,
  respondent_hash text NOT NULL,
  answers_json jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (survey_id, respondent_hash)
);

CREATE TABLE IF NOT EXISTS public.exam_seating_allocations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  exam_subject_id uuid NOT NULL REFERENCES public.exam_subjects(id) ON DELETE CASCADE,
  room_id uuid NOT NULL REFERENCES public.rooms(id) ON DELETE CASCADE,
  student_id uuid NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
  seat_number text NOT NULL,
  bench_code text,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (exam_subject_id, student_id),
  UNIQUE (exam_subject_id, room_id, seat_number)
);

CREATE TABLE IF NOT EXISTS public.invigilation_duties (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  exam_subject_id uuid NOT NULL REFERENCES public.exam_subjects(id) ON DELETE CASCADE,
  room_id uuid NOT NULL REFERENCES public.rooms(id) ON DELETE CASCADE,
  faculty_id uuid NOT NULL REFERENCES public.faculty(id) ON DELETE CASCADE,
  duty_role text NOT NULL DEFAULT 'invigilator' CHECK (duty_role IN ('chief','invigilator','reliever')),
  status text NOT NULL DEFAULT 'assigned' CHECK (status IN ('assigned','completed','swapped')),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (exam_subject_id, room_id, faculty_id)
);

CREATE TABLE IF NOT EXISTS public.backlog_registrations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  student_id uuid NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
  exam_id uuid REFERENCES public.exams(id) ON DELETE SET NULL,
  subject_id uuid NOT NULL REFERENCES public.subjects(id) ON DELETE CASCADE,
  attempt_number integer NOT NULL DEFAULT 1,
  fee_paid boolean NOT NULL DEFAULT false,
  status text NOT NULL DEFAULT 'registered' CHECK (status IN ('registered','approved','hall_ticket_issued','completed','rejected')),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (student_id, exam_id, subject_id)
);

-- 5. Hostel Ecosystem
CREATE TABLE IF NOT EXISTS public.hostels (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  name text NOT NULL,
  code text NOT NULL,
  gender_type text NOT NULL DEFAULT 'boys' CHECK (gender_type IN ('boys','girls','coed')),
  warden_name text,
  warden_phone text,
  total_capacity integer NOT NULL DEFAULT 100,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (college_id, code)
);

CREATE TABLE IF NOT EXISTS public.hostel_rooms (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  hostel_id uuid NOT NULL REFERENCES public.hostels(id) ON DELETE CASCADE,
  room_number text NOT NULL,
  floor_no integer NOT NULL DEFAULT 1,
  capacity integer NOT NULL DEFAULT 2,
  room_type text NOT NULL DEFAULT 'non_ac' CHECK (room_type IN ('non_ac','ac','single','dorm')),
  monthly_fee numeric(10,2) NOT NULL DEFAULT 4500,
  status text NOT NULL DEFAULT 'available' CHECK (status IN ('available','full','maintenance')),
  UNIQUE (hostel_id, room_number)
);

CREATE TABLE IF NOT EXISTS public.hostel_allocations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  hostel_id uuid NOT NULL REFERENCES public.hostels(id) ON DELETE CASCADE,
  room_id uuid NOT NULL REFERENCES public.hostel_rooms(id) ON DELETE CASCADE,
  student_id uuid NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
  bed_no text,
  from_date date NOT NULL DEFAULT CURRENT_DATE,
  to_date date,
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active','vacated')),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hostel_gate_passes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  student_id uuid NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
  hostel_id uuid REFERENCES public.hostels(id) ON DELETE SET NULL,
  pass_type text NOT NULL DEFAULT 'day_outing' CHECK (pass_type IN ('day_outing','home_visit','medical','emergency')),
  reason text NOT NULL,
  destination text NOT NULL,
  departure_at timestamptz NOT NULL,
  expected_return_at timestamptz NOT NULL,
  actual_return_at timestamptz,
  parent_notified boolean NOT NULL DEFAULT false,
  qr_token text NOT NULL DEFAULT replace(gen_random_uuid()::text, '-', ''),
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','approved','checked_out','returned','rejected')),
  decided_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  warden_remark text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hostel_mess_menus (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  hostel_id uuid REFERENCES public.hostels(id) ON DELETE SET NULL,
  day_of_week integer NOT NULL CHECK (day_of_week BETWEEN 1 AND 7),
  meal_type text NOT NULL CHECK (meal_type IN ('breakfast','lunch','snacks','dinner')),
  menu_items text NOT NULL,
  timings text,
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (college_id, day_of_week, meal_type)
);

CREATE TABLE IF NOT EXISTS public.hostel_feedback (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  student_id uuid NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
  hostel_id uuid REFERENCES public.hostels(id) ON DELETE SET NULL,
  category text NOT NULL CHECK (category IN ('mess_food','cleanliness','maintenance','wifi','security')),
  rating integer NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comment text NOT NULL,
  status text NOT NULL DEFAULT 'open' CHECK (status IN ('open','acknowledged','resolved')),
  resolution_note text,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- 6. Transport & Live Bus Tracking
CREATE TABLE IF NOT EXISTS public.transport_routes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  route_code text NOT NULL,
  route_name text NOT NULL,
  start_point text NOT NULL,
  stops_json jsonb NOT NULL DEFAULT '[]'::jsonb,
  annual_fee numeric(10,2) NOT NULL DEFAULT 18000,
  vehicle_no text,
  driver_name text,
  driver_phone text,
  trip_status text NOT NULL DEFAULT 'idle' CHECK (trip_status IN ('idle','morning_pickup','on_campus','evening_drop','delayed')),
  current_stop_name text,
  eta_minutes integer,
  current_lat double precision,
  current_lng double precision,
  last_ping_at timestamptz,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (college_id, route_code)
);

CREATE TABLE IF NOT EXISTS public.transport_allocations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  route_id uuid NOT NULL REFERENCES public.transport_routes(id) ON DELETE CASCADE,
  student_id uuid NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
  boarding_stop text NOT NULL,
  pass_number text NOT NULL,
  valid_until date,
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active','suspended','expired')),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (college_id, student_id, route_id)
);

-- 7. Library Catalog & Circulation
CREATE TABLE IF NOT EXISTS public.library_books (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  isbn text,
  title text NOT NULL,
  author text NOT NULL,
  publisher text,
  category text DEFAULT 'general',
  shelf_code text,
  total_copies integer NOT NULL DEFAULT 1 CHECK (total_copies >= 0),
  available_copies integer NOT NULL DEFAULT 1 CHECK (available_copies >= 0),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.library_issues (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  book_id uuid NOT NULL REFERENCES public.library_books(id) ON DELETE CASCADE,
  borrower_profile_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  issued_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  issued_at timestamptz NOT NULL DEFAULT now(),
  due_at timestamptz NOT NULL,
  returned_at timestamptz,
  fine_amount numeric(8,2) NOT NULL DEFAULT 0,
  status text NOT NULL DEFAULT 'issued' CHECK (status IN ('issued','returned','overdue','lost')),
  created_at timestamptz NOT NULL DEFAULT now()
);

-- 8. Campus Life: Clubs, Events, Placements & Scholarships
CREATE TABLE IF NOT EXISTS public.campus_clubs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  name text NOT NULL,
  category text DEFAULT 'technical',
  description text,
  coordinator_faculty_id uuid REFERENCES public.faculty(id) ON DELETE SET NULL,
  meeting_schedule text,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.campus_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  club_id uuid REFERENCES public.campus_clubs(id) ON DELETE SET NULL,
  title text NOT NULL,
  event_type text NOT NULL DEFAULT 'workshop' CHECK (event_type IN ('hackathon','workshop','seminar','cultural','sports','fest')),
  venue text,
  start_at timestamptz NOT NULL,
  end_at timestamptz NOT NULL,
  max_participants integer,
  description text,
  registration_open boolean NOT NULL DEFAULT true,
  created_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.event_registrations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  event_id uuid NOT NULL REFERENCES public.campus_events(id) ON DELETE CASCADE,
  profile_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  attendance_marked boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (event_id, profile_id)
);

CREATE TABLE IF NOT EXISTS public.placement_drives (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  company_name text NOT NULL,
  role_title text NOT NULL,
  package_lpa text,
  location text,
  min_cgpa numeric(4,2) NOT NULL DEFAULT 0,
  max_backlogs integer NOT NULL DEFAULT 0,
  eligible_branches text[] DEFAULT ARRAY['ALL']::text[],
  drive_date date NOT NULL,
  registration_deadline timestamptz,
  description text,
  status text NOT NULL DEFAULT 'open' CHECK (status IN ('open','shortlisting','completed','cancelled')),
  created_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.placement_applications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  drive_id uuid NOT NULL REFERENCES public.placement_drives(id) ON DELETE CASCADE,
  student_id uuid NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
  resume_url text,
  cgpa_snapshot numeric(4,2),
  status text NOT NULL DEFAULT 'applied' CHECK (status IN ('applied','shortlisted','interview','selected','rejected')),
  applied_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (drive_id, student_id)
);

CREATE TABLE IF NOT EXISTS public.scholarships (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  name text NOT NULL,
  provider text NOT NULL DEFAULT 'institutional' CHECK (provider IN ('government','institutional','merit','alumni')),
  amount numeric(10,2) NOT NULL,
  eligibility_criteria text,
  deadline date,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.scholarship_applications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  scholarship_id uuid NOT NULL REFERENCES public.scholarships(id) ON DELETE CASCADE,
  student_id uuid NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
  statement text NOT NULL,
  annual_family_income numeric(12,2),
  status text NOT NULL DEFAULT 'submitted' CHECK (status IN ('submitted','verified','approved','disbursed','rejected')),
  reviewer_remark text,
  reviewed_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (scholarship_id, student_id)
);

-- 9. Covering FK & Filter Indexes (Zero unindexed FKs)
CREATE INDEX IF NOT EXISTS idx_adm_app_college_status ON public.admission_applications(college_id, status);
CREATE INDEX IF NOT EXISTS idx_adm_app_program ON public.admission_applications(program_id);
CREATE INDEX IF NOT EXISTS idx_adm_app_year ON public.admission_applications(academic_year_id);
CREATE INDEX IF NOT EXISTS idx_adm_app_section ON public.admission_applications(allotted_section_id);
CREATE INDEX IF NOT EXISTS idx_adm_app_student ON public.admission_applications(converted_student_id);
CREATE INDEX IF NOT EXISTS idx_adm_app_reviewer ON public.admission_applications(reviewed_by);

CREATE INDEX IF NOT EXISTS idx_course_reg_college ON public.course_registrations(college_id);
CREATE INDEX IF NOT EXISTS idx_course_reg_term ON public.course_registrations(term_id);
CREATE INDEX IF NOT EXISTS idx_course_reg_subj ON public.course_registrations(subject_id);
CREATE INDEX IF NOT EXISTS idx_course_reg_approver ON public.course_registrations(approved_by);

CREATE INDEX IF NOT EXISTS idx_syl_prog_college ON public.syllabus_progress(college_id);
CREATE INDEX IF NOT EXISTS idx_syl_prog_unit ON public.syllabus_progress(syllabus_unit_id);
CREATE INDEX IF NOT EXISTS idx_syl_prog_upd_by ON public.syllabus_progress(updated_by);

CREATE INDEX IF NOT EXISTS idx_study_mat_college_subj ON public.study_materials(college_id, subject_id);
CREATE INDEX IF NOT EXISTS idx_study_mat_subj ON public.study_materials(subject_id);
CREATE INDEX IF NOT EXISTS idx_study_mat_section ON public.study_materials(section_id);
CREATE INDEX IF NOT EXISTS idx_study_mat_upl_by ON public.study_materials(uploaded_by);

CREATE INDEX IF NOT EXISTS idx_assign_college_sec ON public.assignments(college_id, section_id);
CREATE INDEX IF NOT EXISTS idx_assign_subj ON public.assignments(subject_id);
CREATE INDEX IF NOT EXISTS idx_assign_sec ON public.assignments(section_id);
CREATE INDEX IF NOT EXISTS idx_assign_fac ON public.assignments(faculty_id);
CREATE INDEX IF NOT EXISTS idx_assign_created_by ON public.assignments(created_by);

CREATE INDEX IF NOT EXISTS idx_assign_sub_college ON public.assignment_submissions(college_id);
CREATE INDEX IF NOT EXISTS idx_assign_sub_stu ON public.assignment_submissions(student_id);
CREATE INDEX IF NOT EXISTS idx_assign_sub_grader ON public.assignment_submissions(graded_by);

CREATE INDEX IF NOT EXISTS idx_mentor_grp_fac ON public.mentor_groups(faculty_id);
CREATE INDEX IF NOT EXISTS idx_mentor_grp_stu ON public.mentor_groups(student_id);
CREATE INDEX IF NOT EXISTS idx_mentor_grp_year ON public.mentor_groups(academic_year_id);
CREATE INDEX IF NOT EXISTS idx_mentor_meet_college ON public.mentor_meetings(college_id);
CREATE INDEX IF NOT EXISTS idx_mentor_meet_grp ON public.mentor_meetings(mentor_group_id);
CREATE INDEX IF NOT EXISTS idx_mentor_meet_cr_by ON public.mentor_meetings(created_by);

CREATE INDEX IF NOT EXISTS idx_doc_req_college_stu ON public.document_requests(college_id, student_id);
CREATE INDEX IF NOT EXISTS idx_doc_req_stu ON public.document_requests(student_id);
CREATE INDEX IF NOT EXISTS idx_doc_req_cert ON public.document_requests(issued_certificate_id);
CREATE INDEX IF NOT EXISTS idx_doc_req_proc_by ON public.document_requests(processed_by);

CREATE INDEX IF NOT EXISTS idx_helpdesk_college_status ON public.helpdesk_tickets(college_id, status);
CREATE INDEX IF NOT EXISTS idx_helpdesk_req ON public.helpdesk_tickets(requester_profile_id);
CREATE INDEX IF NOT EXISTS idx_helpdesk_assg ON public.helpdesk_tickets(assigned_to);

CREATE INDEX IF NOT EXISTS idx_surveys_college ON public.feedback_surveys(college_id);
CREATE INDEX IF NOT EXISTS idx_surveys_subj ON public.feedback_surveys(subject_id);
CREATE INDEX IF NOT EXISTS idx_surveys_fac ON public.feedback_surveys(faculty_id);
CREATE INDEX IF NOT EXISTS idx_surveys_cr_by ON public.feedback_surveys(created_by);
CREATE INDEX IF NOT EXISTS idx_survey_resp_college ON public.feedback_responses(college_id);

CREATE INDEX IF NOT EXISTS idx_seating_college ON public.exam_seating_allocations(college_id);
CREATE INDEX IF NOT EXISTS idx_seating_room ON public.exam_seating_allocations(room_id);
CREATE INDEX IF NOT EXISTS idx_seating_stu ON public.exam_seating_allocations(student_id);

CREATE INDEX IF NOT EXISTS idx_invig_college ON public.invigilation_duties(college_id);
CREATE INDEX IF NOT EXISTS idx_invig_room ON public.invigilation_duties(room_id);
CREATE INDEX IF NOT EXISTS idx_invig_fac ON public.invigilation_duties(faculty_id);

CREATE INDEX IF NOT EXISTS idx_backlog_college ON public.backlog_registrations(college_id);
CREATE INDEX IF NOT EXISTS idx_backlog_exam ON public.backlog_registrations(exam_id);
CREATE INDEX IF NOT EXISTS idx_backlog_subj ON public.backlog_registrations(subject_id);

CREATE INDEX IF NOT EXISTS idx_hostel_rooms_college ON public.hostel_rooms(college_id);
CREATE INDEX IF NOT EXISTS idx_hostel_alloc_college_stu ON public.hostel_allocations(college_id, student_id);
CREATE INDEX IF NOT EXISTS idx_hostel_alloc_hostel ON public.hostel_allocations(hostel_id);
CREATE INDEX IF NOT EXISTS idx_hostel_alloc_room ON public.hostel_allocations(room_id);
CREATE INDEX IF NOT EXISTS idx_hostel_alloc_stu ON public.hostel_allocations(student_id);

CREATE INDEX IF NOT EXISTS idx_gate_pass_college_status ON public.hostel_gate_passes(college_id, status);
CREATE INDEX IF NOT EXISTS idx_gate_pass_stu ON public.hostel_gate_passes(student_id);
CREATE INDEX IF NOT EXISTS idx_gate_pass_hostel ON public.hostel_gate_passes(hostel_id);
CREATE INDEX IF NOT EXISTS idx_gate_pass_dec ON public.hostel_gate_passes(decided_by);

CREATE INDEX IF NOT EXISTS idx_mess_menu_hostel ON public.hostel_mess_menus(hostel_id);
CREATE INDEX IF NOT EXISTS idx_hostel_fb_college ON public.hostel_feedback(college_id);
CREATE INDEX IF NOT EXISTS idx_hostel_fb_stu ON public.hostel_feedback(student_id);
CREATE INDEX IF NOT EXISTS idx_hostel_fb_hostel ON public.hostel_feedback(hostel_id);

CREATE INDEX IF NOT EXISTS idx_trans_alloc_route ON public.transport_allocations(route_id);
CREATE INDEX IF NOT EXISTS idx_trans_alloc_stu ON public.transport_allocations(student_id);

CREATE INDEX IF NOT EXISTS idx_lib_books_college ON public.library_books(college_id);
CREATE INDEX IF NOT EXISTS idx_lib_issues_college_status ON public.library_issues(college_id, status);
CREATE INDEX IF NOT EXISTS idx_lib_issues_book ON public.library_issues(book_id);
CREATE INDEX IF NOT EXISTS idx_lib_issues_borr ON public.library_issues(borrower_profile_id);
CREATE INDEX IF NOT EXISTS idx_lib_issues_iss ON public.library_issues(issued_by);

CREATE INDEX IF NOT EXISTS idx_clubs_college ON public.campus_clubs(college_id);
CREATE INDEX IF NOT EXISTS idx_clubs_coord ON public.campus_clubs(coordinator_faculty_id);
CREATE INDEX IF NOT EXISTS idx_events_college ON public.campus_events(college_id);
CREATE INDEX IF NOT EXISTS idx_events_club ON public.campus_events(club_id);
CREATE INDEX IF NOT EXISTS idx_events_cr_by ON public.campus_events(created_by);
CREATE INDEX IF NOT EXISTS idx_event_reg_college ON public.event_registrations(college_id);
CREATE INDEX IF NOT EXISTS idx_event_reg_prof ON public.event_registrations(profile_id);

CREATE INDEX IF NOT EXISTS idx_place_drives_college ON public.placement_drives(college_id);
CREATE INDEX IF NOT EXISTS idx_place_drives_cr_by ON public.placement_drives(created_by);
CREATE INDEX IF NOT EXISTS idx_place_app_college ON public.placement_applications(college_id);
CREATE INDEX IF NOT EXISTS idx_place_app_stu ON public.placement_applications(student_id);

CREATE INDEX IF NOT EXISTS idx_scholarships_college ON public.scholarships(college_id);
CREATE INDEX IF NOT EXISTS idx_sch_app_college ON public.scholarship_applications(college_id);
CREATE INDEX IF NOT EXISTS idx_sch_app_stu ON public.scholarship_applications(student_id);
CREATE INDEX IF NOT EXISTS idx_sch_app_rev ON public.scholarship_applications(reviewed_by);

-- 10. Enable RLS on all new tables & create clean role policies
DO $$
DECLARE
  t text;
  all_tables text[] := ARRAY[
    'admission_applications', 'course_registrations', 'syllabus_progress', 'study_materials',
    'assignments', 'assignment_submissions', 'mentor_groups', 'mentor_meetings',
    'document_requests', 'helpdesk_tickets', 'feedback_surveys', 'feedback_responses',
    'exam_seating_allocations', 'invigilation_duties', 'backlog_registrations',
    'hostels', 'hostel_rooms', 'hostel_allocations', 'hostel_gate_passes', 'hostel_mess_menus', 'hostel_feedback',
    'transport_routes', 'transport_allocations', 'library_books', 'library_issues',
    'campus_clubs', 'campus_events', 'event_registrations',
    'placement_drives', 'placement_applications', 'scholarships', 'scholarship_applications'
  ];
BEGIN
  FOREACH t IN ARRAY all_tables LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY;', t);
    EXECUTE format('CREATE POLICY "sa_read_%s" ON public.%I FOR SELECT TO authenticated USING ((SELECT private.is_super_admin()));', t, t);
    EXECUTE format(
      'CREATE POLICY "ca_all_%s" ON public.%I FOR ALL TO authenticated
       USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND (SELECT private.is_college_admin(college_id)))
       WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND (SELECT private.is_college_admin(college_id)));',
      t, t
    );
  END LOOP;
END $$;

-- Specific Faculty / Student / Member policies
CREATE POLICY faculty_manage_syllabus_progress ON public.syllabus_progress FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty')
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');

CREATE POLICY members_select_syllabus_progress ON public.syllabus_progress FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));

CREATE POLICY staff_manage_study_materials ON public.study_materials FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty')
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');

CREATE POLICY members_select_study_materials ON public.study_materials FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));

CREATE POLICY faculty_manage_assignments ON public.assignments FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty')
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');

CREATE POLICY students_select_assignments ON public.assignments FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND is_published = true);

CREATE POLICY faculty_manage_submissions ON public.assignment_submissions FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty')
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');

CREATE POLICY students_own_submissions ON public.assignment_submissions FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND student_id = (SELECT private.current_user_student_id()))
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND student_id = (SELECT private.current_user_student_id()));

CREATE POLICY students_own_course_regs ON public.course_registrations FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND student_id = (SELECT private.current_user_student_id()))
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND student_id = (SELECT private.current_user_student_id()));

CREATE POLICY faculty_select_course_regs ON public.course_registrations FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');

CREATE POLICY faculty_manage_mentor_groups ON public.mentor_groups FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND faculty_id = (SELECT private.current_user_faculty_id()))
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND faculty_id = (SELECT private.current_user_faculty_id()));

CREATE POLICY student_select_own_mentor ON public.mentor_groups FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND student_id = (SELECT private.current_user_student_id()));

CREATE POLICY faculty_manage_mentor_meetings ON public.mentor_meetings FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty')
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');

CREATE POLICY student_select_mentor_meetings ON public.mentor_meetings FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND EXISTS (
    SELECT 1 FROM public.mentor_groups mg WHERE mg.id = mentor_group_id AND mg.student_id = (SELECT private.current_user_student_id())
  ));

CREATE POLICY students_own_doc_requests ON public.document_requests FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND student_id = (SELECT private.current_user_student_id()))
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND student_id = (SELECT private.current_user_student_id()));

CREATE POLICY members_own_helpdesk_tickets ON public.helpdesk_tickets FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND requester_profile_id = (SELECT auth.uid()))
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND requester_profile_id = (SELECT auth.uid()));

CREATE POLICY members_select_surveys ON public.feedback_surveys FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));

CREATE POLICY faculty_select_seating ON public.exam_seating_allocations FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');

CREATE POLICY students_select_own_seating ON public.exam_seating_allocations FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND student_id = (SELECT private.current_user_student_id()));

CREATE POLICY faculty_select_own_invigilation ON public.invigilation_duties FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND faculty_id = (SELECT private.current_user_faculty_id()));

CREATE POLICY students_own_backlogs ON public.backlog_registrations FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND student_id = (SELECT private.current_user_student_id()))
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND student_id = (SELECT private.current_user_student_id()));

CREATE POLICY members_select_hostels ON public.hostels FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));

CREATE POLICY members_select_hostel_rooms ON public.hostel_rooms FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));

CREATE POLICY students_own_hostel_alloc ON public.hostel_allocations FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND student_id = (SELECT private.current_user_student_id()));

CREATE POLICY students_own_gate_passes ON public.hostel_gate_passes FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND student_id = (SELECT private.current_user_student_id()))
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND student_id = (SELECT private.current_user_student_id()));

CREATE POLICY faculty_select_gate_passes ON public.hostel_gate_passes FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');

CREATE POLICY members_select_mess_menus ON public.hostel_mess_menus FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));

CREATE POLICY students_own_hostel_feedback ON public.hostel_feedback FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND student_id = (SELECT private.current_user_student_id()))
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND student_id = (SELECT private.current_user_student_id()));

CREATE POLICY members_select_transport_routes ON public.transport_routes FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));

CREATE POLICY students_own_transport_alloc ON public.transport_allocations FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND student_id = (SELECT private.current_user_student_id()));

CREATE POLICY members_select_library_books ON public.library_books FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));

CREATE POLICY borrowers_select_own_library_issues ON public.library_issues FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND borrower_profile_id = (SELECT auth.uid()));

CREATE POLICY members_select_campus_clubs ON public.campus_clubs FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));

CREATE POLICY members_select_campus_events ON public.campus_events FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));

CREATE POLICY members_own_event_regs ON public.event_registrations FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND profile_id = (SELECT auth.uid()))
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND profile_id = (SELECT auth.uid()));

CREATE POLICY members_select_placement_drives ON public.placement_drives FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));

CREATE POLICY students_own_placement_apps ON public.placement_applications FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND student_id = (SELECT private.current_user_student_id()))
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND student_id = (SELECT private.current_user_student_id()));

CREATE POLICY members_select_scholarships ON public.scholarships FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));

CREATE POLICY students_own_scholarship_apps ON public.scholarship_applications FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND student_id = (SELECT private.current_user_student_id()))
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND student_id = (SELECT private.current_user_student_id()));

-- 11. Storage buckets for study-materials and assignments
INSERT INTO storage.buckets (id, name, public)
VALUES ('study-materials', 'study-materials', false), ('assignments', 'assignments', false)
ON CONFLICT (id) DO NOTHING;

DROP POLICY IF EXISTS "college_members_read_study_materials_storage" ON storage.objects;
CREATE POLICY "college_members_read_study_materials_storage" ON storage.objects
  FOR SELECT TO authenticated
  USING (
    bucket_id IN ('study-materials','assignments')
    AND split_part(name, '/', 1) = (SELECT private.current_user_college_id()::text)
  );

DROP POLICY IF EXISTS "college_members_write_assignments_storage" ON storage.objects;
CREATE POLICY "college_members_write_assignments_storage" ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id IN ('study-materials','assignments')
    AND split_part(name, '/', 1) = (SELECT private.current_user_college_id()::text)
  );

-- 12. Business RPCs (Admissions, LMS, Online Fee Payment, Anonymous Surveys, Hostel Gate Pass, Live Bus, Library, Events, Placements)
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
  SELECT id, name, code, city, state INTO v_college
  FROM public.colleges
  WHERE lower(code) = lower(trim(p_college_code)) AND status = 'active'
  LIMIT 1;
  IF v_college IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'error', 'College code not found or inactive');
  END IF;

  SELECT * INTO v_cs FROM public.college_settings WHERE college_id = v_college.id;
  IF COALESCE(v_cs.admissions_enabled, true) = false OR COALESCE(v_cs.maintenance_enabled, false) = true THEN
    RETURN jsonb_build_object('ok', false, 'error', 'Admissions portal is currently closed for this college');
  END IF;

  SELECT COALESCE(jsonb_agg(jsonb_build_object('id', id, 'name', name, 'code', code, 'degree_level', degree_level, 'duration_years', duration_years)), '[]'::jsonb)
  INTO v_programs
  FROM public.programs WHERE college_id = v_college.id;

  RETURN jsonb_build_object('ok', true, 'college', jsonb_build_object('id', v_college.id, 'name', v_college.name, 'code', v_college.code), 'programs', v_programs);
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
  SELECT id INTO v_college_id FROM public.colleges WHERE lower(code) = lower(trim(p_college_code)) AND status = 'active';
  IF v_college_id IS NULL THEN
    RAISE EXCEPTION 'Invalid or inactive college code' USING ERRCODE = 'P0002';
  END IF;
  SELECT * INTO v_cs FROM public.college_settings WHERE college_id = v_college_id;
  IF COALESCE(v_cs.admissions_enabled, true) = false OR COALESCE(v_cs.maintenance_enabled, false) = true THEN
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

  INSERT INTO public.domain_events (college_id, event_type, entity_type, entity_id, payload)
  VALUES (v_college_id, 'admission.submitted', 'admission_applications', v_id, jsonb_build_object('application_no', v_app_no, 'applicant_name', trim(p_applicant_name)));

  RETURN jsonb_build_object('ok', true, 'id', v_id, 'application_no', v_app_no, 'status', 'submitted');
END;
$$;

CREATE OR REPLACE FUNCTION public.check_admission_status_public(
  p_college_code text,
  p_application_no text,
  p_email text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_row record;
BEGIN
  SELECT a.application_no, a.applicant_name, a.status, a.remarks, a.created_at, c.name AS college_name, p.name AS program_name
  INTO v_row
  FROM public.admission_applications a
  JOIN public.colleges c ON c.id = a.college_id
  LEFT JOIN public.programs p ON p.id = a.program_id
  WHERE lower(c.code) = lower(trim(p_college_code))
    AND upper(a.application_no) = upper(trim(p_application_no))
    AND lower(a.email) = lower(trim(p_email))
  LIMIT 1;

  IF v_row IS NULL THEN
    RETURN jsonb_build_object('found', false);
  END IF;

  RETURN jsonb_build_object(
    'found', true,
    'application_no', v_row.application_no,
    'applicant_name', v_row.applicant_name,
    'college_name', v_row.college_name,
    'program_name', v_row.program_name,
    'status', v_row.status,
    'remarks', v_row.remarks,
    'submitted_at', v_row.created_at
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.decide_admission(
  p_application_id uuid,
  p_status text,
  p_remarks text DEFAULT NULL,
  p_section_id uuid DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_app record;
BEGIN
  SELECT * INTO v_app FROM public.admission_applications WHERE id = p_application_id;
  IF v_app IS NULL THEN RAISE EXCEPTION 'Application not found' USING ERRCODE = 'P0002'; END IF;
  IF private.is_blocked_by_maintenance(v_app.college_id) OR NOT (private.is_college_admin(v_app.college_id) OR private.is_super_admin()) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  UPDATE public.admission_applications
  SET status = p_status,
      remarks = COALESCE(p_remarks, remarks),
      allotted_section_id = COALESCE(p_section_id, allotted_section_id),
      reviewed_by = (SELECT auth.uid()),
      reviewed_at = now(),
      updated_at = now()
  WHERE id = p_application_id;

  RETURN jsonb_build_object('ok', true, 'status', p_status);
END;
$$;

CREATE OR REPLACE FUNCTION public.submit_assignment(
  p_assignment_id uuid,
  p_submission_text text DEFAULT NULL,
  p_attachment_path text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_assign record;
  v_stu_id uuid := (SELECT private.current_user_student_id());
  v_status text;
  v_sub_id uuid;
BEGIN
  IF v_stu_id IS NULL THEN RAISE EXCEPTION 'Student profile required' USING ERRCODE = '42501'; END IF;
  SELECT * INTO v_assign FROM public.assignments WHERE id = p_assignment_id;
  IF v_assign IS NULL THEN RAISE EXCEPTION 'Assignment not found' USING ERRCODE = 'P0002'; END IF;
  IF private.is_blocked_by_maintenance(v_assign.college_id) THEN RAISE EXCEPTION 'Blocked' USING ERRCODE = '42501'; END IF;

  v_status := CASE WHEN now() > v_assign.due_at THEN 'late' ELSE 'submitted' END;

  INSERT INTO public.assignment_submissions (
    college_id, assignment_id, student_id, submission_text, attachment_path, submitted_at, status
  ) VALUES (
    v_assign.college_id, p_assignment_id, v_stu_id, p_submission_text, p_attachment_path, now(), v_status
  )
  ON CONFLICT (assignment_id, student_id) DO UPDATE
    SET submission_text = COALESCE(EXCLUDED.submission_text, assignment_submissions.submission_text),
        attachment_path = COALESCE(EXCLUDED.attachment_path, assignment_submissions.attachment_path),
        submitted_at = now(),
        status = v_status
  RETURNING id INTO v_sub_id;

  RETURN jsonb_build_object('ok', true, 'id', v_sub_id, 'status', v_status);
END;
$$;

CREATE OR REPLACE FUNCTION public.grade_assignment_submission(
  p_submission_id uuid,
  p_marks numeric,
  p_feedback text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_sub record;
  v_role text := (SELECT private.current_user_role());
BEGIN
  SELECT s.*, a.max_marks, a.title INTO v_sub
  FROM public.assignment_submissions s
  JOIN public.assignments a ON a.id = s.assignment_id
  WHERE s.id = p_submission_id;
  IF v_sub IS NULL THEN RAISE EXCEPTION 'Submission not found' USING ERRCODE = 'P0002'; END IF;
  IF private.is_blocked_by_maintenance(v_sub.college_id) OR v_role NOT IN ('faculty','college_admin','super_admin') THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;
  IF p_marks < 0 OR p_marks > v_sub.max_marks THEN
    RAISE EXCEPTION 'Marks out of bounds (0..%)', v_sub.max_marks USING ERRCODE = 'P0001';
  END IF;

  UPDATE public.assignment_submissions
  SET marks_awarded = p_marks,
      feedback = p_feedback,
      graded_by = (SELECT auth.uid()),
      graded_at = now(),
      status = 'graded'
  WHERE id = p_submission_id;

  RETURN jsonb_build_object('ok', true, 'marks_awarded', p_marks);
END;
$$;

-- Student Self-Pay Online Fee Transaction (UPI / Gateway Ref + Instant Official Receipt)
CREATE OR REPLACE FUNCTION public.submit_online_fee_payment(
  p_allocation_id uuid,
  p_amount numeric,
  p_payment_mode text DEFAULT 'upi',
  p_gateway_ref text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_stu_id uuid := (SELECT private.current_user_student_id());
  v_alloc record;
  v_balance numeric(10,2);
  v_new_paid numeric(10,2);
  v_net_due numeric(10,2);
  v_new_status text;
  v_receipt text;
  v_pid uuid;
BEGIN
  SELECT * INTO v_alloc FROM public.fee_allocations WHERE id = p_allocation_id;
  IF v_alloc IS NULL OR v_alloc.student_id <> v_stu_id THEN
    RAISE EXCEPTION 'Fee allocation not found for student' USING ERRCODE = '42501';
  END IF;
  IF private.is_blocked_by_maintenance(v_alloc.college_id) THEN
    RAISE EXCEPTION 'Maintenance active' USING ERRCODE = '42501';
  END IF;

  v_net_due := GREATEST(0, v_alloc.assigned_amount - v_alloc.discount_amount);
  v_balance := GREATEST(0, v_net_due - v_alloc.paid_amount);
  IF p_amount <= 0 OR p_amount > v_balance THEN
    RAISE EXCEPTION 'Amount must be between 1 and current balance (%)' , v_balance USING ERRCODE = 'P0001';
  END IF;

  v_receipt := 'ONL-' || to_char(now(), 'YYYYMMDD') || '-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 6));

  INSERT INTO public.fee_payments (
    fee_allocation_id, college_id, receipt_number, amount_paid, payment_mode, transaction_ref, collected_by, remarks
  ) VALUES (
    p_allocation_id, v_alloc.college_id, v_receipt, p_amount,
    CASE WHEN p_payment_mode IN ('upi','netbanking','card','online') THEN p_payment_mode ELSE 'online' END,
    COALESCE(NULLIF(trim(p_gateway_ref), ''), v_receipt),
    (SELECT auth.uid()),
    'Self-service student online portal payment'
  ) RETURNING id INTO v_pid;

  v_new_paid := v_alloc.paid_amount + p_amount;
  v_new_status := CASE WHEN v_new_paid >= v_net_due THEN 'paid' WHEN v_new_paid > 0 THEN 'partial' ELSE 'unpaid' END;

  UPDATE public.fee_allocations
  SET paid_amount = v_new_paid,
      status = v_new_status,
      updated_at = now()
  WHERE id = p_allocation_id;

  INSERT INTO public.notifications (college_id, user_id, category, title, body, data_json)
  VALUES (
    v_alloc.college_id, (SELECT auth.uid()), 'fees',
    'Online fee payment confirmed',
    format('Receipt %s issued for Rs %s. Remaining status: %s.', v_receipt, p_amount, upper(v_new_status)),
    jsonb_build_object('payment_id', v_pid, 'receipt_number', v_receipt)
  );

  RETURN jsonb_build_object('ok', true, 'payment_id', v_pid, 'receipt_number', v_receipt, 'status', v_new_status);
END;
$$;

CREATE OR REPLACE FUNCTION public.submit_feedback_response(
  p_survey_id uuid,
  p_answers_json jsonb
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := (SELECT auth.uid());
  v_survey record;
  v_hash text;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'Unauthorized' USING ERRCODE = '42501'; END IF;
  SELECT * INTO v_survey FROM public.feedback_surveys WHERE id = p_survey_id AND is_active = true;
  IF v_survey IS NULL THEN RAISE EXCEPTION 'Survey closed or not found' USING ERRCODE = 'P0002'; END IF;
  IF private.is_blocked_by_maintenance(v_survey.college_id) OR v_survey.college_id <> (SELECT private.current_user_college_id()) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  v_hash := encode(extensions.digest(v_survey.id::text || ':' || v_uid::text, 'sha256'), 'hex');

  INSERT INTO public.feedback_responses (college_id, survey_id, respondent_hash, answers_json)
  VALUES (v_survey.college_id, p_survey_id, v_hash, p_answers_json);

  RETURN jsonb_build_object('ok', true);
END;
$$;

CREATE OR REPLACE FUNCTION public.decide_hostel_gate_pass(
  p_pass_id uuid,
  p_status text,
  p_remark text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_pass record;
  v_role text := (SELECT private.current_user_role());
  v_stu_prof uuid;
BEGIN
  SELECT * INTO v_pass FROM public.hostel_gate_passes WHERE id = p_pass_id;
  IF v_pass IS NULL THEN RAISE EXCEPTION 'Gate pass not found' USING ERRCODE = 'P0002'; END IF;
  IF private.is_blocked_by_maintenance(v_pass.college_id) OR v_role NOT IN ('college_admin','faculty','super_admin') THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  UPDATE public.hostel_gate_passes
  SET status = p_status,
      warden_remark = COALESCE(p_remark, warden_remark),
      decided_by = (SELECT auth.uid()),
      actual_return_at = CASE WHEN p_status = 'returned' THEN now() ELSE actual_return_at END
  WHERE id = p_pass_id;

  SELECT profile_id INTO v_stu_prof FROM public.students WHERE id = v_pass.student_id;
  IF v_stu_prof IS NOT NULL THEN
    INSERT INTO public.notifications (college_id, user_id, category, title, body, data_json)
    VALUES (
      v_pass.college_id, v_stu_prof, 'hostel',
      'Hostel Gate Pass ' || upper(p_status),
      format('Your %s gate pass to %s is now %s.', v_pass.pass_type, v_pass.destination, upper(p_status)),
      jsonb_build_object('gate_pass_id', p_pass_id)
    );
  END IF;

  RETURN jsonb_build_object('ok', true, 'status', p_status);
END;
$$;

CREATE OR REPLACE FUNCTION public.update_bus_live_status(
  p_route_id uuid,
  p_trip_status text,
  p_current_stop_name text,
  p_eta_minutes integer DEFAULT NULL,
  p_lat double precision DEFAULT NULL,
  p_lng double precision DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_route record;
  v_role text := (SELECT private.current_user_role());
BEGIN
  SELECT * INTO v_route FROM public.transport_routes WHERE id = p_route_id;
  IF v_route IS NULL THEN RAISE EXCEPTION 'Route not found' USING ERRCODE = 'P0002'; END IF;
  IF private.is_blocked_by_maintenance(v_route.college_id) OR v_role NOT IN ('college_admin','faculty','super_admin') THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  UPDATE public.transport_routes
  SET trip_status = p_trip_status,
      current_stop_name = p_current_stop_name,
      eta_minutes = p_eta_minutes,
      current_lat = COALESCE(p_lat, current_lat),
      current_lng = COALESCE(p_lng, current_lng),
      last_ping_at = now()
  WHERE id = p_route_id;

  RETURN jsonb_build_object('ok', true, 'trip_status', p_trip_status, 'current_stop_name', p_current_stop_name);
END;
$$;

CREATE OR REPLACE FUNCTION public.issue_library_book(
  p_book_id uuid,
  p_borrower_profile_id uuid,
  p_days integer DEFAULT 14
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_book record;
  v_issue_id uuid;
BEGIN
  SELECT * INTO v_book FROM public.library_books WHERE id = p_book_id FOR UPDATE;
  IF v_book IS NULL THEN RAISE EXCEPTION 'Book not found' USING ERRCODE = 'P0002'; END IF;
  IF private.is_blocked_by_maintenance(v_book.college_id) OR NOT (private.is_college_admin(v_book.college_id) OR (SELECT private.current_user_role()) = 'faculty' OR private.is_super_admin()) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;
  IF v_book.available_copies <= 0 THEN
    RAISE EXCEPTION 'No copies currently available for issue' USING ERRCODE = 'P0001';
  END IF;

  UPDATE public.library_books SET available_copies = available_copies - 1 WHERE id = p_book_id;

  INSERT INTO public.library_issues (
    college_id, book_id, borrower_profile_id, issued_by, due_at
  ) VALUES (
    v_book.college_id, p_book_id, p_borrower_profile_id, (SELECT auth.uid()), now() + make_interval(days => GREATEST(1, p_days))
  ) RETURNING id INTO v_issue_id;

  RETURN jsonb_build_object('ok', true, 'issue_id', v_issue_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.return_library_book(
  p_issue_id uuid,
  p_fine_amount numeric DEFAULT 0
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_issue record;
BEGIN
  SELECT * INTO v_issue FROM public.library_issues WHERE id = p_issue_id FOR UPDATE;
  IF v_issue IS NULL THEN RAISE EXCEPTION 'Issue record not found' USING ERRCODE = 'P0002'; END IF;
  IF private.is_blocked_by_maintenance(v_issue.college_id) OR NOT (private.is_college_admin(v_issue.college_id) OR (SELECT private.current_user_role()) = 'faculty' OR private.is_super_admin()) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;
  IF v_issue.status = 'returned' THEN
    RAISE EXCEPTION 'Book already returned' USING ERRCODE = 'P0001';
  END IF;

  UPDATE public.library_issues
  SET status = 'returned',
      returned_at = now(),
      fine_amount = GREATEST(0, p_fine_amount)
  WHERE id = p_issue_id;

  UPDATE public.library_books
  SET available_copies = LEAST(total_copies, available_copies + 1)
  WHERE id = v_issue.book_id;

  RETURN jsonb_build_object('ok', true, 'fine_amount', GREATEST(0, p_fine_amount));
END;
$$;

-- Hardened grants
REVOKE ALL ON FUNCTION public.decide_admission(uuid, text, text, uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.submit_assignment(uuid, text, text) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.grade_assignment_submission(uuid, numeric, text) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.submit_online_fee_payment(uuid, numeric, text, text) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.submit_feedback_response(uuid, jsonb) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.decide_hostel_gate_pass(uuid, text, text) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.update_bus_live_status(uuid, text, text, integer, double precision, double precision) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.issue_library_book(uuid, uuid, integer) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.return_library_book(uuid, numeric) FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.list_public_admission_programs(text) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.submit_public_admission(text, uuid, text, text, text, date, text, text, text, numeric) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.check_admission_status_public(text, text, text) TO anon, authenticated;

GRANT EXECUTE ON FUNCTION public.decide_admission(uuid, text, text, uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.submit_assignment(uuid, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.grade_assignment_submission(uuid, numeric, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.submit_online_fee_payment(uuid, numeric, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.submit_feedback_response(uuid, jsonb) TO authenticated;
GRANT EXECUTE ON FUNCTION public.decide_hostel_gate_pass(uuid, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.update_bus_live_status(uuid, text, text, integer, double precision, double precision) TO authenticated;
GRANT EXECUTE ON FUNCTION public.issue_library_book(uuid, uuid, integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.return_library_book(uuid, numeric) TO authenticated;

-- Enable Realtime on live bus routes, hostel gate passes & assignments
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_publication_tables WHERE pubname = 'supabase_realtime' AND tablename = 'transport_routes') THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.transport_routes;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_publication_tables WHERE pubname = 'supabase_realtime' AND tablename = 'hostel_gate_passes') THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.hostel_gate_passes;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_publication_tables WHERE pubname = 'supabase_realtime' AND tablename = 'assignments') THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.assignments;
  END IF;
END $$;
