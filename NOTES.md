# NOTES - BidNile Database Assignment
 
**Name:** Jessica Wael Khalaf
**Group:** 3
 
---
 
 
### 1. My 4 schemas
 
- **Membership:** Country, City, Member, Wallet. Everything about the person and his account.
- **Operations:** Warehouse, Employee. Where items are kept and who works there.
- **Catalogue:** Category, Item, ItemPhoto. What we sell and how it is grouped.
- **Trading:** Auction, Bid, AuctionFollow. What happens during a sale.


### 2. Relationships
 
- **1:1 Member - Wallet:** the wallet uses MemberID as its PK, so each member has only one wallet.
- **1:1 Warehouse - Employee (manager):** ManagerEmployeeID is UNIQUE, so one person manages one warehouse
- **1:N:** the FK goes on the "many" side. Examples: City has many Members, Category has many Items.
- **Recursive Member - Member:** InvitedBy points to another member in the same table.
- **Recursive Category - Category:** ParentCategoryCode points to another category in the same table. Top-level ones have NULL.
- **M:N Member - Auction (Bid):** Bid is the middle table. It has its own ID (BidId) because a member can bid many times on one auction.
- **M:N Member - Auction (AuctionFollow):** the PK is (AuctionID, MemberID), so nobody follows the same auction twice.
- **Circular Warehouse - Employee:** each one points to the other. Both FKs are added with ALTER in 3.1.
- **Weak entity ItemPhoto:** its PK is (ItemID, Position). If the item is deleted, its photos are deleted too (ON DELETE CASCADE).
- **Item - Member twice:** the item has a seller and an inspector, both pointing to Member. A CHECK makes sure they are not the same person.

### 3. Data types
 
- **GUID for members:** the phone creates the ID before it reaches the server, so it cannot be 1, 2, 3. A GUID is unique everywhere, so there is no clash.
- **BIGINT for bids:** we will have more than 2.1 billion bids, and INT stops at about 2.1 billion.
- **FLOAT for GPS:** the coordinates are approximate and have many decimals, so exact precision is not needed.
- **DECIMAL for money:** money must be exact. FLOAT can round numbers (like 0.1 becomes 0.1000000001), so we avoid it for money.
- **DATETIMEOFFSET for auctions:** auctions run in Cairo, Riyadh and Dubai, which have different time zones. The offset has to be saved with the time, or we cannot tell when the auction really ends.

### 4. Why the circular relationship is not in CREATE TABLE
 
Warehouse and Employee are related to each other. Each table needs the other one, so I created both tables first and added the foreign keys later using ALTER TABLE.
 
### 6. Errors in 3.6 and 3.11
 
- **3.6:** I couldn't change MaxItems from INT to SMALLINT because the CHECK constraint `CK_Warehouse_Capacity` is on that column so I dropped the CHECK and changed the type, then added the CHECK again with `> 0` and `<= 30000`
  
- **3.11:** I couldn't drop IsVerified because the DEFAULT constraint `DF_Member_IsVerified` is on that column. I dropped the DEFAULT first, then the column.



### 7. The hand trace from Task 5
 
| index i | nums[i] | prefix[i] | suffix[i] | answer[i] |
|---|---|---|---|---|
| 0 | 1 | 1 (nothing before) | 2 × 3 × 4 = 24 | 1 × 24 = 24 |
| 1 | 2 | 1 | 3 × 4 = 12 | 1 × 12 = 12 |
| 2 | 3 | 1 × 2 = 2 | 4 | 2 × 4 = 8 |
| 3 | 4 | 1 × 2 × 3 = 6 | 1 (nothing after) | 6 × 1 = 6 |
 
**Result:** `[24, 12, 8, 6]`, which matches the expected output.