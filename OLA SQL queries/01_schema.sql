/*=========================================================
                OLA RIDE BOOKING ANALYTICS
                     DATABASE SCHEMA
===========================================================

Description:
Creates the bookings table used for the
OLA Ride Booking Analytics project.

Database : PostgreSQL
=========================================================*/

CREATE TABLE bookings (
    booking_id VARCHAR(30) PRIMARY KEY,
    booking_status VARCHAR(50),
    customer_id VARCHAR(30),
    vehicle_type VARCHAR(30),
    pickup_location VARCHAR(100),
    drop_location VARCHAR(100),
    v_tat NUMERIC(10,2),
    c_tat NUMERIC(10,2),
    canceled_rides_by_customer VARCHAR(255),
    canceled_rides_by_driver VARCHAR(255),
    incomplete_rides VARCHAR(255),
    incomplete_rides_reason VARCHAR(255),
    booking_value NUMERIC(10,2),
    payment_method VARCHAR(50),
    ride_distance NUMERIC(10,2),
    driver_ratings NUMERIC(2,1),
    customer_rating NUMERIC(2,1),
    booking_datetime TIMESTAMP,
    hour INTEGER
);