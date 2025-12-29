using CSV
using DataFrames
using Statistics

function main()

    patient_file_name = "/oscar/data/shared/ursa/synthetic_ri/adult_omop/person.csv"
    condition_file_name = "/oscar/data/shared/ursa/synthetic_ri/adult_omop/condition_occurrence.csv"
    death_file_name = "/oscar/data/shared/ursa/synthetic_ri/adult_omop/death.csv"
    output_file_name = "/oscar/data/methods2025/0_data/team02_data/final_cohort.txt"
    output_file = open(output_file_name, "w")

    patient_df = CSV.File(patient_file_name) |> DataFrame
    condition_df = CSV.File(condition_file_name) |> DataFrame
    death_df = CSV.File(death_file_name) |> DataFrame

    diabetes_df = condition_df[condition_df.condition_concept_id .== 201826, :]
    diabetes_ids = unique(diabetes_df.person_id)
    diabetes_patients = patient_df[in.(patient_df.person_id, Ref(diabetes_ids)), :]
    diabetes_dead_patients = death_df[in.(death_df.person_id, Ref(diabetes_ids)), :]
    diabetes_dead_patients_ids = unique(death_df.person_id)
    
    death_dict = Dict(row.person_id => row.death_date for row in eachrow(diabetes_dead_patients))

    println(output_file, "person_id,year_of_birth,gender,race,ethnicity")

    for row in eachrow(diabetes_patients)
        person_id = row.person_id

        # Year of Birth
        year_of_birth = row.year_of_birth

        if haskey(death_dict, person_id)
            continue
        end

        # Gender
        gender = if row.gender_concept_id == 8507
            "Male"
        elseif row.gender_concept_id == 8532
            "Female"
        else
            "Other/Unknown"
        end

        # Race
        race = if row.race_concept_id == 8527
            "White"
        elseif row.race_concept_id == 8516
            "Black or African American"
        elseif row.race_concept_id == 8515
            "Asian"
        elseif row.race_concept_id == 8657
            "American Indian or Alaska Native"
        else
            "Other/Unknown"
        end

        # Ethnicity
        ethnicity = if row.ethnicity_concept_id == 38003563
            "Not Hispanic or Latino"
        elseif row.ethnicity_concept_id == 38003564
            "Hispanic or Latino"
        else
            "Other/Unknown"
        end

        println(output_file, "$person_id,$year_of_birth,$gender,$race,$ethnicity")
    end

    close(output_file)
end

main()
