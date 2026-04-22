
select * 
from PortfolioProject.dbo.coviddeaths
order by 3,4

--select * 
--from PortfolioProject.dbo.CovidVaccinations
--order by 3,4

---select data we are going to be using

select LOCATION, date,total_cases ,new_cases , total_deaths, population
from PortfolioProject.dbo.coviddeaths
order by 1,2

---------------here i have changed the datatypes of those 2 columns
ALTER TABLE PortfolioProject.dbo.coviddeaths
ALTER COLUMN total_cases FLOAT;

ALTER TABLE PortfolioProject.dbo.coviddeaths
ALTER COLUMN total_deaths FLOAT;

---looking for total cases vs total deaths

--- shows likelihood of dying if u contract covid in ur country

select LOCATION, date,total_cases , total_deaths,(total_deaths/total_cases)*100 as DeathPercentage
from PortfolioProject.dbo.coviddeaths
where location like '%india%'
order by 3,2

---looking at total_cases vs population
--shows what percentage of population got covid

select LOCATION, date,total_cases , population,(total_cases/population)*100 as DeathPercentage
from PortfolioProject.dbo.coviddeaths
where location like '%india%'
order by 1,2


--looking at countries with highest infection rate compared to population


select LOCATION,  population,max(total_cases) as HighestinfectionCount , max((total_cases/population))*100 as PercentagepopulationInfected
from PortfolioProject.dbo.coviddeaths

Group by Location, population
order by PercentagepopulationInfected desc


select *
from PortfolioProject.dbo.CovidDeaths
where continent is not null


select LOCATION,  population,max(total_cases) as HighestinfectionCount , max((total_cases/population))*100 as PercentagepopulationInfected
from PortfolioProject.dbo.coviddeaths
where location like '%india%'
Group by Location, population
order by PercentagepopulationInfected desc

---showing countries with highest death count per population

select LOCATION,max(cast(total_deaths as int)) as TotalDeathCount
from PortfolioProject.dbo.CovidDeaths
--where location like '%india%'
Group by Location
order by 1


---lets break things down by continent


select continent,max(cast(total_deaths as int)) as TotalDeathCount
from PortfolioProject.dbo.CovidDeaths
where continent is not  null
--where location like '%india%'
Group by continent
order by TotalDeathCount desc

----showing the continents with highest death count

select continent,max(cast(total_deaths as int)) as TotalDeathCount
from PortfolioProject.dbo.CovidDeaths
where continent is not  null
--where location like '%india%'
Group by continent
order by TotalDeathCount desc


----global numbers

select sum(cast(new_cases as int)) as TotalCases,sum(cast(new_deaths as int)) as totalDeaths,sum(cast(new_deaths as float))/sum(cast(new_cases as float))*100 as deathpercentage
from PortfolioProject.dbo.CovidDeaths
where continent is not null
--group by date
order by 1,2


---looking for total population vs vaccinations


select dea.continent,
       dea.location,
       dea.date,
       dea.population,
       vac.new_vaccinations,
       sum(vac.new_vaccinations) over (partition by dea.location order by dea.location , dea.date) as RollingPeopleVaccinated
--(RollingPeopleVaccinated/population)*100
From PortfolioProject.dbo.CovidDeaths dea
Join PortfolioProject.dbo.CovidVaccinations vac
on dea.location=vac.location 
and dea.date= vac.date
where dea.continent is not null
order by 2,3


---USE CTE

with PopVsVac (Continent,location, date, Population, New_Vaccinations,RollingPeopleVaccinated)
as
(
select dea.continent,
       dea.location,
       dea.date,
       dea.population,
       vac.new_vaccinations,
       sum(vac.new_vaccinations) over (partition by dea.location order by dea.location , dea.date) as RollingPeopleVaccinated
--(RollingPeopleVaccinated/population)*100
From PortfolioProject.dbo.CovidDeaths dea
Join PortfolioProject.dbo.CovidVaccinations vac
on dea.location=vac.location 
and dea.date= vac.date
where dea.continent is not null
--order by 2,3
)
select *,((RollingPeopleVaccinated * 1.0) /Population) *100
from PopVsVac



---TEMP TABLE
DROP TABLE IF EXISTS #PercentagePopulationVaccinated

create table #PercentagePopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_Vaccinations numeric,
rollingPeopleVaccinated numeric
)

insert into  #PercentagePopulationVaccinated
select dea.continent,
       dea.location,
       dea.date,
       dea.population,
       vac.new_vaccinations,
       sum(vac.new_vaccinations) over (partition by dea.location order by dea.location , dea.date) as RollingPeopleVaccinated
--(RollingPeopleVaccinated/population)*100
From PortfolioProject.dbo.CovidDeaths dea
Join PortfolioProject.dbo.CovidVaccinations vac
on dea.location=vac.location 
and dea.date= vac.date
where dea.continent is not null

select *,((RollingPeopleVaccinated * 1.0) /Population) *100
from #PercentagePopulationVaccinated


---CREATING VIEW TO STORE DATA FOR LATER VISUALIZATIONS

CREATE VIEW PercentagePopulationVaccinated as
select dea.continent,
       dea.location,
       dea.date,
       dea.population,
       vac.new_vaccinations,
       sum(vac.new_vaccinations) over (partition by dea.location order by dea.location , dea.date) as RollingPeopleVaccinated
--(RollingPeopleVaccinated/population)*100
From PortfolioProject.dbo.CovidDeaths dea
Join PortfolioProject.dbo.CovidVaccinations vac
on dea.location=vac.location 
and dea.date= vac.date
where dea.continent is not null

select *
from PercentagePopulationVaccinated
