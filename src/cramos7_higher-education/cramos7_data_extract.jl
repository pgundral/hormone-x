using CSV
using DataFrames
using Dates, Statistics

function main()

    # File paths
    person_file_name = "/oscar/data/shared/ursa/synthetic_ri/adult_omop/person.csv"
    condition_file_name = "/oscar/data/shared/ursa/synthetic_ri/adult_omop/condition_occurrence.csv"
    observation_file_name = "/oscar/data/shared/ursa/synthetic_ri/adult_omop/observation.csv"
    output_file_name = "./cramos7_data_extract.txt"
    
    output_file = open(output_file_name, "w")

    # Load only relevant columns (saves time and memory)
    person_df = CSV.File(person_file_name; select = [:person_id, :year_of_birth]) |> DataFrame
    condition_df = CSV.File(condition_file_name; select = [:person_id, :condition_concept_id, :condition_start_date]) |> DataFrame
    observation_df = CSV.File(observation_file_name; select = [:person_id, :observation_concept_id]) |> DataFrame

    # Filter for Type 2 Diabetes Mellitus diagnoses (concept_id = 201826)
    t2dm_df = condition_df[condition_df.condition_concept_id .== 201826, :]

    # Ensure condition_start_date is a Date
    if eltype(t2dm_df.condition_start_date) <: AbstractString
        t2dm_df.condition_start_date = Date.(t2dm_df.condition_start_date, dateformat"yyyy-mm-dd")
    end

    t2dm_df.condition_year = year.(t2dm_df.condition_start_date)

    # Join with person table to get year_of_birth and calculate age at diagnosis
    joined_df = leftjoin(t2dm_df, person_df, on = :person_id)
    joined_df.age_at_diagnosis = joined_df.condition_year .- joined_df.year_of_birth

    # Create set of person_ids with higher education (concept_id = 4076230)
    higher_ed_ids = Set(observation_df[observation_df.observation_concept_id .== 4076230, :person_id])

    # Use vectorized check for higher education status
    joined_df.has_higher_ed = in.(joined_df.person_id, Ref(higher_ed_ids))

    # Use logical indexing to split groups
    ages_with_ed = joined_df.age_at_diagnosis[joined_df.has_higher_ed .== true]
    ages_without_ed = joined_df.age_at_diagnosis[joined_df.has_higher_ed .== false]

    # Write data rows
    println(output_file, "person_id,year_of_birth,condition_year,age_at_dx,has_higher_ed")
    for i in 1:nrow(joined_df)
        has_higher_ed_binary = joined_df.has_higher_ed[i] ? 1 : 0
        println(output_file, "$(joined_df.person_id[i]),$(joined_df.year_of_birth[i]),$(joined_df.condition_year[i]),$(joined_df.age_at_diagnosis[i]),$has_higher_ed_binary")
    end

    # Summary
    avg_with_ed = isempty(ages_with_ed) ? "N/A" : round(mean(ages_with_ed), digits=2)
    avg_without_ed = isempty(ages_without_ed) ? "N/A" : round(mean(ages_without_ed), digits=2)

    #println(output_file, "\n--- Summary ---")
    #println(output_file, "Average Age at Diagnosis (Higher Ed): $avg_with_ed")
    #println(output_file, "Average Age at Diagnosis (No Higher Ed): $avg_without_ed")

    close(output_file)
    println("✅Output written to $output_file_name")
end

main()
