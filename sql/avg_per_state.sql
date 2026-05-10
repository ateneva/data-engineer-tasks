CREATE OR REPLACE VIEW avg_per_state
AS
SELECT
	job_title,
	job_description,
	salary_estimate,
	min_salary,
	max_salary,
	rating,
	company_name,
	state_location,
	headquarters,
	size,
	founded,
	type_of_ownership,
	industry,
	sector,
	revenue,
	easy_apply,
	RIGHT(state_location, 2) AS state_code,

	AVG(min_salary) OVER (
		PARTITION BY RIGHT(state_location, 2)
	)                        AS avg_state_min_salary,

	AVG(max_salary) OVER (
		PARTITION BY RIGHT(state_location, 2)
	)                        AS avg_state_max_salary
FROM salary
