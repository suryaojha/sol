IF DB_ID(N'suryaojha') IS NULL
BEGIN
    CREATE DATABASE suryaojha;
END
GO

USE suryaojha;
GO

IF OBJECT_ID(N'dbo.ItemMaster', N'U') IS NULL
CREATE TABLE dbo.ItemMaster
(
    ItemID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_ItemMaster PRIMARY KEY,
    ItemName NVARCHAR(100) NOT NULL CONSTRAINT UQ_ItemMaster_ItemName UNIQUE,
    HSNCode VARCHAR(10) NOT NULL,
    TaxRate DECIMAL(5,2) NOT NULL,
    UOM VARCHAR(10) NOT NULL
);
GO

IF OBJECT_ID(N'dbo.VendorMaster', N'U') IS NULL
CREATE TABLE dbo.VendorMaster
(
    VendorID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_VendorMaster PRIMARY KEY,
    VendorName NVARCHAR(150) NOT NULL CONSTRAINT UQ_VendorMaster_VendorName UNIQUE,
    Address NVARCHAR(300) NULL,
    GSTNo VARCHAR(15) NULL
);
GO

IF OBJECT_ID(N'dbo.DeliveryMaster', N'U') IS NULL
CREATE TABLE dbo.DeliveryMaster
(
    DeliveryID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DeliveryMaster PRIMARY KEY,
    DeliveryName NVARCHAR(200) NOT NULL CONSTRAINT UQ_DeliveryMaster_DeliveryName UNIQUE,
    Address NVARCHAR(300) NULL,
    GSTNo VARCHAR(15) NULL
);
GO

IF NOT EXISTS (SELECT 1 FROM dbo.ItemMaster)
INSERT INTO dbo.ItemMaster (ItemName, HSNCode, TaxRate, UOM)
VALUES
    (N'LT PINK BALLON', '32151990', 18, 'KGS'),
    (N'TMT Steel Bar 12mm', '7214', 18, 'KGS'),
    (N'Portland Cement', '2523', 18, 'BAG'),
    (N'Copper Wire', '7408', 18, 'KGS'),
    (N'LED Bulb 9W', '8539', 18, 'NOS'),
    (N'Engine Oil', '2710', 18, 'LTR'),
    (N'NPK Fertilizer', '3105', 5, 'KGS');
GO

IF NOT EXISTS (SELECT 1 FROM dbo.VendorMaster)
INSERT INTO dbo.VendorMaster (VendorName, Address, GSTNo)
VALUES
    (N'Sample Steel Traders', N'12 Station Road, Pune, Maharashtra 411001', '27ABCDE1234F1Z5'),
    (N'Sample Cement Agency', N'8 MG Road, Indore, Madhya Pradesh 452001', '23LMNOP4321Q1Z8'),
    (N'Sample Electricals', N'45 Ring Road, Surat, Gujarat 395002', '24PQRSX5678K1Z2');
GO

IF NOT EXISTS (SELECT 1 FROM dbo.DeliveryMaster)
INSERT INTO dbo.DeliveryMaster (DeliveryName, Address, GSTNo)
VALUES
    (N'Main Godown', N'Plot 10, GIDC Phase 1, Bharuch, Gujarat 392015', '24ABCDE9876G1Z4'),
    (N'Site Office', N'22 Bodakdev, Ahmedabad, Gujarat 380054', '24ABCDE9876G1Z4');
GO

IF OBJECT_ID(N'dbo.PurchaseOrders', N'U') IS NULL
CREATE TABLE dbo.PurchaseOrders
(
    POID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_PurchaseOrders PRIMARY KEY,
    PONO VARCHAR(30) NOT NULL CONSTRAINT UQ_PurchaseOrders_PONO UNIQUE,
    PODate DATE NOT NULL,
    ValidTill DATE NULL,
    EstDate DATE NULL,
    BranchName NVARCHAR(100) NULL,
    POType VARCHAR(30) NOT NULL,
    TaxType VARCHAR(30) NOT NULL,
    Currency VARCHAR(3) NOT NULL,
    ExchangeRate DECIMAL(18,4) NOT NULL CONSTRAINT DF_PurchaseOrders_ExchangeRate DEFAULT 1,
    VendorID INT NOT NULL CONSTRAINT FK_PurchaseOrders_VendorMaster REFERENCES dbo.VendorMaster(VendorID),
    VendorName NVARCHAR(150) NOT NULL,
    VendorAddress NVARCHAR(300) NULL,
    VendorGSTNo VARCHAR(15) NULL,
    DeliveryID INT NOT NULL CONSTRAINT FK_PurchaseOrders_DeliveryMaster REFERENCES dbo.DeliveryMaster(DeliveryID),
    DeliveryAt NVARCHAR(200) NULL,
    DeliveryAddress NVARCHAR(300) NULL,
    DeliveryGSTNo VARCHAR(15) NULL,
    PaymentTerm NVARCHAR(100) NULL,
    RefNo VARCHAR(30) NULL,
    RefDate DATE NULL,
    Department NVARCHAR(50) NULL,
    FreightType VARCHAR(20) NULL,
    Remarks NVARCHAR(500) NULL,
    TotalQty DECIMAL(18,3) NOT NULL,
    TotalAmount DECIMAL(18,2) NOT NULL,
    Status VARCHAR(10) NOT NULL CONSTRAINT CK_PurchaseOrders_Status CHECK (Status IN ('Book','Auth')),
    EntryBy NVARCHAR(50) NOT NULL,
    EntryOn DATETIME NOT NULL CONSTRAINT DF_PurchaseOrders_EntryOn DEFAULT GETDATE()
);
GO

IF COL_LENGTH(N'dbo.PurchaseOrders', N'VendorID') IS NULL
ALTER TABLE dbo.PurchaseOrders ADD
    VendorID INT NULL CONSTRAINT FK_PurchaseOrders_VendorMaster REFERENCES dbo.VendorMaster(VendorID),
    VendorAddress NVARCHAR(300) NULL,
    VendorGSTNo VARCHAR(15) NULL;
GO

IF COL_LENGTH(N'dbo.PurchaseOrders', N'DeliveryID') IS NULL
ALTER TABLE dbo.PurchaseOrders ADD
    ExchangeRate DECIMAL(18,4) NOT NULL CONSTRAINT DF_PurchaseOrders_ExchangeRate DEFAULT 1,
    DeliveryID INT NULL CONSTRAINT FK_PurchaseOrders_DeliveryMaster REFERENCES dbo.DeliveryMaster(DeliveryID),
    DeliveryAddress NVARCHAR(300) NULL,
    DeliveryGSTNo VARCHAR(15) NULL;
GO

INSERT INTO dbo.VendorMaster (VendorName)
SELECT DISTINCT VendorName
FROM dbo.PurchaseOrders
WHERE VendorID IS NULL AND VendorName NOT IN (SELECT VendorName FROM dbo.VendorMaster);

UPDATE p
SET p.VendorID = v.VendorID, p.VendorAddress = v.Address, p.VendorGSTNo = v.GSTNo
FROM dbo.PurchaseOrders p
INNER JOIN dbo.VendorMaster v ON v.VendorName = p.VendorName
WHERE p.VendorID IS NULL;

INSERT INTO dbo.DeliveryMaster (DeliveryName)
SELECT DISTINCT DeliveryAt
FROM dbo.PurchaseOrders
WHERE DeliveryID IS NULL AND DeliveryAt NOT IN (SELECT DeliveryName FROM dbo.DeliveryMaster);

UPDATE p
SET p.DeliveryID = d.DeliveryID, p.DeliveryAddress = d.Address, p.DeliveryGSTNo = d.GSTNo
FROM dbo.PurchaseOrders p
INNER JOIN dbo.DeliveryMaster d ON d.DeliveryName = p.DeliveryAt
WHERE p.DeliveryID IS NULL;
GO

IF OBJECT_ID(N'dbo.PurchaseOrderItems', N'U') IS NULL
CREATE TABLE dbo.PurchaseOrderItems
(
    POItemID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_PurchaseOrderItems PRIMARY KEY,
    POID INT NOT NULL,
    SeqNo INT NOT NULL,
    ItemID INT NOT NULL CONSTRAINT FK_PurchaseOrderItems_ItemMaster REFERENCES dbo.ItemMaster(ItemID),
    HSNCode VARCHAR(10) NOT NULL,
    TaxRate DECIMAL(5,2) NOT NULL,
    UOM VARCHAR(10) NOT NULL,
    Qty DECIMAL(18,3) NOT NULL CONSTRAINT CK_PurchaseOrderItems_Qty CHECK (Qty > 0),
    Rate DECIMAL(18,2) NOT NULL CONSTRAINT CK_PurchaseOrderItems_Rate CHECK (Rate >= 0),
    Amount DECIMAL(18,2) NOT NULL,
    CONSTRAINT FK_PurchaseOrderItems_PurchaseOrders
        FOREIGN KEY (POID) REFERENCES dbo.PurchaseOrders(POID)
        ON DELETE CASCADE,
    CONSTRAINT UQ_PurchaseOrderItems_Seq UNIQUE (POID, SeqNo)
);
GO

IF COL_LENGTH(N'dbo.PurchaseOrderItems', N'ListRate') IS NULL
ALTER TABLE dbo.PurchaseOrderItems ADD
    ListRate DECIMAL(18,2) NOT NULL CONSTRAINT DF_PurchaseOrderItems_ListRate DEFAULT 0,
    DiscPer DECIMAL(5,2) NOT NULL CONSTRAINT DF_PurchaseOrderItems_DiscPer DEFAULT 0,
    DiscAmt DECIMAL(18,2) NOT NULL CONSTRAINT DF_PurchaseOrderItems_DiscAmt DEFAULT 0,
    Remarks NVARCHAR(200) NULL,
    TolerancePer DECIMAL(5,2) NULL,
    RequisitionNo VARCHAR(30) NULL,
    IndentNo VARCHAR(30) NULL,
    QuotationNo VARCHAR(30) NULL,
    JobNo NVARCHAR(50) NULL,
    Grade VARCHAR(20) NULL,
    DeliveryDate DATE NULL;
GO

UPDATE dbo.PurchaseOrderItems SET ListRate = Rate WHERE ListRate = 0 AND Rate > 0;
GO

DROP PROCEDURE IF EXISTS dbo.PurchaseOrder_Insert, dbo.PurchaseOrder_Update, dbo.PurchaseOrder_SaveItems;
DROP TYPE IF EXISTS dbo.POItemType;
GO

CREATE TYPE dbo.POItemType AS TABLE
(
    SeqNo INT NOT NULL,
    ItemID INT NOT NULL,
    ListRate DECIMAL(18,2) NOT NULL,
    DiscPer DECIMAL(5,2) NOT NULL,
    Qty DECIMAL(18,3) NOT NULL,
    Remarks NVARCHAR(200) NULL,
    TolerancePer DECIMAL(5,2) NULL,
    RequisitionNo VARCHAR(30) NULL,
    IndentNo VARCHAR(30) NULL,
    QuotationNo VARCHAR(30) NULL,
    JobNo NVARCHAR(50) NULL,
    Grade VARCHAR(20) NULL,
    DeliveryDate DATE NULL
);
GO

CREATE OR ALTER PROCEDURE dbo.ItemMaster_List
AS
BEGIN
    SET NOCOUNT ON;

    SELECT ItemID, ItemName, HSNCode, TaxRate, UOM
    FROM dbo.ItemMaster
    ORDER BY ItemName;
END
GO

CREATE OR ALTER PROCEDURE dbo.VendorMaster_List
AS
BEGIN
    SET NOCOUNT ON;

    SELECT VendorID AS ID, VendorName AS Name, Address, GSTNo
    FROM dbo.VendorMaster
    ORDER BY VendorName;
END
GO

CREATE OR ALTER PROCEDURE dbo.DeliveryMaster_List
AS
BEGIN
    SET NOCOUNT ON;

    SELECT DeliveryID AS ID, DeliveryName AS Name, Address, GSTNo
    FROM dbo.DeliveryMaster
    ORDER BY DeliveryName;
END
GO

CREATE OR ALTER PROCEDURE dbo.PurchaseOrder_NextNo
    @PODate DATE,
    @PONO VARCHAR(30) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Year INT = YEAR(DATEADD(MONTH, -3, @PODate));
    DECLARE @Prefix VARCHAR(20) = CONCAT('ERP/PO/', RIGHT(@Year, 2), RIGHT(@Year + 1, 2), '/');
    DECLARE @No INT;

    SELECT @No = ISNULL(MAX(CAST(SUBSTRING(PONO, LEN(@Prefix) + 1, 10) AS INT)), 0) + 1
    FROM dbo.PurchaseOrders WITH (UPDLOCK, HOLDLOCK)
    WHERE PONO LIKE @Prefix + '%';

    SET @PONO = @Prefix + FORMAT(@No, '0000');
END
GO

CREATE OR ALTER PROCEDURE dbo.PurchaseOrder_List
AS
BEGIN
    SET NOCOUNT ON;

    SELECT POID, PONO, PODate, VendorName, TotalQty, TotalAmount, Status, EntryBy
    FROM dbo.PurchaseOrders
    ORDER BY POID DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.PurchaseOrder_GetById
    @POID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT *
    FROM dbo.PurchaseOrders
    WHERE POID = @POID;

    SELECT *
    FROM dbo.PurchaseOrderItems
    WHERE POID = @POID
    ORDER BY SeqNo;
END
GO

CREATE PROCEDURE dbo.PurchaseOrder_SaveItems
    @POID INT,
    @Items dbo.POItemType READONLY
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM @Items)
        THROW 50002, 'Add at least one item.', 1;

    IF EXISTS (SELECT 1 FROM @Items WHERE ItemID NOT IN (SELECT ItemID FROM dbo.ItemMaster))
        THROW 50003, 'Item not found in item master.', 1;

    DELETE FROM dbo.PurchaseOrderItems WHERE POID = @POID;

    INSERT INTO dbo.PurchaseOrderItems
        (POID, SeqNo, ItemID, HSNCode, TaxRate, UOM, ListRate, DiscPer, DiscAmt, Qty, Rate, Amount,
         Remarks, TolerancePer, RequisitionNo, IndentNo, QuotationNo, JobNo, Grade, DeliveryDate)
    SELECT
        @POID, i.SeqNo, i.ItemID, m.HSNCode, m.TaxRate, m.UOM, i.ListRate, i.DiscPer, d.DiscAmt, i.Qty,
        i.ListRate - d.DiscAmt, ROUND(i.Qty * (i.ListRate - d.DiscAmt), 2),
        i.Remarks, i.TolerancePer, i.RequisitionNo, i.IndentNo, i.QuotationNo, i.JobNo, i.Grade, i.DeliveryDate
    FROM @Items i
    INNER JOIN dbo.ItemMaster m ON m.ItemID = i.ItemID
    CROSS APPLY (SELECT CAST(ROUND(i.ListRate * i.DiscPer / 100, 2) AS DECIMAL(18,2)) AS DiscAmt) d;

    UPDATE dbo.PurchaseOrders
    SET TotalQty = (SELECT SUM(Qty) FROM dbo.PurchaseOrderItems WHERE POID = @POID),
        TotalAmount = (SELECT SUM(Amount) FROM dbo.PurchaseOrderItems WHERE POID = @POID)
    WHERE POID = @POID;
END
GO

CREATE PROCEDURE dbo.PurchaseOrder_Insert
    @PODate DATE,
    @ValidTill DATE,
    @EstDate DATE = NULL,
    @BranchName NVARCHAR(100),
    @POType VARCHAR(30),
    @TaxType VARCHAR(30),
    @Currency VARCHAR(3),
    @ExchangeRate DECIMAL(18,4) = 1,
    @VendorID INT,
    @DeliveryID INT,
    @PaymentTerm NVARCHAR(100),
    @RefNo VARCHAR(30) = NULL,
    @RefDate DATE = NULL,
    @Department NVARCHAR(50) = NULL,
    @FreightType VARCHAR(20) = NULL,
    @Remarks NVARCHAR(500) = NULL,
    @Status VARCHAR(10),
    @EntryBy NVARCHAR(50),
    @Items dbo.POItemType READONLY,
    @POID INT OUTPUT,
    @PONO VARCHAR(30) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRAN;

    EXEC dbo.PurchaseOrder_NextNo @PODate, @PONO OUTPUT;

    INSERT INTO dbo.PurchaseOrders
        (PONO, PODate, ValidTill, EstDate, BranchName, POType, TaxType, Currency, ExchangeRate,
         VendorID, VendorName, VendorAddress, VendorGSTNo,
         DeliveryID, DeliveryAt, DeliveryAddress, DeliveryGSTNo,
         PaymentTerm, RefNo, RefDate, Department, FreightType, Remarks, TotalQty, TotalAmount, Status, EntryBy)
    SELECT
        @PONO, @PODate, @ValidTill, @EstDate, @BranchName, @POType, @TaxType, @Currency, @ExchangeRate,
        v.VendorID, v.VendorName, v.Address, v.GSTNo,
        d.DeliveryID, d.DeliveryName, d.Address, d.GSTNo,
        @PaymentTerm, @RefNo, @RefDate, @Department, @FreightType, @Remarks, 0, 0, @Status, @EntryBy
    FROM dbo.VendorMaster v
    CROSS JOIN dbo.DeliveryMaster d
    WHERE v.VendorID = @VendorID AND d.DeliveryID = @DeliveryID;

    IF @@ROWCOUNT = 0
        THROW 50001, 'Vendor or Delivery At not found.', 1;

    SET @POID = SCOPE_IDENTITY();

    EXEC dbo.PurchaseOrder_SaveItems @POID, @Items;

    COMMIT;
END
GO

CREATE PROCEDURE dbo.PurchaseOrder_Update
    @POID INT,
    @PODate DATE,
    @ValidTill DATE,
    @EstDate DATE = NULL,
    @BranchName NVARCHAR(100),
    @POType VARCHAR(30),
    @TaxType VARCHAR(30),
    @Currency VARCHAR(3),
    @ExchangeRate DECIMAL(18,4) = 1,
    @VendorID INT,
    @DeliveryID INT,
    @PaymentTerm NVARCHAR(100),
    @RefNo VARCHAR(30) = NULL,
    @RefDate DATE = NULL,
    @Department NVARCHAR(50) = NULL,
    @FreightType VARCHAR(20) = NULL,
    @Remarks NVARCHAR(500) = NULL,
    @Status VARCHAR(10),
    @EntryBy NVARCHAR(50),
    @Items dbo.POItemType READONLY
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRAN;

    UPDATE p
    SET PODate = @PODate,
        ValidTill = @ValidTill,
        EstDate = @EstDate,
        BranchName = @BranchName,
        POType = @POType,
        TaxType = @TaxType,
        Currency = @Currency,
        ExchangeRate = @ExchangeRate,
        VendorID = v.VendorID,
        VendorName = v.VendorName,
        VendorAddress = v.Address,
        VendorGSTNo = v.GSTNo,
        DeliveryID = d.DeliveryID,
        DeliveryAt = d.DeliveryName,
        DeliveryAddress = d.Address,
        DeliveryGSTNo = d.GSTNo,
        PaymentTerm = @PaymentTerm,
        RefNo = @RefNo,
        RefDate = @RefDate,
        Department = @Department,
        FreightType = @FreightType,
        Remarks = @Remarks,
        Status = @Status,
        EntryBy = @EntryBy
    FROM dbo.PurchaseOrders p
    INNER JOIN dbo.VendorMaster v ON v.VendorID = @VendorID
    INNER JOIN dbo.DeliveryMaster d ON d.DeliveryID = @DeliveryID
    WHERE p.POID = @POID;

    IF @@ROWCOUNT = 0
        THROW 50004, 'Purchase Order, Vendor or Delivery At not found.', 1;

    EXEC dbo.PurchaseOrder_SaveItems @POID, @Items;

    COMMIT;
END
GO

CREATE OR ALTER PROCEDURE dbo.PurchaseOrder_Delete
    @POID INT
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM dbo.PurchaseOrders WHERE POID = @POID;
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.PurchaseOrders)
BEGIN
    DECLARE @Items dbo.POItemType, @POID INT, @PONO VARCHAR(30);
    DECLARE @Item INT, @Vendor INT, @Delivery INT;

    SELECT @Item = MIN(ItemID) FROM dbo.ItemMaster;
    SELECT @Vendor = MIN(VendorID) FROM dbo.VendorMaster;
    SELECT @Delivery = MIN(DeliveryID) FROM dbo.DeliveryMaster;

    INSERT INTO @Items (SeqNo, ItemID, ListRate, DiscPer, Qty, TolerancePer)
    VALUES (1, @Item, 200, 0, 250, 50);

    EXEC dbo.PurchaseOrder_Insert
        @PODate = '2026-08-19', @ValidTill = '2026-08-31', @BranchName = N'ERP', @POType = 'Purchase Order',
        @TaxType = 'GST Purchase', @Currency = 'INR', @VendorID = @Vendor, @DeliveryID = @Delivery,
        @PaymentTerm = N'30 Days', @Status = 'Book', @EntryBy = N'Admin',
        @Items = @Items, @POID = @POID OUTPUT, @PONO = @PONO OUTPUT;

    UPDATE @Items SET DiscPer = 10, Qty = 100;

    EXEC dbo.PurchaseOrder_Insert
        @PODate = '2026-08-20', @ValidTill = '2026-09-20', @BranchName = N'ERP', @POType = 'Purchase Order',
        @TaxType = 'IGST Purchase', @Currency = 'INR', @VendorID = @Vendor, @DeliveryID = @Delivery,
        @PaymentTerm = N'Advance', @Status = 'Auth', @EntryBy = N'Admin',
        @Items = @Items, @POID = @POID OUTPUT, @PONO = @PONO OUTPUT;
END
GO
