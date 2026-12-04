
# 🏦 BidNile Online Auctions — Database Design & SQL Server DDL

> .NET Diploma · Cycle 1 · Simulation Academy

## 👩‍💻 Student Information

|                |                      |
| -------------- | -------------------- |
| **Name**       | Jessica Wael Khalaf  |
| **Group / ID** | Group 3              |
| **Assignment** | Database Design & SQL Server DDL |

---

## 📌 Overview

This project focuses on designing and implementing a relational database for **BidNile**, an online auction platform.

It covers relational mapping, database creation using SQL Server DDL, modifying tables with ALTER statements, data entry using SSMS Wizard, and solving LeetCode 238 using C#.

---

## 📂 Project Structure

```text
.
├── docs/
│   ├── mapping.png
│   └── erd.png
│   
├── database/
│   └── BidNile.sql
│
├── dsa/
│   └── ProductExceptSelf.cs
├── NOTES.md
└── README.md
```

---

## ✅ Tasks Overview

| **Task** | **Description** | **Deliverable** |
| -------- | --------------- | --------------- |
| 1 | Relational mapping and 4 schemas | mapping.png |
| 2 | Database, tables, and constraints | BidNile.sql |
| 3 | 12 database modifications using ALTER | BidNile.sql |
| 5 | Product Except Self — Prefix & Suffix (two approaches) | ProductExceptSelf.cs |

---

## 🗄️ Database Schemas

- **Membership:** Country, City, Member, Wallet
- **Operations:** Warehouse, Employee
- **Catalogue:** Category, Item, ItemPhoto
- **Trading:** Auction, Bid
- **Marketing:** AuctionFollow (added in Task 3.12)

---

## 💻 Task 5 — DSA

Implemented LeetCode 238 using two approaches:

- **5.1:** Prefix and Suffix arrays — O(n) time, O(n) space.
- **5.2:** Optimized approach — O(n) time, O(1) auxiliary space.

**Example:**

Input: `[1, 2, 3, 4]`

Output: `[24, 12, 8, 6]`

Both approaches executed successfully.

---

## 🛠️ Technologies Used

- C#
- .NET
- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
- Visual Studio
- Git & GitHub
