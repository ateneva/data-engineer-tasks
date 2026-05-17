SELECT
	routine_name,
	data_type AS return_type,
	is_deterministic,
	last_altered
FROM information_schema.routines
WHERE routine_schema = 'dvd';
