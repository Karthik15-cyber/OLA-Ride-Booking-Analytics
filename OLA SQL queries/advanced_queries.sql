-- =====================================================

-- OLA Ride Booking Analytics

-- 04_advanced_queries.sql

-- Advanced SQL (CTEs, Window Functions, Ranking)

-- =====================================================


-- 23. Vehicle types with above-average successful-ride revenue

SELECT
    vehicle_type,
    SUM(booking_value) AS revenue
FROM bookings
WHERE booking_status = 'Success'
GROUP BY vehicle_type
HAVING SUM(booking_value) > (
    SELECT AVG(vehicle_revenue)
    FROM (
        SELECT
            SUM(booking_value) AS vehicle_revenue
        FROM bookings
        WHERE booking_status = 'Success'
        GROUP BY vehicle_type
    ) AS revenue_by_vehicle
)
ORDER BY revenue DESC;


-- 24. Rank vehicle types by successful-ride revenue

WITH ranking_vehicle AS (
    SELECT
        vehicle_type,
        SUM(booking_value) AS revenue,
        RANK() OVER (ORDER BY SUM(booking_value) DESC) AS rnk
    FROM bookings
    WHERE booking_status = 'Success'
    GROUP BY vehicle_type
)
SELECT
    vehicle_type,
    revenue,
    rnk
FROM ranking_vehicle
ORDER BY rnk, vehicle_type;


-- 25. Top 10 customers ranked by successful-ride spending

WITH customer_spending AS (
    SELECT
        customer_id,
        SUM(booking_value) AS total_spending,
        DENSE_RANK() OVER (
            ORDER BY SUM(booking_value) DESC
        ) AS spending_rank
    FROM bookings
    WHERE booking_status = 'Success'
    GROUP BY customer_id
)
SELECT
    customer_id,
    total_spending,
    spending_rank
FROM customer_spending
WHERE spending_rank <= 10
ORDER BY spending_rank, customer_id;


-- 26. Show all successful bookings tied within the top 5 booking-value ranks

WITH booking_rank AS (
    SELECT
        booking_id,
        customer_id,
        vehicle_type,
        booking_value,
        DENSE_RANK() OVER (ORDER BY booking_value DESC) AS booking_value_rank
    FROM bookings
    WHERE booking_status = 'Success'
)
SELECT
    booking_id,
    customer_id,
    vehicle_type,
    booking_value,
    booking_value_rank
FROM booking_rank
WHERE booking_value_rank <= 5
ORDER BY booking_value_rank, booking_id;


-- 29. Revenue contribution of each vehicle type

SELECT
    vehicle_type,
    SUM(booking_value) AS revenue,
    ROUND(
        SUM(booking_value) * 100.0 / SUM(SUM(booking_value)) OVER (),
        2
    ) AS revenue_percentage
FROM bookings
WHERE booking_status = 'Success'
GROUP BY vehicle_type
ORDER BY revenue DESC, vehicle_type;


-- 31. Top 3 highest-value successful bookings within each vehicle type

WITH ranked_bookings AS (
    SELECT
        booking_id,
        customer_id,
        vehicle_type,
        booking_value,
        ROW_NUMBER() OVER (
            PARTITION BY vehicle_type
            ORDER BY booking_value DESC, booking_id
        ) AS booking_rank
    FROM bookings
    WHERE booking_status = 'Success'
)
SELECT
    booking_id,
    customer_id,
    vehicle_type,
    booking_value,
    booking_rank
FROM ranked_bookings
WHERE booking_rank <= 3
ORDER BY vehicle_type, booking_rank;
