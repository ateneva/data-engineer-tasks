--
-- View structure for view `customer_list`
--

CREATE OR REPLACE VIEW customer_list
AS
SELECT
	cu.customer_id                           AS id,
	a.address,
	a.postal_code                            AS zip_code,
	a.phone,
	city.city,
	country.country,
	cu.store_id,
	CONCAT(cu.first_name, ' ', cu.last_name) AS staff_name,
	IF(cu.is_active, 'active', '')           AS notes
FROM customer AS cu
	INNER JOIN address AS a
		ON cu.address_id = a.address_id
	INNER JOIN city ON a.city_id = city.city_id
	INNER JOIN country
		ON city.country_id = country.country_id;

--
-- View structure for view `film_list`
--

CREATE OR REPLACE VIEW film_list
AS
SELECT
	film.film_id,
	film.title,
	film.title_description,
	category.category_name,
	film.rental_rate,
	film.movie_length,
	film.rating,
	GROUP_CONCAT(
		CONCAT(actor.first_name, _utf8mb4 ' ', actor.last_name) separator ', '
	) AS actors
FROM category
	LEFT JOIN film_category
		ON category.category_id = film_category.category_id
	LEFT JOIN film
		ON film_category.film_id = film.film_id
	INNER JOIN film_actor ON film.film_id = film_actor.film_id
	INNER JOIN actor ON film_actor.actor_id = actor.actor_id;

--
-- View structure for view `nicer_but_slower_film_list`
--

CREATE OR REPLACE VIEW nicer_but_slower_film_list
AS
SELECT
	film.film_id,
	film.title,
	film.title_description,
	category.category_name,
	film.rental_rate,
	film.movie_length,
	film.rating,
	GROUP_CONCAT(CONCAT(CONCAT(
		UCASE(SUBSTR(actor.first_name, 1, 1)),
		LCASE(SUBSTR(actor.first_name, 2, LENGTH(actor.first_name))), _utf8mb4 ' ',
		CONCAT(
			UCASE(SUBSTR(actor.last_name, 1, 1)),
			LCASE(SUBSTR(actor.last_name, 2, LENGTH(actor.last_name)))
		)
	)) separator ', ') AS actors
FROM category
	LEFT JOIN film_category
		ON category.category_id = film_category.category_id
	LEFT JOIN film
		ON film_category.film_id = film.film_id
	INNER JOIN film_actor ON film.film_id = film_actor.film_id
	INNER JOIN actor
		ON film_actor.actor_id = actor.actor_id;

--
-- View structure for view `staff_list`
--

CREATE OR REPLACE VIEW staff_list
AS
SELECT
	s.staff_id                                      AS id,
	a.address,
	a.postal_code                                   AS zip_code,
	a.phone,
	city.city,
	country.country,
	s.store_id,
	CONCAT(s.first_name, _utf8mb4 ' ', s.last_name) AS staff_name
FROM staff AS s
	INNER JOIN address AS a
		ON s.address_id = a.address_id
	INNER JOIN city
		ON a.city_id = city.city_id
	INNER JOIN country
		ON city.country_id = country.country_id;

--
-- View structure for view `sales_by_store`
--

CREATE OR REPLACE VIEW sales_by_store
AS
SELECT
	CONCAT(c.city, _utf8mb4 ',', cy.country)        AS store,
	CONCAT(m.first_name, _utf8mb4 ' ', m.last_name) AS manager,
	SUM(p.amount)                                   AS total_sales
FROM payment AS p
	INNER JOIN rental AS r
		ON p.rental_id = r.rental_id
	INNER JOIN inventory AS i
		ON r.inventory_id = i.inventory_id
	INNER JOIN store AS s
		ON i.store_id = s.store_id
	INNER JOIN address AS a
		ON s.address_id = a.address_id
	INNER JOIN city AS c
		ON a.city_id = c.city_id
	INNER JOIN country AS cy
		ON c.country_id = cy.country_id
	INNER JOIN staff AS m
		ON s.manager_staff_id = m.staff_id;

--
-- View structure for view `sales_by_film_category`
--
-- Note that total sales will add up to >100% because
-- some titles belong to more than 1 category
--

CREATE OR REPLACE VIEW sales_by_film_category
AS
SELECT
	c.category_name AS category,
	SUM(p.amount)   AS total_sales
FROM payment AS p
	INNER JOIN rental AS r
		ON p.rental_id = r.rental_id
	INNER JOIN inventory AS i
		ON r.inventory_id = i.inventory_id
	INNER JOIN film AS f
		ON i.film_id = f.film_id
	INNER JOIN film_category AS fc
		ON f.film_id = fc.film_id
	INNER JOIN category AS c
		ON fc.category_id = c.category_id;

--
-- View structure for view `actor_info`
--

CREATE DEFINER = CURRENT_USER SQL SECURITY INVOKER VIEW actor_info_view
AS
SELECT
	a.actor_id,
	a.first_name,
	a.last_name,
	GROUP_CONCAT(DISTINCT CONCAT(
		c.category_name, ': ',
		(
			SELECT GROUP_CONCAT(f.title ORDER BY f.title separator ', ')
			FROM dvd.film AS f
				INNER JOIN dvd.film_category AS fc
					ON f.film_id = fc.film_id
				INNER JOIN dvd.film_actor AS fa
					ON f.film_id = fa.film_id
			WHERE
				fc.category_id = c.category_id
				AND fa.actor_id = a.actor_id
		)
	)
	ORDER BY c.category_name separator '; ')
		AS film_info
FROM dvd.actor AS a
	LEFT JOIN dvd.film_actor AS fa
		ON a.actor_id = fa.actor_id
	LEFT JOIN dvd.film_category AS fc
		ON fa.film_id = fc.film_id
	LEFT JOIN dvd.category AS c
		ON fc.category_id = c.category_id;
