-- MySQL stored procedures and functions for DVD Rental database
-- Note: These are procedural SQL objects that cannot be parsed by
-- standard SQL parsers. They must be executed directly against MySQL

/*

CREATE PROCEDURE rewards_report (
    IN min_monthly_purchases TINYINT UNSIGNED
    , IN min_dollar_amount_purchased DECIMAL(10,2)
    , OUT count_rewardees INT
)
DETERMINISTIC
READS SQL DATA
SQL SECURITY DEFINER
COMMENT 'Provides a customizable report on best customers'
BEGIN

    DECLARE last_month_start DATE;
    DECLARE last_month_end DATE;

    -- Some sanity checks...
    IF min_monthly_purchases = 0 THEN
        SELECT 'Minimum monthly purchases parameter must be > 0';
        LEAVE;
    END IF;
    IF min_dollar_amount_purchased = 0.00 THEN
        SELECT
          'Minimum monthly dollar amount purchased parameter must '
          '> $0.00';
        LEAVE;
    END IF;

    -- Determine start and end time periods
    SET last_month_start = DATE_SUB(CURRENT_DATE(), INTERVAL 1 MONTH);
    SET last_month_start = STR_TO_DATE(
      CONCAT(
        YEAR(last_month_start), '-', MONTH(last_month_start), '-01'
      ),
      '%Y-%m-%d'
    );
    SET last_month_end = LAST_DAY(last_month_start);

    -- Create a temporary storage area for Customer IDs.
    CREATE TEMPORARY TABLE tmpCustomer (
      customer_id SMALLINT UNSIGNED NOT NULL PRIMARY KEY
    );

    -- Find all customers meeting the monthly purchase requirements
    INSERT INTO tmpCustomer (customer_id)
    SELECT p.customer_id
    FROM payment AS p
    WHERE DATE(p.payment_date) BETWEEN last_month_start
      AND last_month_end
    GROUP BY customer_id
    HAVING SUM(p.amount) > min_dollar_amount_purchased
    AND COUNT(customer_id) > min_monthly_purchases;

    -- Populate OUT parameter with count of found customers
    SELECT COUNT(*) FROM tmpCustomer INTO count_rewardees;

    -- Output ALL customer information of matching rewardees.
    SELECT c.*
    FROM tmpCustomer AS t
    INNER JOIN customer AS c ON t.customer_id = c.customer_id;

    -- Clean up
    DROP TABLE tmpCustomer;
END;

CREATE FUNCTION get_customer_balance(
  p_customer_id INT,
  p_effective_date DATETIME
) RETURNS DECIMAL(5,2)
    DETERMINISTIC
    READS SQL DATA
BEGIN

   DECLARE v_rentfees DECIMAL(5,2);
   DECLARE v_overfees INTEGER;
   DECLARE v_payments DECIMAL(5,2);

   SELECT IFNULL(SUM(film.rental_rate),0) INTO v_rentfees
     FROM film, inventory, rental
     WHERE film.film_id = inventory.film_id
       AND inventory.inventory_id = rental.inventory_id
       AND rental.rental_date <= p_effective_date
       AND rental.customer_id = p_customer_id;

   SELECT IFNULL(SUM(IF(
     (TO_DAYS(rental.return_date) - TO_DAYS(rental.rental_date))
       > film.rental_duration,
     ((TO_DAYS(rental.return_date) - TO_DAYS(rental.rental_date))
       - film.rental_duration),
     0
   )), 0) INTO v_overfees
     FROM rental, inventory, film
     WHERE film.film_id = inventory.film_id
       AND inventory.inventory_id = rental.inventory_id
       AND rental.rental_date <= p_effective_date
       AND rental.customer_id = p_customer_id;

   SELECT IFNULL(SUM(payment.amount), 0) INTO v_payments
     FROM payment
     WHERE payment.payment_date <= p_effective_date
     AND payment.customer_id = p_customer_id;

   RETURN v_rentfees + v_overfees - v_payments;
END;

CREATE PROCEDURE film_in_stock(
  IN p_film_id INT,
  IN p_store_id INT,
  OUT p_film_count INT
)
READS SQL DATA
BEGIN
     SELECT inventory_id
     FROM inventory
     WHERE film_id = p_film_id
     AND store_id = p_store_id
     AND inventory_in_stock(inventory_id);

     SELECT COUNT(*)
     FROM inventory
     WHERE film_id = p_film_id
     AND store_id = p_store_id
     AND inventory_in_stock(inventory_id)
     INTO p_film_count;
END;

CREATE PROCEDURE film_not_in_stock(
  IN p_film_id INT,
  IN p_store_id INT,
  OUT p_film_count INT
)
READS SQL DATA
BEGIN
     SELECT inventory_id
     FROM inventory
     WHERE film_id = p_film_id
     AND store_id = p_store_id
     AND NOT inventory_in_stock(inventory_id);

     SELECT COUNT(*)
     FROM inventory
     WHERE film_id = p_film_id
     AND store_id = p_store_id
     AND NOT inventory_in_stock(inventory_id)
     INTO p_film_count;
END;

CREATE FUNCTION inventory_held_by_customer(p_inventory_id INT)
  RETURNS INT
READS SQL DATA
BEGIN
  DECLARE v_customer_id INT;
  DECLARE EXIT HANDLER FOR NOT FOUND RETURN NULL;

  SELECT customer_id INTO v_customer_id
  FROM rental
  WHERE return_date IS NULL
  AND inventory_id = p_inventory_id;

  RETURN v_customer_id;
END;

CREATE FUNCTION inventory_in_stock(p_inventory_id INT) RETURNS BOOLEAN
READS SQL DATA
BEGIN
    DECLARE v_rentals INT;
    DECLARE v_out     INT;

    -- AN ITEM IS IN-STOCK IF THERE ARE EITHER NO ROWS IN THE rental TABLE
    -- FOR THE ITEM OR ALL ROWS HAVE return_date POPULATED

    SELECT COUNT(*) INTO v_rentals
    FROM rental
    WHERE inventory_id = p_inventory_id;

    IF v_rentals = 0 THEN
      RETURN TRUE;
    END IF;

    SELECT COUNT(rental_id) INTO v_out
    FROM inventory LEFT JOIN rental USING(inventory_id)
    WHERE inventory.inventory_id = p_inventory_id
    AND rental.return_date IS NULL;

    IF v_out > 0 THEN
      RETURN FALSE;
    ELSE
      RETURN TRUE;
    END IF;
END;

*/
