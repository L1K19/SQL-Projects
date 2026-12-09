-- Exploratory Data Analysies

select *
from layoffs_staging2;

select company,max(total_laid_off), max(percentage_laid_off)
from layoffs_staging2
group by company
having max(total_laid_off)= 22000 ;

select*
from layoffs_staging2
WHERE percentage_laid_off = 1 
order by funds_raised DESC;

-- order by 2 means 2nd column

select company,sum(total_laid_off)
from layoffs_staging2
group by company
order by 2 DESC;

select min(`date`), max(`date`)
from layoffs_staging2;

select  year(`date`),sum(total_laid_off)
from layoffs_staging2
group by year(`date`)
order by 1 DESC;

select stage ,sum(total_laid_off)
from layoffs_staging2
group by stage
order by 2 DESC;

-- per month laid off by string
select substring(`date`,1,7) as `Month`, Sum(total_laid_off)
from layoffs_staging2
where substring(`date`,1,7) is not null
Group by `Month` 
order by 1 asc;

-- Rolling Total
With Rolling_Total as
(
select substring(`date`,1,7) as `Month`, Sum(total_laid_off) total_off
from layoffs_staging2
where substring(`date`,1,7) is not null
Group by `Month` 
order by 1 asc
)
select `Month`, total_off ,
 sum(total_off) over( order by `Month`) as rolling_total
from Rolling_Total;

select company,year(`date`),sum(total_laid_off)
from layoffs_staging2
group by company,year(`date`)
order by 3 desc;

-- using cte and rank to find the most laid off employees in which year by which company...

with  comapny_year (Company, Years,total_laid_off) as
(
select company,year(`date`),sum(total_laid_off)
from layoffs_staging2
group by company,year(`date`)
), comapny_Year_Ranking as 
(select* , 
dense_rank() over(partition by Years order by total_laid_off desc) as Ranking
from comapny_year
where Years is not null
)
select *
from comapny_Year_Ranking
where Ranking <=5
;