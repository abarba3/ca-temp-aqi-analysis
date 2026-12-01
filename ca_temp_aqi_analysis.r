

#######################
# STEP 1. Set Up
#######################

#Clean Environment
rm(list=ls())

#Load Libraries
library(readr)
library(ggplot2)
library(dplyr)
library(collapse)
library(janitor)
library(tidyr)
library(lubridate)
library(terra)
library(tidyterra)
library(sf)

#Set Directories
path_main<- './'

#######################
# STEP 2. Import Data
#######################

ca_map<- vect(paste0(path_main,"data/counties.geojson"))

head(ca_map)
plot(ca_map)

prism_aug<- rast(paste0(path_main,"data/prism_tmax_aug_only.tif"))

names(prism_aug)
plot(prism_aug)

#######################
# STEP 3. Check CRS
#######################
  
crs(ca_map, describe=TRUE)
crs(prism_aug, describe=TRUE)

ca_map<- project(ca_map, crs(prism_aug))

#######################
# STEP 4. Get Mean Across Years
#######################
  
prism_mean<- mean(prism_aug)
plot(prism_mean)

#######################
# STEP 5. Map #1
#######################
  
ggplot() +
  geom_spatraster(data=prism_mean) +
  geom_spatvector(data=ca_map,
                  fill=NA,linewidth=.5,color="#DDDDDD") +
  labs(fill="Mean temperature (2015-2020)") +
  scale_fill_gradient2(
    low="#222fef",mid="#FFFFFF",high="#ff2504",
    na.value="white",midpoint=30,
    limits=c(15,45),
    breaks=c(15,20,25,30,35,40,45),
    guide=guide_colorbar(title.position="top",
                         frame.colour="#222222",ticks=FALSE,
                         barwidth=10,barheight=0.5)) +
theme(panel.background=element_blank(),
      axis.text=element_blank(),
      axis.ticks=element_blank(),
      legend.position="bottom")

ggsave(paste0(path_main, "ca_mean_temp.png"),
       height=4,width=6)

#######################
# STEP 6. Import Data for Second Map
#######################
  
aqi_2015<- read_csv(paste0(path_main,"data/epa/daily_aqi_by_county_2015.csv"))
aqi_2016<- read_csv(paste0(path_main,"data/epa/daily_aqi_by_county_2016.csv"))
aqi_2017<- read_csv(paste0(path_main,"data/epa/daily_aqi_by_county_2017.csv"))
aqi_2018<- read_csv(paste0(path_main,"data/epa/daily_aqi_by_county_2018.csv"))
aqi_2019<- read_csv(paste0(path_main,"data/epa/daily_aqi_by_county_2019.csv"))
aqi_2020<- read_csv(paste0(path_main,"data/epa/daily_aqi_by_county_2020.csv"))

aqi_all<- bind_rows(aqi_2015,aqi_2016,aqi_2017,aqi_2018,aqi_2019,aqi_2020)
head(aqi_all)

#######################
# STEP 7. Clean/Filter AQI Data
#######################
  
aqi_all<- clean_names(aqi_all)
aqi_all<- mutate(aqi_all, month=as.numeric(substring(date, first=6,last=7)))
aqi_all<- mutate(aqi_all, year=as.numeric(substring(date, first=1,last=4)))

aqi_aug<- filter(aqi_all, month==08)

#######################
# STEP 8. Clean ca_map
#######################
  
ca_map<- clean_names(ca_map)
ca_map<- mutate(ca_map, county_code=as.numeric(countyfp))
head(ca_map)

#######################
# STEP 9. Collapse AQI 
#######################
  
aqi_avg<- collap(aqi_aug, aqi~year+county_code, FUN=fmean)

#######################
# STEP 10. Buffer
#######################
  
ca_buff<- buffer(ca_map, 0)
plot(ca_buff)

#######################
# STEP 11. Zonal Mean Temperature
#######################
  
temp_vector <- zonal(prism_aug, ca_buff, fun = mean, na.rm = TRUE, as.polygons = TRUE, exact = TRUE)
head(temp_vector)

#######################
# STEP 12. Join Temp and AQI
#######################
  
temp_long <- pivot_longer(
  temp_vector,
  cols = c("2015","2016","2017","2018","2019","2020"),
  names_to  = "year",
  values_to = "tmax_aug")

temp_table <- as.data.frame(temp_long)
temp_table<- mutate(temp_table, county_code=as.numeric(county_code))
temp_table<- mutate(temp_table, year=as.numeric(year))
head(temp_table)

aqi_temp<- full_join(aqi_avg,temp_table,by=c("county_code","year"))
head(aqi_temp)

#######################
# STEP 13. Map #2
#######################
  
ggplot(data=aqi_temp, aes(x=aqi, y=tmax_aug)) +
  geom_point(color="#666666",size=2) +
  scale_x_continuous(limits=c(0,180), breaks=seq(0,180,20)) +
  scale_y_continuous(limits=c(15,45), breaks=seq(15,45,5)) +
  labs(x = "Air Quality Index",
       y = "Max temperature") + 
  theme(panel.background=element_rect(fill='white'),
        axis.line=element_line(color='#6b6b6b'),
        axis.ticks=element_line(color='#6b6b6b'))

ggsave(paste0(path_main, "ca_aqi_temp.png"),
       height=4,width=6)
write_csv(aqi_temp,paste0(path_main,"aqi_temp_scatter_data.csv"))

