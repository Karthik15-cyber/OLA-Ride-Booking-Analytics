-- =====================================================

-- OLA Ride Booking Analytics

-- 03_business_queries.sql

-- Business-Oriented SQL Analysis

-- =====================================================


/*================ BOOKING ANALYSIS ================*/


--1. What is the total number of bookings?

SELECT COUNT(*) AS total_bookings
from Bookings;


--2. How many bookings were successfully completed?

SELECT COUNT(*) AS Successful_bookings
from Bookings
where booking_status = 'Success';


--3.What percentage of bookings were successfully completed?

SELECT ROUND(
	SUM(case when booking_status = 'Success' then 1 else 0 end )*100.0
	/COUNT(*),2) AS	success_rate
FROM Bookings;


/*================ REVENUE ANALYSIS ================*/


--4.What is the total revenue?


SELECT
    COALESCE(SUM(booking_value), 0) AS total_revenue
FROM bookings
WHERE booking_status = 'Success';


--5.What is the average booking value?

SELECT ROUND(AVG(booking_value),2) AS average_booking_value
FROM bookings
WHERE booking_status='Success';


/*================ VEHICLE ANALYSIS ================*/


--6.Which vehicle type has the highest number of bookings?
WITH vehicle_bookings AS (
    SELECT
        vehicle_type,
        COUNT(*) AS bookings,
        RANK() OVER (ORDER BY COUNT(*) DESC) AS rnk
    FROM bookings
    GROUP BY vehicle_type
)

SELECT vehicle_type, bookings
FROM vehicle_bookings
WHERE rnk = 1;


--7. Which vehicle type generates the highest revenue?


with vehicle_revenue as
	(SELECT 
		vehicle_type, 
		SUM(booking_value) as revenue,
		RANK() OVER (ORDER BY SUM(booking_value) DESC) AS rnk
	FROM bookings
	WHERE booking_status='Success'
	GROUP BY vehicle_type)
	
SELECT vehicle_type,revenue
FROM vehicle_revenue
WHERE rnk = 1;


--8. What is the average booking value for each vehicle type?

SELECT vehicle_type,
       ROUND(AVG(booking_value),2) avg_booking
FROM bookings
WHERE booking_status='Success'
GROUP BY vehicle_type
ORDER BY avg_booking DESC;


/*================ CUSTOMER & DRIVER ANALYSIS ================*/


--9.Which payment method is used the most?



WITH payment_count AS (
    SELECT
        payment_method,
        COUNT(*) AS total_bookings,
        RANK() OVER (ORDER BY COUNT(*) DESC) AS payment_rank
    FROM bookings
    WHERE payment_method IS NOT NULL
      AND booking_status = 'Success'
    GROUP BY payment_method
)
SELECT
    payment_method,
    total_bookings
FROM payment_count
WHERE payment_rank = 1;


/*================ LOCATION ANALYSIS ================*/


--10.What are the top 10 pickup locations?

SELECT pickup_location,
		COUNT(*) AS bookings
FROM bookings
GROUP BY pickup_location
ORDER BY bookings DESC,pickup_location
LIMIT 10;


--11.What are the top 10 drop locations?

SELECT drop_location,
       COUNT(*) bookings
FROM bookings
GROUP BY drop_location
ORDER BY bookings DESC,drop_location
LIMIT 10;


--12.Which pickup locations generate the highest revenue?

WITH highest_revenue AS
		(SELECT pickup_location,
				SUM(booking_value) AS revenue,
				rank() over (order by SUM(booking_value) DESC) AS rnk
		FROM bookings
		WHERE booking_status = 'Success'
		GROUP BY pickup_location)

SELECT pickup_location, revenue
FROM highest_revenue
where rnk = 1;


-- 13. Which drop location generates the highest revenue?

WITH highest_revenue AS (
    SELECT
        drop_location,
        SUM(booking_value) AS revenue,
        RANK() OVER (ORDER BY SUM(booking_value) DESC) AS rnk
    FROM bookings
    WHERE booking_status = 'Success'
    GROUP BY drop_location
)

SELECT
    drop_location,
    revenue
FROM highest_revenue
WHERE rnk = 1;


--14.What are the busiest booking hours?

SELECT hour,
       COUNT(*) AS total_bookings
FROM bookings
GROUP BY hour
ORDER BY total_bookings DESC;


--15.Which hour has the highest cancellation rate?


SELECT
    hour,
    COUNT(*) AS total_bookings,
    COUNT(*) FILTER (
        WHERE booking_status IN ('Canceled by Customer', 'Canceled by Driver')
    ) AS canceled_bookings,
    ROUND(
        COUNT(*) FILTER (
            WHERE booking_status IN ('Canceled by Customer', 'Canceled by Driver')
        ) * 100.0 / COUNT(*),
        2
    ) AS cancellation_rate_percentage
FROM bookings
GROUP BY hour
ORDER BY cancellation_rate_percentage DESC, total_bookings DESC
LIMIT 1;


--16. Which vehicle type has the highest average driver rating?


WITH driver_rating AS (
    SELECT
        vehicle_type,
        ROUND(AVG(driver_ratings), 2) AS average_driver_rating,
        RANK() OVER (ORDER BY AVG(driver_ratings) DESC) AS rating_rank
    FROM bookings
    WHERE booking_status = 'Success'
      AND driver_ratings IS NOT NULL
    GROUP BY vehicle_type
)
SELECT
    vehicle_type,
    average_driver_rating
FROM driver_rating
WHERE rating_rank = 1;


--17.What is the average Vehicle Turn Around Time?

SELECT
    ROUND(AVG(v_tat), 2) AS average_vehicle_turnaround_time
FROM bookings
WHERE booking_status = 'Success'
  AND v_tat IS NOT NULL;


--18.What is the average Customer Turn Around Time?

SELECT
    ROUND(AVG(c_tat), 2) AS average_customer_turnaround_time
FROM bookings
WHERE booking_status = 'Success'
  AND c_tat IS NOT NULL;


--19.What are the count of customer cancellation reasons?

SELECT
    canceled_rides_by_customer AS cancellation_reason,
    COUNT(*) AS canceled_bookings
FROM bookings
WHERE booking_status = 'Canceled by Customer'
  AND canceled_rides_by_customer IS NOT NULL
GROUP BY canceled_rides_by_customer
ORDER BY canceled_bookings DESC, cancellation_reason;


--20.What are the top driver cancellation reasons?

SELECT
    canceled_rides_by_driver AS cancellation_reason,
    COUNT(*) AS canceled_bookings
FROM bookings
WHERE booking_status = 'Canceled by Driver'
  AND canceled_rides_by_driver IS NOT NULL
GROUP BY canceled_rides_by_driver
ORDER BY canceled_bookings DESC, cancellation_reason;


-- 21. Top 10 customers by number of booking requests

SELECT
    customer_id,
    COUNT(*) AS total_bookings
FROM bookings
GROUP BY customer_id
ORDER BY total_bookings DESC, customer_id
LIMIT 10;


-- 22. Top 5 highest-value successful bookings

SELECT
    booking_id,
    customer_id,
    vehicle_type,
    booking_value
FROM bookings
WHERE booking_status = 'Success'
ORDER BY booking_value DESC, booking_id
LIMIT 5;


-- 27. Vehicle types ranked by cancellation rate

SELECT
    vehicle_type,
    COUNT(*) AS total_bookings,
    COUNT(*) FILTER (
        WHERE booking_status IN ('Canceled by Customer', 'Canceled by Driver')
    ) AS canceled_bookings,
    ROUND(
        COUNT(*) FILTER (
            WHERE booking_status IN ('Canceled by Customer', 'Canceled by Driver')
        ) * 100.0 / COUNT(*),
        2
    ) AS cancellation_rate_percentage
FROM bookings
GROUP BY vehicle_type
ORDER BY cancellation_rate_percentage DESC, total_bookings DESC;


--28. Which pickup location has the highest cancellation rate?

SELECT
    pickup_location,
    COUNT(*) AS total_bookings,
    COUNT(*) FILTER (
        WHERE booking_status IN ('Canceled by Customer', 'Canceled by Driver')
    ) AS canceled_bookings,
    ROUND(
        COUNT(*) FILTER (
            WHERE booking_status IN ('Canceled by Customer', 'Canceled by Driver')
        ) * 100.0 / COUNT(*),
        2
    ) AS cancellation_rate_percentage
FROM bookings
GROUP BY pickup_location
HAVING COUNT(*) >= 50
ORDER BY cancellation_rate_percentage DESC, total_bookings DESC
LIMIT 10;


--30. Which Vehicle-type performance comparison best across multiple KPIs?

SELECT
    vehicle_type,
    COUNT(*) AS successful_bookings,
    SUM(booking_value) AS revenue,
    ROUND(AVG(booking_value), 2) AS average_booking_value,
    ROUND(AVG(driver_ratings), 2) AS average_driver_rating,
    ROUND(AVG(customer_rating), 2) AS average_customer_rating
FROM bookings
WHERE booking_status = 'Success'
GROUP BY vehicle_type
ORDER BY revenue DESC, successful_bookings DESC;


--32. Daily booking, revenue, and success-rate trend

SELECT
    DATE(booking_datetime) AS booking_date,
    COUNT(*) AS total_bookings,
    COUNT(*) FILTER (WHERE booking_status = 'Success') AS successful_bookings,
    COALESCE(
        SUM(booking_value) FILTER (WHERE booking_status = 'Success'),
        0
    ) AS revenue,
    ROUND(
        COUNT(*) FILTER (WHERE booking_status = 'Success') * 100.0 / COUNT(*),
        2
    ) AS success_rate_percentage
FROM bookings
GROUP BY DATE(booking_datetime)
ORDER BY booking_date;


--33. Booking-status breakdown, including unfulfilled bookings

SELECT
    booking_status,
    COUNT(*) AS total_bookings,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS booking_percentage
FROM bookings
GROUP BY booking_status
ORDER BY total_bookings DESC;


-- 34.Top successful origin–destination routes by revenue

SELECT
    pickup_location,
    drop_location,
    COUNT(*) AS successful_rides,
    SUM(booking_value) AS revenue
FROM bookings
WHERE booking_status = 'Success'
GROUP BY pickup_location, drop_location
ORDER BY revenue DESC
LIMIT 10;
