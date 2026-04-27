# 📚 Library Management System (PostgreSQL)

## 📌 Project Overview
This project is a **Library Management System built using PostgreSQL** that simulates real-world library operations.  
It helps manage **book issuing, returning, member records, and availability tracking** using SQL and stored procedures.

The main goal is to demonstrate:
- Strong database design
- Use of SQL joins and queries
- Automation using PL/pgSQL stored procedures

---

## 🎯 Objectives
- Design a structured and normalized database  
- Automate issue and return processes  
- Track book availability in real-time  
- Perform data analysis using SQL queries  

---

## 🏗️ Database Design

### 📘 Books
- isbn → unique book ID  
- book_title → name of the book  
- status → availability (yes / no)  

### 👤 Members
- member_id → unique ID  
- member_name → name of member  

### 📕 Issued Status
- issued_id → unique issue ID  
- issued_member_id → member who borrowed  
- issued_book_isbn → book ISBN  
- issued_date → issue date  
- issued_emp_id → employee handling issue  

### 📗 Return Status
- return_id → unique return ID  
- issued_id → reference to issued record  
- return_date → return date  
- book_quality → condition of returned book  

---

## ⚙️ Stored Procedures

### 🔹 Issue Book
```sql
CALL issue_book('IS155','C108','978-0-553-29698-2','E104');
```

### 🔹 Return Book
- Inserts return record  
- Updates book availability  
- Displays confirmation  

---

## 📊 Important SQL Queries

### Count how many times each book is issued
```sql
SELECT b.isbn, COUNT(ist.issued_id) AS no_issued
FROM books b
JOIN issued_status ist
ON ist.issued_book_isbn = b.isbn
GROUP BY b.isbn;
```

### Full report (issued + returned books)
```sql
SELECT ist.issued_member_id,
       m.member_name,
       b.book_title,
       ist.issued_date,
       rst.return_date
FROM issued_status ist
JOIN members m ON m.member_id = ist.issued_member_id
JOIN books b ON b.isbn = ist.issued_book_isbn
LEFT JOIN return_status rst ON rst.issued_id = ist.issued_id;
```

### Find books not returned
```sql
SELECT *
FROM issued_status ist
LEFT JOIN return_status rst
ON ist.issued_id = rst.issued_id
WHERE rst.return_id IS NULL;
```

---

## 🛠️ Setup Instructions

1. Run schemas.sql  
2. Run INSERT QUERIES FOR LIBRARY MANAGEMENT.sql  
3. Run ADVANCED LIBRARY MANAGEMENT QUERIES.sql  

---

## 🔄 Workflow

### Book Issue Flow
- Check availability  
- Issue book  
- Update status to not available  

### Book Return Flow
- Insert return record  
- Update status to available  

---

## 🧠 Concepts Used
- SQL Joins  
- GROUP BY  
- Stored Procedures  
- Conditional logic  

---

## 👨‍💻 Author
Praveen S R
