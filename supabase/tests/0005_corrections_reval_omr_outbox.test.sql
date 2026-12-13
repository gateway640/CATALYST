BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT plan(10);

SELECT has_index('public', 'results', 'idx_results_student', 'Covering FK index exists on results');
SELECT has_index('public', 'omr_scans', 'idx_omr_scans_student', 'Covering FK index exists on omr_scans');

SELECT has_function('public', 'request_attendance_correction', ARRAY['uuid', 'text', 'text'], 'request_attendance_correction exists');
SELECT has_function('public', 'decide_attendance_correction', ARRAY['uuid', 'text', 'text'], 'decide_attendance_correction exists');
SELECT has_function('public', 'submit_revaluation_request', ARRAY['uuid', 'text'], 'submit_revaluation_request exists');
SELECT has_function('public', 'decide_revaluation', ARRAY['uuid', 'text', 'numeric', 'text'], 'decide_revaluation exists');
SELECT has_function('public', 'discard_omr_scan', ARRAY['uuid'], 'discard_omr_scan exists');
SELECT has_function('public', 'recompute_omr_scores', ARRAY['uuid'], 'recompute_omr_scores exists');
SELECT has_function('public', 'broadcast_platform_announcement', ARRAY['text', 'text', 'uuid'], 'broadcast_platform_announcement exists');
SELECT has_function('public', 'retry_domain_event', ARRAY['uuid'], 'retry_domain_event exists');

SELECT * FROM finish();
ROLLBACK;
