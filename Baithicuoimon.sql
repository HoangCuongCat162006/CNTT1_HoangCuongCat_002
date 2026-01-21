drop database if exists Bailam;
create database Bailam;
use Bailam;

drop database if exists customers;
drop database if exists insurance_packages;
drop database if exists policies;
drop database if exists claims;
drop database if exists claim_processing_log;

-- Phan 1

-- bang customer
create table customers (
  customer_id char(10) primary key,
  full_name varchar(100) not null,
  phone_number varchar(20) not null unique,
  email varchar(100) not null,
  join_date date not null default (current_date)
);

-- bang insurance_packages
create table insurance_packages (
  package_id char(5) primary key,
  package_name varchar(100) not null,
  max_limit bigint not null,
  base_premium bigint not null,
  check (max_limit > 0),
  check (base_premium > 0)
);

-- bang policies
create table policies (
  policy_id char(6) primary key,
  customer_id char(4) not null,
  package_id char(5) not null,
  start_date date not null,
  end_date date not null,
  status enum('Active','Expired','Cancelled') not null default 'Active',
  check (end_date > start_date),
  constraint fk_policies_customers
  foreign key (customer_id) references customers(customer_id),
  constraint fk_policies_packages
  foreign key (package_id) references insurance_packages(package_id)
);

-- bang claims
create table claims (
  claim_id char(6) primary key,
  policy_id char(6) not null,
  claim_date date not null,
  claim_amount bigint not null,
  status enum('Pending','Approved','Rejected') not null default 'Pending',
  check (claim_amount > 0),
  constraint fk_claims_policies
  foreign key (policy_id) references policies(policy_id)
  on delete cascade
);

create table claim_processing_log (
  log_id varchar(10) primary key,
  claim_id char(6) null,
  action_detail varchar(255) not null,
  recorded_at datetime not null default current_timestamp,
  processor varchar(50) not null,
  constraint fk_log_claims
  foreign key (claim_id) references claims(claim_id)
  on delete set null
);


insert into customers (customer_id, full_name, phone_number, email, join_date) 
values
('C001','Nguyen Hoang Long','0901112223','long.nh@gmail.com','2024-01-15'),
('C002','Tran Thi Kim Anh','0988877766','anh.tk@yahoo.com','2024-03-10'),
('C003','Le Hoang Nam','0903334445','nam.lh@outlook.com','2025-05-20'),
('C004','Pham Minh Duc','0355556667','duc.pm@gmail.com','2025-08-12'),
('C005','Hoang Thu Thao','0779998881','thao.ht@gmail.com','2026-01-01');

insert into insurance_packages (package_id, package_name, max_limit, base_premium) 
values
('PKG01','Bảo hiểm Sức khỏe Gold',500000000,5000000),
('PKG02','Bảo hiểm Ô tô Liberty',1000000000,15000000),
('PKG03','Bảo hiểm Nhân thọ An Bình',2000000000,25000000),
('PKG04','Bảo hiểm Du lịch Quốc tế',100000000,1000000),
('PKG05','Bảo hiểm Tai nạn 24/7',200000000,2500000);


insert into policies (policy_id, customer_id, package_id, start_date, end_date, status) 
values
('POL101','C001','PKG01','2024-01-15','2025-01-15','Expired'),
('POL102','C002','PKG02','2024-03-10','2026-03-10','Active'),
('POL103','C003','PKG03','2025-05-20','2035-05-20','Active'),
('POL104','C004','PKG04','2025-08-12','2025-09-12','Expired'),
('POL105','C005','PKG01','2026-01-01','2027-01-01','Active');


insert into claims (claim_id, policy_id, claim_date, claim_amount, status) 
values
('CLM901','POL102','2024-06-15',12000000,'Approved'),
('CLM902','POL103','2025-10-20',50000000,'Pending'),
('CLM903','POL101','2024-11-05',5500000,'Approved'),
('CLM904','POL105','2026-01-15',2000000,'Rejected'),
('CLM905','POL102','2025-02-10',120000000,'Approved');


insert into claim_processing_log (log_id, claim_id, action_detail, recorded_at, processor) 
values
('L001','CLM901','Đã nhận hồ sơ hiện trường','2024-06-15 09:00:00','Admin_01'),
('L002','CLM901','Chấp nhận bồi thường xe tai nạn','2024-06-20 14:30:00','Admin_01'),
('L003','CLM902','Đang thẩm định hồ sơ bệnh án','2025-10-21 10:00:00','Admin_02'),
('L004','CLM904','Từ chối do lỗi cố ý của khách hàng','2026-01-16 16:00:00','Admin_03'),
('L005','CLM905','Đã thanh toán qua chuyển khoản','2025-02-15 08:30:00','Accountant_01');

-- tang phi bao hiem co ban 
-- xoa log ghi nhan truoc 20/06/2025


-- phan 2
-- cau 1
select *
from policies
where status = 'Active'
  and end_date >= '2026-01-01'
  and end_date <= '2026-12-31';

-- cau 2:
select full_name, email
from customers
where full_name like '%Hoàng%'
  and join_date >= '2025-01-01';

-- cau 3
select *
from claims
order by claim_amount desc
limit 3 offset 1;

-- phan 3
-- cau 1
select
  c.full_name,
  ip.package_name,
  p.start_date,
  cl.claim_amount
from customers c
join policies p on p.customer_id = c.customer_id
join insurance_packages ip on ip.package_id = p.package_id
left join claims cl on cl.policy_id = p.policy_id
order by c.customer_id, p.policy_id, cl.claim_id;

-- cau 2
select
  c.customer_id,
  c.full_name,
  sum(cl.claim_amount) as total_approved_amount
from customers c
join policies p on p.customer_id = c.customer_id
join claims cl on cl.policy_id = p.policy_id
where cl.status = 'Approved'
group by c.customer_id, c.full_name
having sum(cl.claim_amount) > 50000000;

-- cau 3
select
  ip.package_id,
  ip.package_name,
  count(distinct p.customer_id) as customer_count
from insurance_packages ip
join policies p on p.package_id = ip.package_id
group by ip.package_id, ip.package_name
order by customer_count desc
limit 1;

-- phan 4
-- cau 1
create index idx_policy_status_date on policies (status, start_date);

-- cau 2
create or replace view vw_customer_summary as
select
  c.full_name,
  count(p.policy_id) as policy_count,
  ifnull(sum(case when p.status = 'Active' then ip.base_premium else 0 end), 0) as total_active_premium
from customers c
left join policies p on p.customer_id = c.customer_id
left join insurance_packages ip on ip.package_id = p.package_id
group by c.customer_id, c.full_name;

-- test 
select * from vw_customer_summary;


-- phan 5
-- cau 1
delimiter //

-- trigger phu: tu dong tao log_id neu insert log_id = null
drop trigger if exists trg_log_auto_id//
create trigger trg_log_auto_id
before insert on claim_processing_log
for each row
begin
  declare v_next int;

  if new.log_id is null or new.log_id = '' then
    select ifnull(max(cast(substring(log_id, 2) as unsigned)), 0) + 1
      into v_next
    from claim_processing_log
    where log_id like 'L%';

    set new.log_id = concat('L', lpad(v_next, 3, '0'));
  end if;
end//
-- cau 1: khi claim chuyen sang approved thi tu dong ghi log
drop trigger if exists trg_after_claim_approved//
create trigger trg_after_claim_approved
after update on claims
for each row
begin
  if old.status <> 'Approved' and new.status = 'Approved' then
    insert into claim_processing_log (log_id, claim_id, action_detail, recorded_at, processor)
    values (null, new.claim_id, 'payment processed to customer', now(), 'system');
  end if;
end//

delimiter ;
-- cau 2 

delimiter //
drop trigger if exists trg_block_delete_active_policy//
create trigger trg_block_delete_active_policy
before delete on policies
for each row
begin
  if old.status = 'Active' then
    signal sqlstate '45000'
      set message_text = 'cannot delete policy because status is active';
  end if;
end//

delimiter ;














