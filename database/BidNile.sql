CREATE DATABASE BidNile;
GO
USE BidNile;
GO
CREATE SCHEMA Membership;
GO
CREATE SCHEMA Operations;
GO
CREATE SCHEMA Catalogue;
GO
CREATE SCHEMA Trading;
GO

Create table Membership.Country (
  CountryCode CHAR(2) CONSTRAINT PK_Country PRIMARY key CONSTRAINT CK_Country_CountryCode check (CountryCode IN ('EG','SA','AE')),
  NameEn VARCHAR(60) NOT NULL CONSTRAINT UQ_Country_NameEn UNIQUE,
  NameAr NVARCHAR(60) NOT NULL,
     PhoneCode VARCHAR(5) NOT NULL
);

Create table Membership.City (
  CityID INT IDENTITY(1,1) CONSTRAINT PK_City PRIMARY key,
     Name NVARCHAR(60) NOT NULL,
  CountryCode CHAR(2) NOT NULL,
  CONSTRAINT UQ_City_CountryCode_Name UNIQUE (CountryCode, Name)
);

Create table Membership.Member (
  MemberID UNIQUEIDENTIFIER CONSTRAINT DF_Member_MemberID default NEWID() CONSTRAINT PK_Member PRIMARY key,
  FullName NVARCHAR(100) NOT NULL,
  Email VARCHAR(254) NOT NULL CONSTRAINT UQ_Member_Email UNIQUE,
     PhoneNumber VARCHAR(16) NOT NULL,
  NationalID VARCHAR(20) NOT NULL CONSTRAINT UQ_Member_NationalID UNIQUE,
  DateOfBirth DATE NOT NULL CONSTRAINT CK_Member_DateOfBirth check (DATEADD(YEAR, 18, DateOfBirth) <= GETDATE()),
  IsVerified BIT NOT NULL CONSTRAINT DF_Member_IsVerified default 0,
     RegisteredAt DATETIME2(3) NOT NULL CONSTRAINT DF_Member_RegisteredAt default SYSUTCDATETIME(),
  CityID INT NOT NULL,
  InvitedBy UNIQUEIDENTIFIER NULL
);


Create table Membership.Wallet (
  MemberID UNIQUEIDENTIFIER CONSTRAINT PK_Wallet PRIMARY key,
  Balance DECIMAL(12,2) NOT NULL CONSTRAINT DF_Wallet_Balance default 0 CONSTRAINT CK_Wallet_Balance check (Balance >= 0),
  HeldAmount DECIMAL(12,2) NOT NULL CONSTRAINT DF_Wallet_HeldAmount default 0 CONSTRAINT CK_Wallet_HeldAmount check (HeldAmount >= 0),
     Currency CHAR(3) NOT NULL CONSTRAINT DF_Wallet_Currency default 'EGP',
  UpdatedAt DATETIME2(3) NOT NULL CONSTRAINT DF_Wallet_UpdatedAt default SYSUTCDATETIME(),
    CONSTRAINT CK_Wallet_Held_Not_Above_Balance check (HeldAmount <= Balance)
);

Create table Operations.Warehouse (
  WarehouseID INT IDENTITY(1,1) CONSTRAINT PK_Warehouse PRIMARY key,
  Name NVARCHAR(80) NOT NULL CONSTRAINT UQ_Warehouse_Name UNIQUE,
  Capacity INT NOT NULL CONSTRAINT CK_Warehouse_Capacity check (Capacity > 0),
     Latitude FLOAT NOT NULL CONSTRAINT CK_Warehouse_Latitude check (Latitude BETWEEN -90 AND 90),
  Longitude FLOAT NOT NULL CONSTRAINT CK_Warehouse_Longitude check (Longitude BETWEEN -180 AND 180),
  CityID INT NOT NULL,
  ManagerEmployeeID INT NULL,
     ManagerSince DATE NULL
);

CREATE UNIQUE INDEX UQ_Warehouse_ManagerEmployeeID ON Operations.Warehouse (ManagerEmployeeID) WHERE ManagerEmployeeID IS NOT NULL;


Create table Operations.Employee (
     EmployeeID INT IDENTITY(1,1) CONSTRAINT PK_Employee PRIMARY key,
  MemberID UNIQUEIDENTIFIER NOT NULL CONSTRAINT UQ_Employee_MemberID UNIQUE,
  WarehouseID INT NOT NULL
);


Create table Catalogue.Category (
  CategoryCode INT CONSTRAINT PK_Category PRIMARY key,
  NameEn VARCHAR(50) NOT NULL CONSTRAINT UQ_Category_NameEn UNIQUE,
  NameAr NVARCHAR(50) NULL,
     CommissionPercent DECIMAL(4,2) NOT NULL CONSTRAINT CK_Category_CommissionPercent check (CommissionPercent BETWEEN 0 AND 30),
  ParentCategoryCode INT NULL
);


Create table Catalogue.Item (
     ItemID INT IDENTITY(1,1) CONSTRAINT PK_Item PRIMARY key,
  Title NVARCHAR(150) NOT NULL,
  Description NVARCHAR(MAX) NULL,
  ConditionScore TINYINT NOT NULL CONSTRAINT CK_Item_ConditionScore check (ConditionScore BETWEEN 1 AND 10),
     Specifications NVARCHAR(MAX) NOT NULL CONSTRAINT CK_Item_Specifications check (ISJSON(Specifications) = 1),
  ListedAt DATETIME2(3) NOT NULL CONSTRAINT DF_Item_ListedAt default SYSUTCDATETIME(),
  SellerMemberId UNIQUEIDENTIFIER NOT NULL,
  InspectorMemberId UNIQUEIDENTIFIER NULL,
     CategoryCode INT NOT NULL,
  WarehouseId INT NULL,
    CONSTRAINT CK_Item_Seller_Not_Inspector check (SellerMemberId <> InspectorMemberId)
);


Create table Catalogue.ItemPhoto (
  ItemID INT NOT NULL,
  Position TINYINT NOT NULL CONSTRAINT CK_ItemPhoto_Position check (Position BETWEEN 1 AND 20),
  URL VARCHAR(500) NOT NULL,
     IsMain BIT NOT NULL CONSTRAINT DF_ItemPhoto_IsMain default 0,
  CONSTRAINT PK_ItemPhoto PRIMARY key (ItemID, Position)
);


Create table Trading.Auction (
     AuctionId INT IDENTITY(1,1) CONSTRAINT PK_Auction PRIMARY key,
  ItemID INT NOT NULL,
  StartingPrice DECIMAL(12,2) NOT NULL CONSTRAINT CK_Auction_StartingPrice check (StartingPrice > 0),
  ReservePrice DECIMAL(12,2) NULL,
     BidIncrement DECIMAL(12,2) NOT NULL CONSTRAINT DF_Auction_BidIncrement default 50.00,
     StartsAt DATETIMEOFFSET NOT NULL,
  EndsAt DATETIMEOFFSET NOT NULL,
  Status VARCHAR(15) NOT NULL CONSTRAINT DF_Auction_Status default 'Draft' CONSTRAINT CK_Auction_Status check (Status IN ('Draft','Live','Ended','Cancelled')),
    CONSTRAINT CK_Auction_Reserve_Not_Below_Start check (ReservePrice IS NULL OR ReservePrice >= StartingPrice),
  CONSTRAINT CK_Auction_End_After_Start check (EndsAt > StartsAt)
);

Create table Trading.Bid (
     BidId BIGINT IDENTITY(1,1) CONSTRAINT PK_Bid PRIMARY key,
  AuctionId INT NOT NULL,
MemberId UNIQUEIDENTIFIER NOT NULL,
  Amount DECIMAL(12,2) NOT NULL CONSTRAINT CK_Bid_Amount check (Amount > 0),
     PlacedAt DATETIME2(3) NOT NULL CONSTRAINT DF_Bid_PlacedAt default SYSUTCDATETIME(),
  IpAddress VARCHAR(45) NOT NULL,
  CONSTRAINT UQ_Bid_AuctionId_Amount UNIQUE (AuctionId, Amount)
);

Create table Trading.AuctionFollow (
  AuctionId INT NOT NULL,
MemberId UNIQUEIDENTIFIER NOT NULL,
  FollowedAt DATETIME2(3) NOT NULL CONSTRAINT DF_AuctionFollow_FollowedAt default SYSUTCDATETIME(),
  CONSTRAINT PK_AuctionFollow PRIMARY key (AuctionId, MemberId)
);
GO


-- 3.1
Alter TABLE Membership.City add constraint FK_City_Country foreign key (CountryCode) REFERENCES Membership.Country (CountryCode);
Alter TABLE Membership.Member add constraint FK_Member_City foreign key (CityID) REFERENCES Membership.City (CityID);
Alter TABLE Membership.Member add constraint FK_Member_Member foreign key (InvitedBy) REFERENCES Membership.Member (MemberID);
Alter TABLE Membership.Wallet add constraint FK_Wallet_Member foreign key (MemberID) REFERENCES Membership.Member (MemberID);
Alter TABLE Operations.Warehouse add constraint FK_Warehouse_City foreign key (CityID) REFERENCES Membership.City (CityID);

Alter TABLE Operations.Warehouse add constraint FK_Warehouse_Employee foreign key (ManagerEmployeeID) REFERENCES Operations.Employee (EmployeeID);
Alter TABLE Operations.Employee add constraint FK_Employee_Member foreign key (MemberID) REFERENCES Membership.Member (MemberID);
Alter TABLE Operations.Employee add constraint FK_Employee_Warehouse foreign key (WarehouseID) REFERENCES Operations.Warehouse (WarehouseID);
Alter TABLE Catalogue.Category add constraint FK_Category_Category foreign key (ParentCategoryCode) REFERENCES Catalogue.Category (CategoryCode);
Alter TABLE Catalogue.Item add constraint FK_Item_Member_Seller foreign key (SellerMemberId) REFERENCES Membership.Member (MemberID);
Alter TABLE Catalogue.Item add constraint FK_Item_Member_Inspector foreign key (InspectorMemberId) REFERENCES Membership.Member (MemberID);
Alter TABLE Catalogue.Item add constraint FK_Item_Category foreign key (CategoryCode) REFERENCES Catalogue.Category (CategoryCode);

Alter TABLE Catalogue.Item add constraint FK_Item_Warehouse foreign key (WarehouseId) REFERENCES Operations.Warehouse (WarehouseID);
Alter TABLE Catalogue.ItemPhoto add constraint FK_ItemPhoto_Item foreign key (ItemID) REFERENCES Catalogue.Item (ItemID) ON DELETE CASCADE;
Alter TABLE Trading.Auction add constraint FK_Auction_Item foreign key (ItemID) REFERENCES Catalogue.Item (ItemID);
Alter TABLE Trading.Bid add constraint FK_Bid_Auction foreign key (AuctionId) REFERENCES Trading.Auction (AuctionId);
Alter TABLE Trading.Bid add constraint FK_Bid_Member foreign key (MemberId) REFERENCES Membership.Member (MemberID);
Alter TABLE Trading.AuctionFollow add constraint FK_AuctionFollow_Auction foreign key (AuctionId) REFERENCES Trading.Auction (AuctionId);
Alter TABLE Trading.AuctionFollow add constraint FK_AuctionFollow_Member foreign key (MemberId) REFERENCES Membership.Member (MemberID);

Alter TABLE Membership.Member ADD AppLanguage CHAR(2) NOT NULL CONSTRAINT DF_Member_AppLanguage default 'ar' CONSTRAINT CK_Member_AppLanguage check (AppLanguage IN ('ar','en'));
Alter TABLE Catalogue.Item ADD IsFeatured BIT NOT NULL CONSTRAINT DF_Item_IsFeatured default 0;

exec sp_rename 'Trading.Bid.IpAddress', 'DeviceIp', 'COLUMN';

ALTER TABLE Operations.Warehouse
DROP CONSTRAINT CK_Warehouse_Capacity;
exec sp_rename 'Operations.Warehouse.Capacity', 'MaxItems', 'COLUMN';
GO

Alter TABLE Membership.Member ALTER COLUMN FullName NVARCHAR(150) NOT NULL;
Alter TABLE Operations.Warehouse ALTER COLUMN MaxItems SMALLINT NOT NULL;
Alter TABLE Operations.Warehouse add constraint CK_Warehouse_MaxItems check (MaxItems > 0 AND MaxItems <= 30000);
Alter TABLE Catalogue.Category drop CONSTRAINT CK_Category_CommissionPercent;
Alter TABLE Catalogue.Category add constraint CK_Category_CommissionPercent check (CommissionPercent BETWEEN 0 AND 25);
Alter TABLE Trading.Auction drop CONSTRAINT CK_Auction_Status;
Alter TABLE Trading.Auction drop CONSTRAINT DF_Auction_Status;
Alter TABLE Trading.Auction add constraint CK_Auction_Status check (Status IN ('PendingReview','Draft','Live','Ended','Cancelled'));

Alter TABLE Trading.Auction add constraint DF_Auction_Status default 'PendingReview' FOR Status;
Alter TABLE Trading.Auction ADD BuyNowPrice DECIMAL(12,2) NULL;
GO

Alter TABLE Trading.Auction with check add constraint CK_Auction_BuyNowPrice check (BuyNowPrice > StartingPrice);
Alter TABLE Membership.Member add constraint UQ_Member_PhoneNumber UNIQUE (PhoneNumber);

--3.11
Alter TABLE Membership.Member ADD VerifiedAt DATETIME2(3) NULL;
Alter TABLE Membership.Member drop CONSTRAINT DF_Member_IsVerified;
Alter TABLE Membership.Member DROP COLUMN IsVerified;
GO

--3.12
create SCHEMA Marketing;
GO
alter schema Marketing transfer Trading.AuctionFollow;
GO


