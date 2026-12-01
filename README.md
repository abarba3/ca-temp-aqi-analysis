# ca-temp-aqi-analysis
# California August Temperature & Air Quality Analysis (2015–2020)

An environmental data science and spatial analysis project built in R examining multi-year August maximum temperatures across California counties and their relationship with county-level Air Quality Index (AQI) values from 2015 to 2020.

## Ecological & Environmental Question
How do August maximum temperatures vary spatially across California, and how does county-level summer heat relate to ambient air quality (AQI)?

## Data Sources
* **Temperature:** PRISM Climate Group August maximum temperature raster stack (2015–2020)
* **Air Quality:** U.S. EPA Daily AQI by County datasets (2015–2020)
* **Boundaries:** California county boundaries (`counties.geojson`)

*(Raw spatial and EPA CSV files are omitted for repository size; scripts are structured to run once data are placed in a local `data/` directory.)*

## Methods & Tools
* **Language:** R (`terra`, `tidyterra`, `sf`, `dplyr`, `tidyr`, `collapse`, `janitor`, `ggplot2`)
* **Spatial Processing:** Reprojected county vector boundaries to match the PRISM raster CRS, calculated multi-year mean temperature rasters, applied zero-width geometry buffering, and extracted exact county-level zonal means.
* **Data Wrangling:** Merged six years of daily EPA AQI records, filtered to August observations, aggregated county-year averages, and joined tabular AQI summaries with reshaped zonal temperature data.

## Key Visuals

### Mean August Maximum Temperature (2015–2020)
![California Mean August Temperature 2015-2020](ca_mean_temp.png)

### County-Level Air Quality Index vs. Max Temperature
![California AQI vs Max Temperature Scatter Plot](ca_aqi_temp.png)

## Repository Contents
* `ca_temp_aqi_analysis.R` — Complete R workflow for spatial raster processing, AQI cleaning, zonal statistics, and figure generation.
* `ca_mean_temp.jpg` — Statewide map of mean August maximum temperatures across California counties.
* `ca_aqi_temp.png` — Scatter plot comparing county-level August AQI against mean maximum temperature.
