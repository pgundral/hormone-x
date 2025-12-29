using DataFrames
using CSV
using Statistics

using Crayons


function main()
    # intro
    println("data extracts from julia (hormoneX)...")

    # define csv file paths
    condition_csv_file = "/oscar/data/shared/ursa/synthetic_ri/adult_omop/condition_occurrence.csv"
    person_csv_file = "/oscar/data/shared/ursa/synthetic_ri/adult_omop/person.csv"

    vocab_csv_file = "/oscar/data/shared/ursa/synthetic_ri/vocab_omop_subset/adult_concept.csv"

    # define output file
    output_file_name = "/oscar/data/methods2025/0_data/team02_data/comorbids.txt"
    output           = open(output_file_name, "w")

    # load csvs into data frames
    condition_df = CSV.File(condition_csv_file) |> DataFrame
    person_df    = CSV.File(person_csv_file) |> DataFrame
    vocabulary   = CSV.File(vocab_csv_file) |> DataFrame

    # concept codes
    codes = Dict()
    codes["diabetes mellitus 2"] = 201826
    codes["hypothyroidism"] = 140673
    # FIXME: GDM not present in adult_omop
    # codes["gestational diabetes mellitus"] = 4024659

    # concept code filter
    dm2_subset = condition_df[condition_df.condition_concept_id .== codes["diabetes mellitus 2"], :]

    # get person_ids
    dm2_persons = dm2_subset.person_id

    println("dm2_subset: ", nrow(dm2_subset))
    println("dm2_person_ids: ", first(dm2_persons, 5))

    # FIXME: GDM not present in adult_omop
    # println("g_dm2_num: ", nrow(condition_df[condition_df.condition_concept_id .== codes["gestational diabetes mellitus"], :]))
    # println("dm2 described:", describe(dm2_subset, :nuniqueall))

    # TODO: get other data + cohort filters ...

    comorbidities = Dict()

    for person in dm2_persons

        # NOTE: ADULT OMOP ALREADY FILTERS TO 18+
        # person_data = person_df[person_df.person_id .== person, :]
        condition_data = condition_df[condition_df.person_id .== person, :]

        # GET OTHER CONDITIONS
        for condition in unique(condition_data.condition_concept_id)
            if !haskey(comorbidities, condition)
                comorbidities[condition] = 1
            else
                comorbidities[condition] += 1
            end
        end
        
        # TODO...
    end

    println("Writing to output...")
    write(output, "concept_id|concept_name|patients\n")
    # WRITE TO OUTPUT
    for key in keys(comorbidities)

        def = vocabulary[vocabulary.concept_id .== key, :].concept_name
        write(output, "$key|$def|$(comorbidities[key])\n")

    end

    # NOTE: Printing for debug
    close(output)
    println("Done!")

    # println("\nPrinting comorbidities...")
    # println("CONCEPT | NAME | PATIENTS")

    # for key in sort(collect(keys(comorbidities)))

    #     def = vocabulary[vocabulary.concept_id .== key, :].concept_name
    #     println("$key | $def | $(comorbidities[key])")

    # end

    # for key in keys(comorbidities)
    #     write(output, "$key, ")
    # end

end

main()
