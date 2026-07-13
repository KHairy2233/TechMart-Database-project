--create databse

use master 
create database smart_home
 on primary
 (
 name = smart_homedb_data,
 filename = 'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\DATA\smart_homedb_data.mdf',
 size = 50MB,
 maxsize = 500MB,
 filegrowth = 20MB
 )
 log on 
 (
 name = smart_homedb_log,
 filename = 'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\DATA\smart_homedb_log.ldf',
 size = 50MB,
 maxsize = 500MB,
 filegrowth = 20MB
 )

create schema products;

--create table products

create table smart_home_products
(
item_id int primary key identity(100,1),
item_name varchar(150) not null,
brand varchar(50),
retail_price decimal(7,2),
quantity int default 0
);


-- add coulmn in table products
alter table smart_home_products 
add  voice_controlled varchar(10);

-- change name of column ratail_price
EXEC sp_rename 
    'smart_home_products.retail_price',
    'unit_price',
    'COLUMN';

    -- insert values in table products
insert into smart_home_products values
('Smart Wi-Fi Plug','TP-Link',100, 12,'yes' ),
('Smart Thermostat','Nest', 249.99,12 , 'yes' ),
('Robotic Vacuum S10','Roborock', 499.99, 0, 'no' );
update  smart_home_products 
set unit_price = 19.99 where item_id = 100

-- update values

update smart_home_products 
set unit_price =  unit_price + 15 where brand = 'Nest';



--delete values

delete from smart_home_products 
where item_id= 102
-- critical thinking question 1
-- when use truncate then drop  trucate will delete all values from table without delete columns but drop delete the entire table with columns  



-- create tables customers and orders
create table customers
(
    customer_id int IDENTITY(101,1) primary key,
    customer_name varchar(100) NOT NULL
);
insert into  customers (customer_name)
values
('Ahmed Ali'),
('Mohamed Hassan'),
('Sara Adel'),
('Omar Mahmoud'),
('Mona Samy');

create table orders
(
    order_id int primary key identity(5001,1) ,
    customer_id int NOT NULL,
    product_id int NOT NULL,
    amount decimal(7,2) NOT NULL,
    status varchar(20) NOT NULL,
    constraint fk_orders_customers
    foreign key (customer_id)
    references customers(customer_id),
    constraint fk_orders_products
    foreign key (product_id)
    references smart_home_products( item_id)
    );
     
   insert into orders
( customer_id, product_id, amount, status)
values
(101,100,19.99,'Completed'),
(102,101,264.99,'Completed');




-- create users and grant permissions 
CREATE LOGIN clerk_jimmy
WITH PASSWORD = 'Jimmy@123';

use smart_home
CREATE USER clerk_jimmy
FOR LOGIN clerk_jimmy;


grant select, update
on smart_home_products
to clerk_jimmy;


create login auditor_sara
with password = '@sara123';

use smart_home 
create user auditor_sara
for login auditor_sara;


grant select 
on smart_home_products 
to auditor_sara;

grant select 
on orders 
to auditor_sara;


-- revoke permissions
 revoke update 
 on smart_home_products
 from clerk_jimmy;

   

   -- procedure to add customer
 create procedure AddCustomer(
 @customer_name varchar(50)
 )
 as begin
 insert into customers(customer_name)
 values (@customer_name);
 end;
  



  -- procedure for add order using transaction and commit
create procedure Buyproduct
(
    @customerID int ,
    @productID int,
    @Amount decimal(7,2)
)
as 
begin 
  begin transaction;
   update smart_home_products
   set quantity = quantity- 1 where item_id = @productID
   insert into orders (customer_id, product_id, amount, status)
    values(@customerID, @productID, @Amount, 'Completed');


 commit transaction;
 end;

 exec AddCustomer 
 @customer_name = 'mohamed ahmed'


 
 exec Buyproduct
    @customerID = 107,
    @productID = 101,
    @Amount = 50.99;



    -- rollback
    begin transaction;
    delete from orders 
     rollback;




     -- Using save transaction and rollback
begin transaction;

update smart_home_products
set quantity = quantity - 1
where item_id = 100;

save transaction stock_updated;

update smart_home_products
set item_name = 'Super Premium Laptops'
where item_id = 100;

rollback transaction stock_updated;

commit transaction;



--critcal thinking question 2
--No. Another database administrator cannot see the new permission because the transaction has not been committed yet