IF DB_ID(N'Interview_Exams') IS NULL
BEGIN
    CREATE DATABASE Interview_Exams;
END
GO

USE Interview_Exams;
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

IF NOT EXISTS (SELECT 1 FROM dbo.VendorMaster)
INSERT INTO dbo.VendorMaster (VendorName, Address, GSTNo)
VALUES
    (N'Sample Steel Traders', N'12 Station Road, Pune, Maharashtra 411001', '27ABCDE1234F1Z5'),
    (N'Sample Cement Agency', N'8 MG Road, Indore, Madhya Pradesh 452001', '23LMNOP4321Q1Z8'),
    (N'Sample Electricals', N'45 Ring Road, Surat, Gujarat 395002', '24PQRSX5678K1Z2');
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
    VendorID INT NOT NULL CONSTRAINT FK_PurchaseOrders_VendorMaster REFERENCES dbo.VendorMaster(VendorID),
    VendorName NVARCHAR(150) NOT NULL,
    VendorAddress NVARCHAR(300) NULL,
    VendorGSTNo VARCHAR(15) NULL,
    DeliveryAt NVARCHAR(200) NULL,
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

IF EXISTS (SELECT 1 FROM dbo.PurchaseOrders WHERE VendorID IS NULL)
BEGIN
    INSERT INTO dbo.VendorMaster (VendorName)
    SELECT DISTINCT VendorName
    FROM dbo.PurchaseOrders
    WHERE VendorName NOT IN (SELECT VendorName FROM dbo.VendorMaster);

    UPDATE p
    SET p.VendorID = v.VendorID, p.VendorAddress = v.Address, p.VendorGSTNo = v.GSTNo
    FROM dbo.PurchaseOrders p
    INNER JOIN dbo.VendorMaster v ON v.VendorName = p.VendorName
    WHERE p.VendorID IS NULL;
END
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

IF TYPE_ID(N'dbo.POItemType') IS NULL
CREATE TYPE dbo.POItemType AS TABLE
(
    SeqNo INT NOT NULL,
    ItemID INT NOT NULL,
    Qty DECIMAL(18,3) NOT NULL,
    Rate DECIMAL(18,2) NOT NULL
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

    SELECT VendorID, VendorName, Address, GSTNo
    FROM dbo.VendorMaster
    ORDER BY VendorName;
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

    SELECT p.SeqNo, p.ItemID, m.ItemName, p.HSNCode, p.TaxRate, p.UOM, p.Qty, p.Rate, p.Amount
    FROM dbo.PurchaseOrderItems p
    INNER JOIN dbo.ItemMaster m ON m.ItemID = p.ItemID
    WHERE p.POID = @POID
    ORDER BY p.SeqNo;
END
GO

CREATE OR ALTER PROCEDURE dbo.PurchaseOrder_Insert
    @PONO VARCHAR(30),
    @PODate DATE,
    @ValidTill DATE = NULL,
    @EstDate DATE = NULL,
    @BranchName NVARCHAR(100) = NULL,
    @POType VARCHAR(30),
    @TaxType VARCHAR(30),
    @Currency VARCHAR(3),
    @VendorID INT,
    @DeliveryAt NVARCHAR(200) = NULL,
    @PaymentTerm NVARCHAR(100) = NULL,
    @RefNo VARCHAR(30) = NULL,
    @RefDate DATE = NULL,
    @Department NVARCHAR(50) = NULL,
    @FreightType VARCHAR(20) = NULL,
    @Remarks NVARCHAR(500) = NULL,
    @Status VARCHAR(10),
    @EntryBy NVARCHAR(50),
    @Items dbo.POItemType READONLY,
    @POID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF EXISTS (SELECT 1 FROM dbo.PurchaseOrders WHERE PONO = @PONO)
        THROW 50001, 'PONO already exists.', 1;

    IF NOT EXISTS (SELECT 1 FROM @Items)
        THROW 50002, 'Add at least one item.', 1;

    IF EXISTS (SELECT 1 FROM @Items WHERE ItemID NOT IN (SELECT ItemID FROM dbo.ItemMaster))
        THROW 50003, 'Item not found in item master.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.VendorMaster WHERE VendorID = @VendorID)
        THROW 50005, 'Vendor not found in vendor master.', 1;

    BEGIN TRAN;

    INSERT INTO dbo.PurchaseOrders
        (PONO, PODate, ValidTill, EstDate, BranchName, POType, TaxType, Currency,
         VendorID, VendorName, VendorAddress, VendorGSTNo, DeliveryAt,
         PaymentTerm, RefNo, RefDate, Department, FreightType, Remarks, TotalQty, TotalAmount, Status, EntryBy)
    SELECT
        @PONO, @PODate, @ValidTill, @EstDate, @BranchName, @POType, @TaxType, @Currency,
        VendorID, VendorName, Address, GSTNo, @DeliveryAt,
        @PaymentTerm, @RefNo, @RefDate, @Department, @FreightType, @Remarks,
        (SELECT SUM(Qty) FROM @Items), (SELECT SUM(ROUND(Qty * Rate, 2)) FROM @Items), @Status, @EntryBy
    FROM dbo.VendorMaster
    WHERE VendorID = @VendorID;

    SET @POID = SCOPE_IDENTITY();

    INSERT INTO dbo.PurchaseOrderItems (POID, SeqNo, ItemID, HSNCode, TaxRate, UOM, Qty, Rate, Amount)
    SELECT @POID, i.SeqNo, i.ItemID, m.HSNCode, m.TaxRate, m.UOM, i.Qty, i.Rate, ROUND(i.Qty * i.Rate, 2)
    FROM @Items i
    INNER JOIN dbo.ItemMaster m ON m.ItemID = i.ItemID;

    COMMIT;
END
GO

CREATE OR ALTER PROCEDURE dbo.PurchaseOrder_Update
    @POID INT,
    @PONO VARCHAR(30),
    @PODate DATE,
    @ValidTill DATE = NULL,
    @EstDate DATE = NULL,
    @BranchName NVARCHAR(100) = NULL,
    @POType VARCHAR(30),
    @TaxType VARCHAR(30),
    @Currency VARCHAR(3),
    @VendorID INT,
    @DeliveryAt NVARCHAR(200) = NULL,
    @PaymentTerm NVARCHAR(100) = NULL,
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

    IF NOT EXISTS (SELECT 1 FROM dbo.PurchaseOrders WHERE POID = @POID)
        THROW 50004, 'Purchase Order not found.', 1;

    IF EXISTS (SELECT 1 FROM dbo.PurchaseOrders WHERE PONO = @PONO AND POID <> @POID)
        THROW 50001, 'PONO already exists.', 1;

    IF NOT EXISTS (SELECT 1 FROM @Items)
        THROW 50002, 'Add at least one item.', 1;

    IF EXISTS (SELECT 1 FROM @Items WHERE ItemID NOT IN (SELECT ItemID FROM dbo.ItemMaster))
        THROW 50003, 'Item not found in item master.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.VendorMaster WHERE VendorID = @VendorID)
        THROW 50005, 'Vendor not found in vendor master.', 1;

    BEGIN TRAN;

    UPDATE p
    SET PONO = @PONO,
        PODate = @PODate,
        ValidTill = @ValidTill,
        EstDate = @EstDate,
        BranchName = @BranchName,
        POType = @POType,
        TaxType = @TaxType,
        Currency = @Currency,
        VendorID = v.VendorID,
        VendorName = v.VendorName,
        VendorAddress = v.Address,
        VendorGSTNo = v.GSTNo,
        DeliveryAt = @DeliveryAt,
        PaymentTerm = @PaymentTerm,
        RefNo = @RefNo,
        RefDate = @RefDate,
        Department = @Department,
        FreightType = @FreightType,
        Remarks = @Remarks,
        TotalQty = (SELECT SUM(Qty) FROM @Items),
        TotalAmount = (SELECT SUM(ROUND(Qty * Rate, 2)) FROM @Items),
        Status = @Status,
        EntryBy = @EntryBy
    FROM dbo.PurchaseOrders p
    INNER JOIN dbo.VendorMaster v ON v.VendorID = @VendorID
    WHERE p.POID = @POID;

    DELETE FROM dbo.PurchaseOrderItems WHERE POID = @POID;

    INSERT INTO dbo.PurchaseOrderItems (POID, SeqNo, ItemID, HSNCode, TaxRate, UOM, Qty, Rate, Amount)
    SELECT @POID, i.SeqNo, i.ItemID, m.HSNCode, m.TaxRate, m.UOM, i.Qty, i.Rate, ROUND(i.Qty * i.Rate, 2)
    FROM @Items i
    INNER JOIN dbo.ItemMaster m ON m.ItemID = i.ItemID;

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

IF NOT EXISTS (SELECT 1 FROM dbo.ItemMaster)
INSERT INTO dbo.ItemMaster (ItemName, HSNCode, TaxRate, UOM)
VALUES
    (N'TMT Steel Bar 12mm', '7214', 18, 'KGS'),
    (N'Portland Cement', '2523', 18, 'BAG'),
    (N'Copper Wire', '7408', 18, 'KGS'),
    (N'LED Bulb 9W', '8539', 18, 'NOS'),
    (N'Engine Oil', '2710', 18, 'LTR'),
    (N'NPK Fertilizer', '3105', 5, 'KGS');
GO

IF NOT EXISTS (SELECT 1 FROM dbo.PurchaseOrders)
BEGIN
    DECLARE @Items dbo.POItemType, @POID INT, @Vendor1 INT, @Vendor2 INT;

    SELECT @Vendor1 = MIN(VendorID), @Vendor2 = MAX(VendorID) FROM dbo.VendorMaster;

    INSERT INTO @Items (SeqNo, ItemID, Qty, Rate)
    SELECT 1, ItemID, 500, 62.50 FROM dbo.ItemMaster WHERE ItemName = N'TMT Steel Bar 12mm'
    UNION ALL
    SELECT 2, ItemID, 100, 380 FROM dbo.ItemMaster WHERE ItemName = N'Portland Cement';

    EXEC dbo.PurchaseOrder_Insert
        @PONO = 'PO-0001', @PODate = '2026-12-01', @ValidTill = '2026-12-31', @EstDate = '2026-12-15',
        @BranchName = N'Head Office', @POType = 'Purchase Order', @TaxType = 'GST Purchase', @Currency = 'INR',
        @VendorID = @Vendor1, @DeliveryAt = N'Main Godown', @PaymentTerm = N'30 Days',
        @RefNo = 'QT-101', @RefDate = '2026-11-28', @Department = N'Civil', @FreightType = 'Paid',
        @Remarks = N'Sample order', @Status = 'Book', @EntryBy = N'Admin', @Items = @Items, @POID = @POID OUTPUT;

    DELETE FROM @Items;

    INSERT INTO @Items (SeqNo, ItemID, Qty, Rate)
    SELECT 1, ItemID, 50, 95.75 FROM dbo.ItemMaster WHERE ItemName = N'LED Bulb 9W';

    EXEC dbo.PurchaseOrder_Insert
        @PONO = 'PO-0002', @PODate = '2026-12-05', @BranchName = N'Head Office', @POType = 'Purchase Order',
        @TaxType = 'IGST Purchase', @Currency = 'INR', @VendorID = @Vendor2,
        @DeliveryAt = N'Site Office', @PaymentTerm = N'Advance', @Department = N'Electrical',
        @FreightType = 'To Pay', @Status = 'Auth', @EntryBy = N'Admin', @Items = @Items, @POID = @POID OUTPUT;
END
GO
