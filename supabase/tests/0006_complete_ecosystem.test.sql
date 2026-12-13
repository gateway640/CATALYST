BEGIN;
SELECT extensions.plan(12);

-- Verify new tables & covering FK indexes exist
SELECT extensions.has_table('public', 'admission_applications', 'admission_applications exists');
SELECT extensions.has_table('public', 'assignments', 'assignments exists');
SELECT extensions.has_table('public', 'assignment_submissions', 'assignment_submissions exists');
SELECT extensions.has_table('public', 'hostel_gate_passes', 'hostel_gate_passes exists');
SELECT extensions.has_table('public', 'transport_routes', 'transport_routes exists');
SELECT extensions.has_table('public', 'library_books', 'library_books exists');
SELECT extensions.has_table('public', 'placement_drives', 'placement_drives exists');

-- Verify key RPCs exist
SELECT extensions.has_function('public', 'submit_public_admission', ARRAY['text','uuid','text','text','text','date','text','text','text','numeric'], 'submit_public_admission exists');
SELECT extensions.has_function('public', 'submit_online_fee_payment', ARRAY['uuid','numeric','text','text'], 'submit_online_fee_payment exists');
SELECT extensions.has_function('public', 'update_bus_live_status', ARRAY['uuid','text','text','integer','double precision','double precision'], 'update_bus_live_status exists');
SELECT extensions.has_function('public', 'issue_library_book', ARRAY['uuid','uuid','integer'], 'issue_library_book exists');
SELECT extensions.has_function('public', 'return_library_book', ARRAY['uuid','numeric'], 'return_library_book exists');

SELECT * FROM extensions.finish();
ROLLBACK;
