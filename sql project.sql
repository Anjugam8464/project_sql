drop database if exists library;
create database library;
use library;

create table books(
    book_id int auto_increment primary key,
    title varchar(200) not null,
    author varchar(200),
    isbn varchar(200) unique,
    copies int not null default 1,
    available int not null default 1
);

create table members(
    member_id int auto_increment primary key,
    name varchar(200) not null,
    email varchar(200) unique,
    phone varchar(20)
);

create table transactions(
    trans_id int auto_increment primary key,
    book_id  int,
    member_id int,
    issue_date date,
    due_date date,
    return_date date,
    status enum('issued','returned') default 'issued',
    foreign key (book_id) references books(book_id),
    foreign key (member_id) references members(member_id)
); 

/* Insert books */
insert into books(title,author,isbn,copies,available)
values("clean code","robert","1234678991",3,3),
      ("algorithms","thomas","1234567892",2,2),
      ("design patterns","gamma","1234567893",1,1);

/* Insert members */
insert into members(name,email,phone)
values('johnson','john@gmail.com','9846376234'),
      ('bob kumar','kumar@gmail.com','2345987655');

/* Issue book */
insert into transactions(book_id,member_id,issue_date,due_date,status)
values(1,1,curdate(),date_add(curdate(),interval 14 day),"issued");

update books
set available=available-1
where book_id=1  and available > 0;



/* List all transactions*/
select t.trans_id,b.title,m.name,t.issue_date,t.due_date,t.return_date,t.status 
from transactions as t
join books b on t.book_id=b.book_id
join members m on t.member_id=m.member_id
order by t.trans_id;

/* Not returned books */
select t.trans_id,b.title,m.name,t.issue_date,t.due_date 
from transactions as t
join books b on t.book_id=b.book_id
join members m on t.member_id=m.member_id
where t.status="issued";

select * from transactions;
select * from books;
