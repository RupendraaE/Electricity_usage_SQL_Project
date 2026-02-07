create database electricity;
use electricity;

show tables;

describe billing_info;

alter table billing_info modify billing_cycle date;

--                                                       Task - 1

alter table billing_info add column consumed_elc varchar(50);

update billing_info set consumed_elc=
case
when cost_usd >200 then "high"

when cost_usd >100 and cost_usd<200 then "medium"

else "low"

end;

select * from billing_info;




--                                                            task 2



select household_id,year,month,total_kwh as total_usage,
rank() over(order by total_kwh desc)as rank_of_usage,
case
when total_kwh > 500 then 'High'
else 'Low'
end as usage_level
from billing_info;





--                                                Task - 3


select household_id,
sum(case 
when month = 'jan' then total_kwh 
else 0 
end) as january,
sum(case
 when month = 'feb' then total_kwh 
 else 0
 end) as february,
sum(case when
 month = 'mar' then total_kwh 
 else 0
 end) as march
from billing_info group by household_id;


--                                                  Task - 4

select * from household_info;

select b.household_id,h.city,avg(total_kwh) from(select * from billing_info b join household_info h on b.household_id=h.household_id) as avg_sal;

select h.household_id,h.city,avg(m.monthly_kwh) as avg_monthly_usage from
(select household_id,year,month,sum(total_kwh) as monthly_kwh from billing_info group by household_id, year, month) m
join household_info h on m.household_id = h.household_id
group by h.household_id, h.city;




--                                                    Task - 5



select a.household_id,a.kwh_usage_ac,e.avg_outdoor_temp from (select * from appliance_usage where kwh_usage_ac >100)as a
join environmental_data e on a.household_id =e.household_id;



--                                                     Task - 6
select * from household_info;
select * from billing_info;

delimiter //
create procedure billing_region(in b_region varchar(50))
begin
select b.household_id,h.city,h.region,b.cost_usd,b.total_kwh,b.consumed_elc from billing_info b 
join household_info h on b.household_id=h.household_id where h.region=b_region;

end //

delimiter ;

call billing_region("south");


--                                                      Task - 7


delimiter //

create procedure tot_usage(in b_household_id varchar(50),inout b_total_usage double)
begin

select sum(total_kwh) into b_total_usage from billing_info where household_id=b_household_id;

end //


delimiter ;


call tot_usage("h0005",@b_total_usage);

select @b_total_usage;

select * from billing_info;
    
drop procedure tot_usage;


--                                                        Task - 8


describe billing_info;
delimiter //

create trigger auto_cost before insert on billing_info for each row
begin

set new.cost_usd = new.total_kwh * new.rate_per_kwh;

end //

delimiter ;


insert into billing_info (household_id,month,year,billing_cycle,payment_status,rate_per_kwh,total_kwh) values
('50001','jan',2025,'2025-01-01 to 2025-01-30','unpaid',0.18,1895.2199999999998);


select * from billing_info where household_id='50001';




--                                                    Task - 9

select * from billing_info;
select * from household_info;
select * from calculated_metrics;

delimiter //
create trigger after_bill_insert after insert on billing_info for each row

begin
declare h_occupants int;
declare h_kwh_per_person double;
declare h_category varchar(50);
declare h_sqft double;
declare h_kwh_per_sqft double;

select num_occupants into h_occupants from household_info where household_id=new.household_id;
select floor_area_sqft into h_sqft from household_info where household_id =new.household_id;
set h_kwh_per_person =new.total_kwh/h_occupants;
set h_kwh_per_sqft = new.total_kwh/h_sqft;

if new.total_kwh >600 then set h_category="high";

else set h_category="moderate";
end if;

insert into calculated_metrics (household_id,kwh_per_occupant,kwh_per_sqft,usage_category)values
(new.household_id,h_kwh_per_person,h_kwh_per_sqft,h_category);
end //
delimiter ;


insert into household_info
(household_id, num_occupants, floor_area_sqft)values
('H5003', 4, 1200);


delete from household_info where household_id='5002';


insert into billing_info
(household_id, month, year, billing_cycle, payment_status, rate_per_kwh, total_kwh)values
('H5003','Feb',2025,'2025-02-01 to 2025-02-30','unpaid',0.18,1691.53);


select * from calculated_metrics where household_id='h5002';

drop trigger after_bill_insert;
delete from billing_info where household_id='5002';
delete from calculated_metrics where household_id='5002';


select * from calculated_metrics where household_id = 'H5003';






--                              Using fact and dimensions and connecting table
-- billing info is the fact table

alter table household_info modify household_id VARCHAR(50);
alter table  household_info add primary key (household_id);


alter table billing_info modify household_id VARCHAR(50);
alter table  billing_info add primary key (household_id);

alter table appliance_usage modify household_id VARCHAR(50);
alter table  appliance_usage add primary key (household_id);

alter table calculated_metrics modify household_id VARCHAR(50);
alter table   calculated_metrics add primary key (household_id);

alter table environmental_data modify household_id VARCHAR(50);
alter table   environmental_data add primary key (household_id);


-- billing info - household_info
alter table billing_info add constraint fk_bill_house
foreign key (household_id) references household_info(household_id);

-- calculated metrics - 

alter table  calculated_metrics add constraint fk_metrics_house
foreign key(household_id) references household_info(household_id);


-- applaince_usage - 

alter table  appliance_usage add constraint fk_app_house
foreign key (household_id) references household_info(household_id);


-- environmental_data -

alter table  environmental_data add constraint fk_env_house
foreign key(household_id) references household_info(household_id);






