-- 6. Find the total revenue generated for each ticket class (Economy, Business, First-Class) for all bookings in the last 6 months, broken down by flight route (Origin-Destination). Exclude passengers who have requested refunds in the last 6 months. 

SELECT
    TC.TicketClassName,
    FR.Origin + ' - ' + FR.Destination AS FlightRoute,
    SUM(
        T.Price +
        T.BaggageFee +
        T.SeatSelectionFee
    ) AS TotalRevenue
FROM Ticket T
JOIN Booking B
    ON T.PNR = B.PNR
JOIN TicketClass TC
    ON T.TicketClassID = TC.TicketClassID
JOIN Flight F
    ON T.FlightNo = F.FlightNo
JOIN FlightRoute FR
    ON F.RouteNo = FR.RouteNo
WHERE B.BookingDate >= DATEADD(MONTH, -6, GETDATE())
    AND B.BookingDate <= GETDATE()
    AND NOT EXISTS (
        SELECT 1
        FROM Booking B2
        JOIN Payment PY
            ON B2.PNR = PY.PNR
        WHERE B2.PassengerID = B.PassengerID
            AND PY.RefundRequestDate >= DATEADD(MONTH, -6, GETDATE())
            AND PY.RefundRequestDate <= GETDATE()
    )
GROUP BY
    TC.TicketClassName,
    FR.Origin,
    FR.Destination
ORDER BY
    TC.TicketClassName,
    TotalRevenue DESC;

-- 7. List the 5 flights with the highest number of bookings. Include flight number, origin, destination, and number of bookings. 
SELECT TOP 5 
    Ticket.FlightNo,
    FlightRoute.Origin,
    FlightRoute.Destination,
    COUNT(*) AS NumBookings
FROM Ticket
JOIN Flight ON Ticket.FlightNo = Flight.FlightNo
JOIN FlightRoute ON Flight.RouteNo = FlightRoute.RouteNo
GROUP BY Ticket.FlightNo, FlightRoute.Origin, FlightRoute.Destination
ORDER BY NumBookings DESC;

-- 8. Which passenger has redeemed the most expensive reward in January 2025, and what is the name and value of that reward?
SELECT TOP 1
    P.PassengerName,
    R.RewardName,
    R.Value
FROM RewardRedemption RR
JOIN FrequentFlyer FF
    ON RR.FrequentFlyerNo = FF.FrequentFlyerNo
JOIN Passenger P
    ON FF.PassengerID = P.PassengerID
JOIN Reward R
    ON RR.RewardID = R.RewardID
WHERE RR.RedemptionDate >= '2025-01-01'
  AND RR.RedemptionDate < '2025-02-01'
ORDER BY R.Value DESC;

-- 9. List the full names of passengers who have booked wheelchair assistance and redeemed at least one reward, where the value of the redeemed reward is greater than the average value of all rewards. Group the results by the service name. 
SELECT
    SS.ServiceName,
    P.PassengerName
FROM TicketSpecialService TSS
JOIN SpecialService SS
    ON TSS.ServiceID = SS.ServiceID
JOIN Ticket T
    ON TSS.TicketNo = T.TicketNo
JOIN Booking B
    ON T.PNR = B.PNR
JOIN Passenger P
    ON B.PassengerID = P.PassengerID
WHERE SS.ServiceName = 'Wheelchair'
AND EXISTS (
    SELECT 1
    FROM FrequentFlyer FF
    JOIN RewardRedemption RR
        ON FF.FrequentFlyerNo = RR.FrequentFlyerNo
    JOIN Reward R
        ON RR.RewardID = R.RewardID
    WHERE FF.PassengerID = P.PassengerID
    AND R.Value > (
        SELECT AVG(Value)
        FROM Reward
    )
)
GROUP BY SS.ServiceName, P.PassengerName;

-- 10. Identify the days with the least travelers for the February 2025.
WITH DailyCounts AS (
    SELECT CAST(DepartureTime AS DATE) AS TravelDate, COUNT(*) AS TotalTravelers
    FROM Ticket T
    JOIN Flight F ON T.FlightNo = F.FlightNo
    WHERE DepartureTime >= '2025-02-01' AND DepartureTime < '2025-03-01'
    GROUP BY CAST(DepartureTime AS DATE)
)
SELECT TravelDate, TotalTravelers
FROM DailyCounts
WHERE TotalTravelers = (SELECT MIN(TotalTravelers) FROM DailyCounts);
