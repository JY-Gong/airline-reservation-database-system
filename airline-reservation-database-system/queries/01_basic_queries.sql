-- 1. List all passengers who have booked flights in the business or first-class with their respective ticket numbers, flight numbers, and departure times. 
SELECT Passenger.PassengerName, Ticket.TicketNo, Ticket.FlightNo, Flight.DepartureTime, TicketClass.TicketClassName 
FROM Passenger, Booking, Ticket, Flight, TicketClass
WHERE Passenger.PassengerID = Booking.PassengerID 
	AND Booking.PNR = Ticket.PNR 
	AND Ticket.FlightNo = Flight.FlightNo 
	AND Ticket.TicketClassID = TicketClass.TicketClassID 
	AND TicketClass.TicketClassName IN ('Business', 'First-Class');

-- 2. Show the total number of passengers who have booked tickets through the website for economy class in the last 30 days. 

SELECT
    COUNT(DISTINCT B.PassengerID) AS TotalPassengers
FROM Passenger P
JOIN Booking B
    ON P.PassengerID = B.PassengerID
JOIN Ticket T
    ON B.PNR = T.PNR
JOIN TicketClass TC
    ON T.TicketClassID = TC.TicketClassID
JOIN BookingChannel BC
    ON B.BookingChannelID = BC.BookingChannelID
WHERE TC.TicketClassName = 'Economy'
    AND BC.BookingChannelName = 'Website'
    AND B.BookingDate >= DATEADD(DAY, -30, GETDATE())
    AND B.BookingDate <= GETDATE();

-- 3. Display the average baggage fee for passengers in business and first-class over the last 6 months. 

SELECT
    AVG(T.BaggageFee) AS AverageBaggageFee
FROM Ticket T
JOIN TicketClass TC
    ON T.TicketClassID = TC.TicketClassID
JOIN Booking B
    ON T.PNR = B.PNR
WHERE TC.TicketClassName IN ('Business', 'First-Class')
    AND B.BookingDate >= DATEADD(MONTH, -6, GETDATE())
    AND B.BookingDate <= GETDATE();

-- 4. Show the list of members who have earned more than 50,000 miles in total, along with their associated flight routes (Origin-Destination). 

SELECT
    P.PassengerName,
    FF.FrequentFlyerNo,
    FF.MilesBalance,
    FR.Origin + ' - ' + FR.Destination AS FlightRoute
FROM FrequentFlyer FF
JOIN Passenger P
    ON FF.PassengerID = P.PassengerID
JOIN Booking B
    ON P.PassengerID = B.PassengerID
JOIN Ticket T
    ON B.PNR = T.PNR
JOIN Flight F
    ON T.FlightNo = F.FlightNo
JOIN FlightRoute FR
    ON F.RouteNo = FR.RouteNo
WHERE FF.MilesBalance > 50000
GROUP BY
    P.PassengerName,
    FF.FrequentFlyerNo,
    FF.MilesBalance,
    FR.Origin,
    FR.Destination
ORDER BY FF.MilesBalance DESC;

-- 5. Show the list of refunds requested by passengers where the refund amount is greater than the average refund for month of March, including the Passenger Name, Refund Amount, and Refund Status.

SELECT
    P.PassengerName,
    PY.RefundAmount,
    RS.RefundStatusName
FROM Payment PY
JOIN Booking B
    ON PY.PNR = B.PNR
JOIN Passenger P
    ON B.PassengerID = P.PassengerID
JOIN RefundStatus RS
    ON PY.RefundStatusID = RS.RefundStatusID
WHERE PY.RefundAmount > (
    SELECT AVG(RefundAmount)
    FROM Payment
    WHERE MONTH(RefundRequestDate) = 3
)
AND PY.RefundAmount IS NOT NULL
ORDER BY PY.RefundAmount DESC;
