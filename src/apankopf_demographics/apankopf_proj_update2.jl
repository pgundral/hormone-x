using CSV
using DataFrames
using Statistics

function main()
    patient_file_name = "/oscar/data/shared/ursa/synthetic_ri/adult_omop/person.csv"
    condition_file_name = "/oscar/data/shared/ursa/synthetic_ri/adult_omop/condition_occurrence.csv"
    death_file_name = "/oscar/data/shared/ursa/synthetic_ri/adult_omop/death.csv"
    output_file_name = "/oscar/data/methods2025/apankopf/team_02/apankopf_condition_start_date.txt"
    output_file = open(output_file_name, "w")

    patient_df = CSV.File(patient_file_name) |> DataFrame
    condition_df = CSV.File(condition_file_name) |> DataFrame
    death_df = CSV.File(death_file_name) |> DataFrame
    diabetes_df = condition_df[condition_df.condition_concept_id .== 201826, :]

    death_dict = Dict(row.person_id => row.death_date for row in eachrow(death_df))

    println(output_file, "Person ID | Year Of Brith | Age | Condition Start Date | Race | Ethnicity")

    for row in eachrow(diabetes_df)
        person_id = row.person_id
        condition_start_date = row.condition_start_date

        if haskey(death_dict, person_id)
            continue
        end

        patient_row = patient_df[patient_df.person_id .== person_id, :]
        if nrow(patient_row) == 0
            continue
        end

        # Age
        year_of_birth = patient_row[1, :year_of_birth]
        age = 2025 - year_of_birth

        # Race
        race_concept_id = patient_row[1, :race_concept_id]
        race = if race_concept_id == 8527
            "White"
        elseif race_concept_id == 8516
            "Black or African American"
        elseif race_concept_id == 8515
            "Asian"
        else 
            "Other"
        end

        ethnicity_concept_id = patient_row[1, :ethnicity_concept_id]
        ethnicity = if ethnicity_concept_id == 38003563
            "Not Hispanic or Latino"
        elseif ethnicity_concept_id == 38003564
            "Hispanic or Latino"
        end

        println(output_file, "$person_id | $year_of_birth | $age | $condition_start_date | $race | $ethnicity")

    end

    close(output_file)
end

main()
