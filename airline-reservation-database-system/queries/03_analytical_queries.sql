-- 11. Find number of passengers who have taken domestic flights in the month of January 2025.
SELECT COUNT(DISTINCT B.PassengerID) AS NumDomesticPassengers_Jan2025
FROM Ticket T
JOIN Flight F ON T.FlightNo = F.FlightNo
JOIN FlightRoute R ON F.RouteNo = R.RouteNo
JOIN Booking B ON T.PNR = B.PNR
WHERE R.OriginCountry = 'MY' AND R.DestinationCountry = 'MY'
	AND F.DepartureTime >= '2025-01-01' AND F.DepartureTime < '2025-02-01';


-- 12. Find the number of passengers above 15 years old on domestic flights.
SELECT COUNT(DISTINCT B.PassengerID) AS NumDomesticPassengersAbove15
FROM Ticket T
JOIN Flight F ON T.FlightNo = F.FlightNo
JOIN FlightRoute R ON F.RouteNo = R.RouteNo
JOIN Booking B ON T.PNR = B.PNR
JOIN Passenger P ON B.PassengerID = P.PassengerID
WHERE R.OriginCountry = 'MY' AND R.DestinationCountry = 'MY'
	AND DATEDIFF(YEAR, P.PassengerDOB, F.DepartureTime) > 15;


-- 13. Show the total ticket revenue for flights departing in January 2025, grouped by flight number and ordered by highest revenue. 
SELECT Flight.FlightNo, SUM(Ticket.Price + Ticket.BaggageFee + Ticket.SeatSelectionFee) AS TotalRevenue
FROM Ticket JOIN Flight ON Ticket.FlightNo = Flight.FlightNo
WHERE Flight.DepartureTime >= '2025-01-01'
AND Flight.DepartureTime < '2025-02-01'
GROUP BY Flight.FlightNo
ORDER BY TotalRevenue DESC;

-- 14. Which month has the highest prices for international flights?
SELECT TOP 1 MONTH(Flight.DepartureTime) AS MonthNumber, AVG(Ticket.Price) AS AveragePrice
FROM Ticket JOIN Flight ON Ticket.FlightNo = Flight.FlightNo JOIN FlightRoute ON Flight.RouteNo = FlightRoute.RouteNo
WHERE FlightRoute.OriginCountry <> FlightRoute.DestinationCountry
GROUP BY MONTH(Flight.DepartureTime)
ORDER BY AveragePrice DESC;

-- 15. Which class is most preferred by passengers for their flights?
SELECT TOP 1 TicketClass.TicketClassName, COUNT(*) AS NumberOfBookings
FROM Ticket JOIN TicketClass ON Ticket.TicketClassID = TicketClass.TicketClassID
GROUP BY TicketClass.TicketClassName
ORDER BY NumberOfBookings DESC;	
