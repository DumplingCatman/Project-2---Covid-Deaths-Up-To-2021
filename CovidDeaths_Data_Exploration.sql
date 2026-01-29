USE PortfolioProject;

SELECT * FROM CovidDeaths
ORDER BY 3, 4;

--SELECT * FROM CovidVaccinations
--ORDER BY 3, 4;

---------------------------------------Data Selection and Exploration-------------------------------------------
-- Inspecting numbers of cases
SELECT Location, Date, total_cases, new_cases, total_deaths, population
FROM CovidDeaths
ORDER BY 1, 2;

-- Looking at total cases vs total deaths
-- Likelihood of dying from Covid
SELECT Location, Date, total_cases, total_deaths, population, (total_deaths/total_cases)*100 AS DeathPercentage
FROM CovidDeaths
WHERE location LIKE '%states%'
ORDER BY 1, 2;


-- Looking at total cases vs population
-- Percentage of population who caught Covid
SELECT Location, Date, total_cases, population, (total_cases/population)*100 AS InfectPercentage
FROM CovidDeaths
WHERE location LIKE '%states%'
ORDER BY 1, 2;

-- Looking at countries with highest infection rates in ratio to populations
SELECT Location, Population, MAX(total_cases) AS HighestInfectionCount, 
MAX((total_cases/population)*100) AS InfectPercentage
FROM CovidDeaths
--WHERE location LIKE '%states%'
GROUP BY Location, Population
ORDER BY InfectPercentage DESC;


-- Showing countries with highest death count per population
SELECT Location, MAX(CAST(total_deaths AS INT)) AS TotalDeathCount
FROM CovidDeaths
--WHERE location LIKE '%states%'
WHERE continent IS NOT NULL
GROUP BY Location
ORDER BY TotalDeathCount DESC;

-- Exploring data by continent
-- Showing continents with highest death count
SELECT continent, MAX(CAST(total_deaths AS INT)) AS TotalDeathCount
FROM CovidDeaths
WHERE continent IS NOT NULL
GROUP BY continent
ORDER BY TotalDeathCount DESC; -- looks like data in NA only included USA and not other countries


-- Global Death rate
SELECT Date, SUM(new_cases) AS total_cases, SUM(CAST(new_deaths AS INT)) AS total_deaths,
(100*SUM(CAST(new_deaths AS INT))/SUM(new_cases)) AS DeathPercentage
FROM CovidDeaths
WHERE Continent IS NOT NULL
GROUP BY Date
ORDER BY 1, 2;


-- Looking at total population vs vaccinations
WITH temp (continent, location, date, population, new_vaccinations, RollingPeopleVaccinated) AS
(
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
SUM(CONVERT(int,vac.new_vaccinations)) OVER(PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
FROM CovidDeaths dea
JOIN CovidVaccinations vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent IS NOT NULL
)
SELECT *,(temp.RollingPeopleVaccinated/temp.population)*100 AS VacRate
FROM temp
ORDER BY location, date;


-- Temp table:
CREATE TABLE #PercentPopulationVaccinated
(
Continent NVARCHAR(255),
Location NVARCHAR(255),
Date datetime,
Population numeric,
New_vaccinations numeric,
RollingPeopleVaccinated numeric
)
INSERT INTO #PercentPopulationVaccinated
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
SUM(CONVERT(int,vac.new_vaccinations)) OVER(PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
FROM CovidDeaths dea
JOIN CovidVaccinations vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent IS NOT NULL;

SELECT *, (RollingPeopleVaccinated/Population)*100
FROM #PercentPopulationVaccinated;


-- Creating view to store date for later visualizations
CREATE VIEW PercentPopulationVaccinated AS
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
SUM(CONVERT(int,vac.new_vaccinations)) OVER(PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
FROM CovidDeaths dea
JOIN CovidVaccinations vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent IS NOT NULL;
	
SELECT *
FROM PercentPopulationVaccinated
ORDER BY location, date;

USE PortfolioProject;




