create database layoffs_project;
use layoffs_project;

create table layoffs (
    company varchar(100),
    location varchar(100),
    industry varchar(100),
    total_laid_off int,
    percentage_laid_off decimal(5,2),
    date varchar(30),
    stage varchar(100),
    country varchar(100),
    funds_raised_millions decimal(15,2)
);

create table layoffs_staging like layoffs;

insert into layoffs values
('Google', 'SF', 'Technology', 1200, 6.00, '01/15/2023', 'Post-IPO', 'United States.', 1000),
('Amazon', 'Seattle', 'Retail', 8000, 8.00, '01/20/2023', 'Post-IPO', 'United States', 5000),
('Meta', 'SF', 'Technology', 11000, 13.00, '11/09/2022', 'Post-IPO', 'United States', 2000),
('Google', 'SF', 'Technology', 1200, 6.00, '01/15/2023', 'Post-IPO', 'United States.', 1000),
('Flipkart', 'Bangalore', 'Retail', 1000, 5.00, '02/10/2023', 'Series G', 'India', 500),
('Startup A', 'Chennai', NULL, NULL, NULL, '03/15/2023', 'Series A', 'India', 10),
('Startup B', 'Mumbai', 'Crypto', 200, 10.00, '04/20/2023', 'Series B', 'India', 50),
('Startup C', 'Hyderabad', 'Crypto Currency', 100, 5.00, '05/10/2023', 'Series A', 'India', 30),
('Startup D', 'Delhi', 'Technology', NULL, NULL, '06/15/2023', 'Series A', 'India', 20),
('Startup E', 'Pune', 'Retail', 50, 5.00, '07/10/2023', 'Series A', 'India', 15);

select * from layoffs;

insert into layoffs_staging
select * from layoffs;

select *, row_number() over (partition by
company, location,industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions
) as row_num from layoffs_staging;

with duplicate_cte as (
    select *,row_number() over ( partition by company,location,
industry, total_laid_off, percentage_laid_off,`date`, stage, country, funds_raised_millions ) as row_num from layoffs_staging
)
select * from duplicate_cte
where row_num > 1;

create table layoffs_cleaning as
select *,row_number() over (partition by company,location,
industry,total_laid_off,percentage_laid_off,`date`,stage, country, funds_raised_millions) AS row_num
from layoffs_staging;

delete from layoffs_cleaning where row_num > 1;
select count(*) AS total_records from layoffs_cleaning;
update layoffs_cleaning set company = TRIM(company);
select distinct company from layoffs_cleaning;
update layoffs_cleaning set industry = 'Crypto'
where industry like 'Crypto%';
select distinct industry from layoffs_cleaning;
update layoffs_cleaning set country = TRIM(TRAILING '.' from country);
select * from layoffs_cleaning where industry is null;
update layoffs_cleaning set industry = null
where TRIM(industry) = '';
select * from layoffs_cleaning where total_laid_off is null
or industry is null;
alter table layoffs_cleaning add column date_converted date;
update layoffs_cleaning set date_converted = STR_TO_DATE(`date`, '%m/%d/%Y');
select company, `date`,date_converted from layoffs_cleaning;
delete from layoffs_cleaning where total_laid_off is null
and percentage_laid_off is null;
select count(*) as total_records
from layoffs_cleaning;
alter table layoffs_cleaning drop column `date`,
drop column row_num;
select * from layoffs_cleaning;
select sum(total_laid_off) as total_layoffs from layoffs_cleaning;
select company, total_laid_off
from layoffs_cleaning where total_laid_off > 1000
order by total_laid_off desc;