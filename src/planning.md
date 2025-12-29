# HormoneX: Decoding Hormones, Transforming Health
Patient demographics and risk factors for diabetes mellitus type 2, using SyntheticRI data

## TIMELINE:
__APRIL 19__ _(Meeting)_: Present EDA results for each question, assign one person to make presentation

__APRIL 21__: In-class update 2

__APRIL 25__ _(Meeting)_: Present final figures (for poster) and FHIR app ideas

__APRIL 28__: In class update 3

## APRIL 21 - 25
- Idenfity a single extract file of `patient_id`s for our target cohort (DM2, ADULTS, ALIVE) as .csv or .txt
    * `updated_cohort_results.txt` use as is or convert to .csv and add to `/oscar/data/methods2025/0_data/team02_data/`
- Perform our final analyses and make __figures__ to share on Friday
- __TOGETHER__: Come up with a design for our POSTER and FHIR app
    * Pick a poster template, figure out subheadings, what graph(s) we want


### NOTES (FROM CLASS):
- __Definitions__ for concepts found at `/oscar/data/shared/ursa/synthetic_ri/vocab_omop_subset/adult_concept.csv`
    * Condition prevalence rates found in gclassroom.
- Alternative options to hypothyroidism for comorbids...

## APRIL 14 - 19
- Preliminary julia code
- EDA results for each research question
    - Determine columns that we want to look at [OMOP structure](https://ohdsi.github.io/CommonDataModel/cdm54.html)
- __TOGETHER__: One julia script for data (?)

### NOTES:
- Exclude DM1, deceased, etc.
- Determine a start date (?)
- We might be able to infer DM2 + HT: medications, A1c
- We might be able to make a custom variable (how long since diagnosis)


## AVAILABLE DATA
### __TABLES IN ADULT_OMOP__

```
all_visits.csv            condition_occurrence.csv  drug_era.csv           measurement.csv  observation_period.csv    specimen.csv
assign_all_visit_ids.csv  cost.csv                  drug_exposure.csv      metadata.csv     payer_plan_period.csv     visit_detail.csv
care_site.csv             death.csv                 fact_relationship.csv  note.csv         person.csv                visit_occurrence.csv
cdm_source.csv            device_exposure.csv       final_visit_ids.csv    note_nlp.csv     procedure_occurrence.csv
condition_era.csv         dose_era.csv              location.csv           observation.csv  provider.csv
```

### __FOR ANALYSIS:__

`person.csv` (demographics), `condition_occurrence.csv` (diagnoses), `drug_exposure.csv` (medications), and `measurement.csv` (labs). 

* `observation.csv` might also be useful if it contains "family history of" data.

* `death.csv` may be useful for edge cases or filtering.

* _NOTE:_ Look into `payer_plan_period` for information on __insurance__. Also contains datetime for when a certain coverage ends and the reason _why_ (`stop_reason_concept_id`).

* _NOTE:_ Use `person_id` to link tables.

### __COLUMNS `person.csv`__
```
person_id
gender_concept_id
race_concept_id         ethnicity_concept_id
year_of_birth
```
_Note_: Compute age using `year_of_birth`

### __COLUMNS `condition_occurrence.csv`__

* `person_id`
* `condition_concept_id` Filter to conditions of interest / Get comorbiddities
* `condition_start_date` Filter diagnosis dates


### __COLUMNS `drug_exposure.csv`__

* `person_id`
* `drug_concept_id` Get drugs
* `drug_exposure_start_date` Filter dates?


### __COLUMNS `measurement.csv`__
* `measurement_concept_id` Get labs (4184637 Hemoglobin A1c)
* `measurement_date` Filter to _most recent_ lab
* `value_as_number` Gives _lab result_
* __OR__ `value_as_concept_id` If categorical 
* `range_low` and `range_high` might be present to refine _lab result_


## Individual Research Projects
### Yue Li: For adults, is it possible to both have type 2 diabetes and hypothyroidism, and how do the main biomarkers perform?
* 'yli817_proj_dataextract.jl' Identify our three cohorts; Load demographics and make summaries; Subset and summarize biomarker performance
* 'yli817_group_summary_stats.txt' Record demographics summary for each group
* 'yli817_biomarker_summary_stats.txt' Record the biomarker performance for each group
* 'yli817_visualization.py' Shows the visualization of biomarkers performance for each group
* 'yli817_free4_plot.png' Shows Free T4 Levels for each group
* 'yli817_glucose_plot.png' Shows Glucose Levels for each group
* 'yli817_EHRapp.jl' The EHR app for this reasearch question
