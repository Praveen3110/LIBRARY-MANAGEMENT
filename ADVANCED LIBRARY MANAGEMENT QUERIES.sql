----sql project-----
--library management system N2--

select * from books;
select * from members;
select * from branch;
select * from employees;
select * from issued_status;
select * from return_status;

/*
Task 13: 
Identify Members with Overdue Books
Write a query to identify members who have overdue books (assume a 30-day return period). 
Display the member's_id, member's name, book title, issue date, and days overdue.
*/

---issued_status==members==books==returne_status
---filter books which is returned
---overdue>30


select ist.issued_member_id,
       m.member_name,
	   b.book_title,
	   ist.issued_date,
	   rst.return_date,
	   current_Date-ist.issued_date as over_due_days
	   
from issued_status as ist
join members as m
on m.member_id=ist.issued_member_id
join books as b
on b.isbn=ist.issued_book_isbn
left join return_status as rst
on rst.issued_id=ist.issued_id
where return_date is null and (current_Date-ist.issued_date)>750
order by 1 desc;


-- 
/*    
Task 14: Update Book Status on Return
Write a query to update the status of books in the books table to "Yes" when they are returned (based on entries in the return_status table).
*/

---manually---
select * from books
where isbn='978-0-451-52994-2';

update books
set status='no'
where isbn='978-0-451-52994-2';

select * from issued_status
where issued_book_isbn='978-0-451-52994-2';

select * from return_status
where issued_id='IS130';

insert into return_status(return_id,issued_id,return_date,book_quality)
values
('RS125','IS130',CURRENT_DATE,'GOOD');

update books
set status='yes'
where isbn='978-0-451-52994-2';



delete from return_status
where issued_id='IS135';


---automatically using store procedure---
create or replace procedure add_return_records(p_return_id varchar(10),p_issued_id varchar(30),p_book_quality varchar(15))
language plpgsql
as $$

declare

v_isbn varchar(50);
v_book_name varchar(80);

begin


 --all logic and code --
 --inserting into return based on user input
 insert into return_status(return_id,issued_id,return_date,book_quality)
 values
(p_return_id,p_issued_id,CURRENT_DATE,p_book_quality);


select 
issued_book_isbn,
issued_book_name
into 
v_isbn,
v_book_name
from issued_status 
where issued_id=p_issued_id;


update books
set status='yes'
where isbn=v_isbn;

raise notice 'thank you for returning the book: %',v_book_name;


end;
$$

call add_return_records()

-------testing the store procedure function-------
call add_return_records('RS138','IS135','Good');



/*
Task 15: Branch Performance Report
Create a query that generates a performance report for each branch, showing the number of books issued, the number of books returned, and the total revenue generated from book rentals.
*/


select * from branch;

select * from issued_status;

select * from books;

select * from employees;

select * from return_status;



create table branch_performance
as
select 
      b.branch_id,
	  b.manager_id,
	  sum(rental_price)as total_revenue,
	  count(ist.issued_id)as number_book_issued,
	  count(rst.return_id) as number_of_book_returned



from issued_Status as ist
join employees as e
on e.emp_id=ist.issued_emp_id
join branch as b
on e.branch_id=b.branch_id
left join return_status as rst
on rst.issued_id=ist.issued_id
join books as bk
on ist.issued_book_isbn=bk.isbn
group by 1,2;

select * from branch_performance order by total_revenue desc;


-- Task 16: CTAS: Create a Table of Active Members
-- Use the CREATE TABLE AS (CTAS) statement to create a new table active_members containing members who have issued at least one book in the last 2 months.

create table active_members
as
select * 
from members
where member_id in (select distinct issued_member_id
from issued_status
where issued_date>=current_date-interval '66 month');


-- 
-- Task 17: Find Employees with the Most Book Issues Processed
-- Write a query to find the top 3 employees who have processed the most book issues. Display the employee name, number of books processed, and their branch.


select * from issued_status;
select * from employees;

select
e.emp_name,
ist.issued_emp_id,
count(*) as no_of_book_issued,
e.branch_id
from issued_status as ist
join employees as e
on ist.issued_emp_id=e.emp_id
join branch as b
on b.branch_id=e.branch_id
group by 1,2,4
order by no_of_book_issued desc;



/*
Task 19: Stored Procedure Objective: 

Create a stored procedure to manage the status of books in a library system. 

Description: Write a stored procedure that updates the status of a book in the library based on its issuance. 

The procedure should function as follows: 

The stored procedure should take the book_id as an input parameter. 

The procedure should first check if the book is available (status = 'yes'). 

If the book is available, it should be issued, and the status in the books table should be updated to 'no'. 

If the book is not available (status = 'no'), the procedure should return an error message indicating that the book is currently not available.
*/



select * from books;
select * from issued_status;

create or replace procedure issue_book(p_issued_id varchar(30),p_issued_member_id varchar(30),p_issued_book_isbn varchar(75),p_issued_emp_id varchar(30))
language plpgsql
as $$


declare
v_status varchar(10);

begin

 ---check is the book is available---
 select status
 into
 v_status
 from books
 where isbn=p_issued_book_isbn;

 if v_status = 'yes' then

     insert into issued_status(issued_id,issued_member_id,issued_date,issued_book_isbn,issued_emp_id)
     values
     (p_issued_id,p_issued_member_id,current_date,p_issued_book_isbn,p_issued_emp_id);
     
	 update books
	 set status = 'no'
	 where isbn=p_issued_book_isbn;
	 
	 
	 raise notice 'book records added successfully for the book isbn:%',p_issued_book_isbn;
 
 
 else
      raise notice 'sorry to infor you that the book you have requested is unavailable book_isbn:%',p_issued_book_isbn;
 
 end if;


end;
$$

call issue_book('IS155','C108','978-0-553-29698-2','E104');-----WILL BE SUCCESSUFLLY INSERTED
call issue_book('IS156','C108','978-0-375-41398-8','E104');

select * from books;