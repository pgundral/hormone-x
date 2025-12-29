# load packages
#library(tidyverse)
#library(ggplot2)
library(dplyr)
library(knitr)

# intro
print("Comorbid EDA...")

# load data
diabetes_extract <- read.table("/oscar/data/methods2025/0_data/team02_data/comorbids.csv",sep="|",
header=TRUE)

adult_prevalence <- read.csv("/oscar/data/methods2025/0_data/team02_data/adult_prevalence_rates_conditions.csv")

print(colnames(diabetes_extract))

diabetes_extract <- diabetes_extract %>% mutate(rate = 100*(patients/13259)) %>%
arrange(desc(rate))

join <- left_join(diabetes_extract, adult_prevalence, "concept_id") %>% 
  mutate(diff = rate - prevalence_rate) %>% 
  rename(subset_rate = rate, total_rate = prevalence_rate, subset_count = patients,
         total_count = person_count) %>% 
  select(concept_id, name, subset_rate, total_rate, diff) %>%
  arrange(desc(diff))

write.csv(join, "/oscar/data/methods2025/0_data/team02_data/comorbids_eda_rates.csv")

latex <- knitr::kable(head(join,20), format = "markdown")

outfile <- "/oscar/data/methods2025/pgundral/m25t02-HormoneX/figures/rf_eda_table.md"
writeLines(latex, outfile)