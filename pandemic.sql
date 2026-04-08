create schema if not exists pandemic;
use pandemic;

-- Upload data into table (took a while)
create table infectious_cases_orig (
    entity varchar(255),
    code varchar(10),
    year int,
    number_yaws double,
    polio_cases double,
    cases_guinea_worm double,
    number_rabies double,
    number_malaria double,
    number_hiv double,
    number_tuberculosis double,
    number_smallpox double,
    number_cholera_cases double
);

truncate table infectious_cases_orig;
show variables like "secure_file_priv";

load data infile 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/infectious_cases.csv'
into table infectious_cases_orig
fields terminated by ',' 
enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(entity, code, year, @yaws, @polio, @guinea, @rabies, @malaria, @hiv, @tbc, @smallpox, @cholera)
set 
    number_yaws = nullif(@yaws, ''),
    polio_cases = nullif(@polio, ''),
    cases_guinea_worm = nullif(@guinea, ''),
    number_rabies = nullif(@rabies, ''),
    number_malaria = nullif(@malaria, ''),
    number_hiv = nullif(@hiv, ''),
    number_tuberculosis = nullif(@tbc, ''),
    number_smallpox = nullif(@smallpox, ''),
    number_cholera_cases = nullif(@cholera, '');

select * from infectious_cases_orig limit 100;
SELECT COUNT(*) FROM infectious_cases_orig; -- 10521

drop table if exists infectious_cases;
drop table if exists entities;

-- Table 1 entities
create table entities (
    entity_id int auto_increment primary key,
    entity_name varchar(255) not null,
    entity_code varchar(10)
);

insert into entities (entity_name, entity_code) select distinct entity, code from infectious_cases_orig;

-- Table 2 infectious_cases
create table infectious_cases (
    case_id int auto_increment primary key,
    entity_id int,
    year int,
    number_yaws double,
    polio_cases double,
    cases_guinea_worm double,
    number_rabies double,
    number_malaria double,
    number_hiv double,
    number_tuberculosis double,
    number_smallpox double,
    number_cholera_cases double,
    foreign key (entity_id) references entities(entity_id)
);

insert into infectious_cases (entity_id, year, number_yaws, polio_cases, cases_guinea_worm, 
number_rabies, number_malaria, number_hiv, number_tuberculosis, number_smallpox, number_cholera_cases)
select e.entity_id, ico.year, ico.number_yaws, ico.polio_cases, ico.cases_guinea_worm, ico.number_rabies, 
ico.number_malaria, ico.number_hiv, ico.number_tuberculosis, ico.number_smallpox, ico.number_cholera_cases
from infectious_cases_orig ico join entities e on ico.entity = e.entity_name;

select * from infectious_cases limit 100;
SELECT COUNT(*) FROM infectious_cases; -- 10521

-- 3
select e.entity_name, e.entity_code, avg(ic.number_rabies) as avg_rabies, min(ic.number_rabies) as min_rabies, 
max(ic.number_rabies) as max_rabies, sum(ic.number_rabies) as sum_rabies
from infectious_cases ic
join entities e on ic.entity_id = e.entity_id
where ic.number_rabies is not null -- actually not needed as NULLs are ignored by agg functions
group by e.entity_name, e.entity_code
order by avg_rabies desc
limit 10;

-- 4
select year, makedate(year, 1) as january_first, curdate() as today, 
timestampdiff(year, makedate(year, 1), curdate()) as year_diff
from (select distinct year from infectious_cases) as years_list;

-- 5
drop function if exists get_year_diff;
delimiter //
create function get_year_diff(input_year int) 
returns int
deterministic
begin
    return timestampdiff(year, makedate(input_year, 1), curdate());
end //
delimiter ;

select year, get_year_diff(year) as years_passed from infectious_cases;