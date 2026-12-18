/*
  SuryaOjha - database setup
  Run this script in SSMS connected to your LOCAL SQL Server.
*/
IF DB_ID(N'Interview_Exams') IS NULL
BEGIN
    CREATE DATABASE Interview_Exams;
END
GO

USE Interview_Exams;
GO

IF OBJECT_ID(N'dbo.CustomerAddresses', N'U') IS NOT NULL DROP TABLE dbo.CustomerAddresses;
IF OBJECT_ID(N'dbo.Customers', N'U') IS NOT NULL DROP TABLE dbo.Customers;
GO

CREATE TABLE dbo.Customers
(
    CustomerKey INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Customers PRIMARY KEY,
    CustomerID AS ('CUST' + RIGHT('000000' + CONVERT(VARCHAR(6), CustomerKey), 6)) PERSISTED,
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    DateOfBirth DATE NOT NULL,
    Gender VARCHAR(10) NOT NULL,
    CreatedOn DATETIME2(0) NOT NULL CONSTRAINT DF_Customers_CreatedOn DEFAULT SYSDATETIME(),
    CONSTRAINT CK_Customers_Gender CHECK (Gender IN ('Male','Female'))
);
GO

CREATE UNIQUE INDEX UX_Customers_CustomerID ON dbo.Customers(CustomerID);
GO

CREATE TABLE dbo.CustomerAddresses
(
    AddressID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CustomerAddresses PRIMARY KEY,
    CustomerKey INT NOT NULL,
    AddressLine NVARCHAR(200) NOT NULL,
    City NVARCHAR(80) NOT NULL,
    State NVARCHAR(80) NOT NULL,
    Pincode VARCHAR(10) NOT NULL,
    Country NVARCHAR(80) NOT NULL CONSTRAINT DF_CustomerAddresses_Country DEFAULT N'India',
    CONSTRAINT FK_CustomerAddresses_Customers
        FOREIGN KEY (CustomerKey) REFERENCES dbo.Customers(CustomerKey)
        ON DELETE CASCADE
);
GO

CREATE INDEX IX_CustomerAddresses_CustomerKey ON dbo.CustomerAddresses(CustomerKey);
CREATE INDEX IX_CustomerAddresses_StateCity ON dbo.CustomerAddresses(State, City);
GO
