Select *
From PortifolioProject..CovidDeaths
Where continent is not null
order by 3,4

Select *
From PortifolioProject..CovidVaccinations
Where continent is not null
order by 3,4

Select location,date, total_cases, new_cases,total_deaths, population
From PortifolioProject..CovidDeaths
Where continent is not null

--Calculate Death Percentage 
Select location,date, total_cases,total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
From PortifolioProject..CovidDeaths
Where continent is not null
order by 1,2

-- Death Percentage for South Africa
Select location,date, total_cases,total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
From PortifolioProject..CovidDeaths
Where continent is not null
Where location= 'South Africa'
order by 1,2

--Total Cases vs Population
--Shows what percentage of population got Covid
Select location,date,population, total_cases,(total_cases/population)*100 as PercentagePopulationInfected
From PortifolioProject..CovidDeaths
Where continent is not null
and location= 'South Africa'
order by 1,2

--Countries with Highest Infection Rate compared to population
Select location, population, MAX(total_cases) as HighestInfectionCount, MAX((total_cases/population))*100 as PercentagePopulationInfected
From PortifolioProject..CovidDeaths
Where continent is not null
Group by location,population
order by PercentagePopulationInfected desc


--Countries with highest death count per population
Select location, MAX(total_cases) as TotalDeathCount
From PortifolioProject..CovidDeaths
Where continent is not null
Group by location
order by TotalDeathCount desc

--Showing continents with highest death per population
Select continent,MAX(total_cases) as TotalDeathCount
From PortifolioProject..CovidDeaths
Where continent is not null
Group by continent
order by TotalDeathCount desc


--Global Numbers
--Global New cases daily
Select date, SUM(new_cases) as NewCaseGloball
From PortifolioProject..CovidDeaths
Where continent is not null
Group by date
order by 1,2

--GlobalDeath percentage daily
Select date, SUM(new_cases) as total_cases,SUM(cast(new_deaths as int))as total_Death, SUM(cast(new_deaths as int))/SUM(new_cases)*100 as DeathPercentageGlobally
From PortifolioProject..CovidDeaths
Where continent is not null
Group by date
order by 1,2

--Global totals
Select SUM(new_cases) as total_cases,SUM(cast(new_deaths as int))as total_Death, SUM(cast(new_deaths as int))/SUM(new_cases)*100 as DeathPercentageGlobally
From PortifolioProject..CovidDeaths
Where continent is not null
--Group by date
order by 1,2

--Join two tables
Select *
From PortifolioProject..CovidDeaths dea
join PortifolioProject..CovidVaccinations vac
     on dea.location = vac.location
	 and dea.date = vac.date

--Total Population vs vaccinations
Select dea.continent,dea.location, dea.date, dea.population, vac.new_vaccinations
From PortifolioProject..CovidDeaths dea
join PortifolioProject..CovidVaccinations vac
     on dea.location = vac.location
	 and dea.date = vac.date


Select dea.continent,dea.location, dea.date, dea.population, vac.new_vaccinations
,SUM(CONVERT(INT, vac.new_vaccinations)) over (partition by dea.location, dea.date) as RollingPeopleVacinated
From PortifolioProject..CovidDeaths dea
join PortifolioProject..CovidVaccinations vac
     on dea.location = vac.location
	 and dea.date = vac.date
	 where dea.continent is not null
	 order by 2,3

--Temp Table
DROP Table if exists #PercentagePopulationVaccinated
CREATE Table #PercentagePopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_vaccinations numeric,
RollingPeopleVacinated numeric
)

Insert into #PercentagePopulationVaccinated
Select dea.continent,dea.location, dea.date, dea.population, vac.new_vaccinations
,SUM(CONVERT(INT, vac.new_vaccinations)) over (partition by dea.location, dea.date) as RollingPeopleVacinated
From PortifolioProject..CovidDeaths dea
join PortifolioProject..CovidVaccinations vac
     on dea.location = vac.location
	 and dea.date = vac.date
	 where dea.continent is not null
	 order by 2,3

	 select *, (RollingPeopleVacinated/Population)*100
	 from #PercentagePopulationVaccinated


	 ---Creating View to store visualizations
Create view PercentPopulationVaccinated as
	 Select dea.continent,dea.location, dea.date, dea.population, vac.new_vaccinations
,SUM(CONVERT(INT, vac.new_vaccinations)) over (partition by dea.location, dea.date) as RollingPeopleVacinated
From PortifolioProject..CovidDeaths dea
join PortifolioProject..CovidVaccinations vac
     on dea.location = vac.location
	 and dea.date = vac.date
	 where dea.continent is not null
	 --order by 2,3

	 select *
	 from PercentPopulationVaccinated