select *
from CovidDeaths$
where continent is not null
order by 3,4


--select * 
--from CovidVaccinations$
--order by 3,4

select location, date, total_cases, new_cases, total_deaths, population
from CovidDeaths$
order by 1,2

--Total cases vs deaths

select location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as Death_Percentage
from CovidDeaths$
where location like '%India%'
order by 1,2

--total cases vs population

select location, date, total_cases, population, (total_cases/population)*100 as InfectedPercentage
from CovidDeaths$
where location like '%India%'
order by 1,2

--Countries with highest Infection rate
select location, population,  Max(total_cases) as HighestInfectionCount, Max((total_cases/population))*100 as InfectedPercentage
from CovidDeaths$
group by location, population
order by InfectedPercentage desc

--countries with highest deaths

select location, Max(cast(total_deaths as int)) as TotalDeathCounts
from CovidDeaths$
where continent is not null
group by location
order by TotalDeathCounts desc

--continent with the Highest Deaths

select location, Max(cast(total_deaths as int)) as TotalDeathsContinent
from CovidDeaths$
where continent is null
group by location
order by TotalDeathsContinent desc

--global numbers

select date, sum(new_Cases), sum(cast(new_deaths as int)), sum(cast(new_deaths as int))/sum(new_cases)*100 as DeathPercentage
from CovidDeaths$
where continent is not null
group by date
order by 1,2

select sum(new_Cases), sum(cast(new_deaths as int)), sum(cast(new_deaths as int))/sum(new_cases)*100 as DeathPercentage
from CovidDeaths$
where continent is not null
order by 1,2

--population vs vaccination

with populationvsVaccination( continent, location, date, population, New_Vaccinations, CountryWiseVaccination)
as(
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, 
	sum(cast(vac.new_vaccinations as int)) over (Partition by dea.location order by dea.location, dea.date) as CountryWiseVaccination

from CovidDeaths$ dea
join CovidVaccinations$ vac
on dea.location=vac.location and dea.date=vac.date
where dea.continent is not null
)
select * , (CountryWiseVaccination/population)*100
from populationvsVaccination


--creating view 

create view populationvsVaccination as 
select dea.continent, dea.location, vac.new_vaccinations, sum(cast( vac.new_vaccinations as int)) over (partition by dea.location order by dea.location,dea.date) as CountryWiseVaccination
from CovidDeaths$ as dea
join CovidVaccinations$ vac
on dea.location=vac.location
and dea.date=vac.date
where dea.continent is not null

select * from populationvsVaccination


