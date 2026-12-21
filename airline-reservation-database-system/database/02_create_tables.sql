-- =============================================
-- Project: Airline Reservation Database System
-- File: 02_create_tables.sql
-- Description: Create database tables and constraints
-- =============================================

USE Assignment;
GO

CREATE TABLE Country(
CountryCode CHAR(2) PRIMARY KEY,
CountryName VARCHAR(50) UNIQUE NOT NULL
);


CREATE TABLE Passenger(
PassengerID CHAR(7) PRIMARY KEY,
PassengerName VARCHAR(50) NOT NULL,
PassengerDOB DATE NOT NULL,
PassportNo VARCHAR(50) UNIQUE NOT NULL,
Nationality CHAR(2) NOT NULL,
Contact VARCHAR(20),
CONSTRAINT FK_Passenger_Country FOREIGN KEY (Nationality) REFERENCES Country(CountryCode)
);


CREATE TABLE TierStatus(
TierStatusID INT IDENTITY PRIMARY KEY,
TierStatusName VARCHAR(20) UNIQUE NOT NULL
);


CREATE TABLE FrequentFlyer(
FrequentFlyerNo CHAR(6) PRIMARY KEY,
PassengerID CHAR(7) UNIQUE NOT NULL,
JoinDate DATE NOT NULL,
TierStatusID INT NOT NULL,
MilesBalance INT NOT NULL,
LastAccrualDate DATE NOT NULL,
CONSTRAINT FK_FrequentFlyer_Passenger FOREIGN KEY (PassengerID) REFERENCES Passenger(PassengerID),
CONSTRAINT FK_FrequentFlyer_TierStatus FOREIGN KEY (TierStatusID) REFERENCES TierStatus(TierStatusID)
);


CREATE TABLE BookingChannel(
BookingChannelID INT IDENTITY PRIMARY KEY,
BookingChannelName VARCHAR(20) UNIQUE NOT NULL
);


CREATE TABLE Booking(
PNR CHAR(5) PRIMARY KEY,
PassengerID CHAR(7) NOT NULL,
BookingDate DATE NOT NULL,
BookingChannelID INT NOT NULL,
CONSTRAINT FK_Booking_Passenger FOREIGN KEY (PassengerID) REFERENCES Passenger(PassengerID),
CONSTRAINT FK_Booking_BookingChannel FOREIGN KEY (BookingChannelID) REFERENCES BookingChannel(BookingChannelID)
);


CREATE TABLE AircraftType(
AircraftTypeNo INT IDENTITY PRIMARY KEY,
AircraftModel VARCHAR(50) UNIQUE NOT NULL,
Capacity INT NOT NULL,
CONSTRAINT CK_AircraftType_Capacity CHECK (Capacity > 0)
);


CREATE TABLE FlightRoute(
RouteNo INT IDENTITY PRIMARY KEY,
Origin VARCHAR(50) NOT NULL,
OriginCountry CHAR(2) NOT NULL,
Destination VARCHAR(50) NOT NULL,
DestinationCountry CHAR(2) NOT NULL,
Distance INT,
CONSTRAINT FK_FlightRoute_OriginCountry FOREIGN KEY (OriginCountry) REFERENCES Country(CountryCode),
CONSTRAINT FK_FlightRoute_DestinationCountry FOREIGN KEY (DestinationCountry) REFERENCES Country(CountryCode),
CONSTRAINT CK_FlightRoute_OriginDestination CHECK (Origin <> Destination),
CONSTRAINT CK_FlightRoute_Distance CHECK (Distance >= 0)
);


CREATE TABLE Flight(
FlightNo VARCHAR(20) PRIMARY KEY,
RouteNo INT NOT NULL,
DepartureTime DATETIME NOT NULL,
ArrivalTime DATETIME NOT NULL,
AircraftTypeNo INT NOT NULL,
CONSTRAINT FK_Flight_FlightRoute FOREIGN KEY (RouteNo) REFERENCES FlightRoute(RouteNo),
CONSTRAINT FK_Flight_AircraftType FOREIGN KEY (AircraftTypeNo) REFERENCES AircraftType(AircraftTypeNo),
CONSTRAINT CK_Flight_DepartureBeforeArrival CHECK (DepartureTime < ArrivalTime)
);


CREATE TABLE TicketClass(
TicketClassID INT IDENTITY PRIMARY KEY,
TicketClassName VARCHAR(20) UNIQUE NOT NULL
);


CREATE TABLE Ticket(
TicketNo VARCHAR(20) PRIMARY KEY,
PNR CHAR(5) NOT NULL,
FlightNo VARCHAR(20) NOT NULL,
Price DECIMAL(10,2) NOT NULL,
TicketClassID INT NOT NULL,
SeatNo VARCHAR(5) NOT NULL,
BaggageFee DECIMAL(10,2) NOT NULL DEFAULT 0,
SeatSelectionFee DECIMAL(10,2) NOT NULL DEFAULT 0,
CONSTRAINT FK_Ticket_Booking FOREIGN KEY (PNR) REFERENCES Booking(PNR),
CONSTRAINT FK_Ticket_Flight FOREIGN KEY (FlightNo) REFERENCES Flight(FlightNo),
CONSTRAINT FK_Ticket_Class FOREIGN KEY (TicketClassID) REFERENCES TicketClass(TicketClassID),
CONSTRAINT UQ_Ticket_FlightSeat UNIQUE (FlightNo, SeatNo),
CONSTRAINT CK_Ticket_BaggageFee CHECK (BaggageFee >= 0),
CONSTRAINT CK_Ticket_SeatSelectionFee CHECK (SeatSelectionFee >= 0)
);


CREATE TABLE RefundStatus(
RefundStatusID INT IDENTITY PRIMARY KEY,
RefundStatusName VARCHAR(8) UNIQUE NOT NULL
);


CREATE TABLE Payment(
PaymentID CHAR(7) PRIMARY KEY,
PNR CHAR(5) UNIQUE NOT NULL,
Amount DECIMAL(10,2) NOT NULL,
PaymentDate DATE NOT NULL,
RefundStatusID INT NULL,
RefundAmount DECIMAL(10,2) NULL,
RefundRequestDate DATE NULL,
CONSTRAINT FK_Payment_Booking FOREIGN KEY (PNR) REFERENCES Booking(PNR),
CONSTRAINT FK_Payment_RefundStatus FOREIGN KEY (RefundStatusID) REFERENCES RefundStatus(RefundStatusID),
CONSTRAINT CK_Payment_Amount CHECK (Amount >= 0),
CONSTRAINT CK_Payment_RefundConsistency CHECK (
	(RefundStatusID IS NULL AND RefundAmount IS NULL AND RefundRequestDate IS NULL)
	OR (RefundStatusID IS NOT NULL AND RefundAmount IS NOT NULL AND RefundRequestDate IS NOT NULL)
)
);


CREATE TABLE Reward(
RewardID CHAR(4) PRIMARY KEY,
RewardName VARCHAR(50) NOT NULL,
MilesRequired INT NOT NULL,
Value DECIMAL(10,2) NOT NULL
);


CREATE TABLE RewardRedemption(
RedemptionID CHAR(5) PRIMARY KEY,
FrequentFlyerNo CHAR(6) NOT NULL,
RewardID CHAR(4) NOT NULL,
RedemptionDate DATE NOT NULL,
CONSTRAINT FK_RewardRedemption_FrequentFlyer FOREIGN KEY (FrequentFlyerNo) REFERENCES FrequentFlyer(FrequentFlyerNo),
CONSTRAINT FK_RewardRedemption_Reward FOREIGN KEY (RewardID) REFERENCES Reward(RewardID)
);


CREATE TABLE SpecialService(
ServiceID CHAR(4) PRIMARY KEY,
ServiceName VARCHAR(50) NOT NULL,
StandardFee DECIMAL(10,2) NOT NULL,
CONSTRAINT CK_SpecialService_StandardFee CHECK (StandardFee >= 0)
);


CREATE TABLE TicketSpecialService(
TicketNo VARCHAR(20) NOT NULL,
ServiceID CHAR(4) NOT NULL,
CONSTRAINT PK_TicketSpecialService PRIMARY KEY(TicketNo, ServiceID),
CONSTRAINT FK_TicketSpecialService_Ticket FOREIGN KEY(TicketNo) REFERENCES Ticket(TicketNo),
CONSTRAINT FK_TicketSpecialService_SpecialService FOREIGN KEY(ServiceID) REFERENCES SpecialService(ServiceID)
);
