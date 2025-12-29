# using DataFrames
# using CSV
# using Statistics

using Dates

using Crayons
using Crayons.Box

function main()
    # intro
    println(GREEN_FG, "\nExtracting patient codes and dates...")

    println("Opening files...")
    # files
    person_file      = "/oscar/data/shared/ursa/synthetic_ri/adult_omop/person.csv"
    condition_file   = "/oscar/data/shared/ursa/synthetic_ri/adult_omop/condition_occurrence.csv"
    measurement_file = "/oscar/data/shared/ursa/synthetic_ri/adult_omop/measurement.csv"

    vocab_file       = "/oscar/data/shared/ursa/synthetic_ri/vocab_omop_subset/adult_concept.csv"

    output_file      = "/oscar/data/methods2025/0_data/team02_data/regression_data_extract.txt"

    # handles
    person      = open(person_file, "r")
    condition   = open(condition_file, "r")
    measurement = open(measurement_file, "r")

    output      = open(output_file, "w")

    println("Defining dictionaries...\n")
    # dictionaries
    ids = Set()
    vocabulary = Dict{String, Int}()
    demography = Dict{Int, Dict{String, Int}}()
    comorbids = Dict{Int, Dict{String, Int}}()
    a1c = Dict{Int, Float64}()
    dm_dates = Dict{Int, Date}()
    dm_ids = Set()

    println(Crayon(reset=true), "Reading demographic data.")
    # DEMOGRAPHY
    for line in eachline(person)
        if startswith(line, "person_id") continue end

        # initialize dictionary
        demo = Dict{String, Int}(
            "male" => 0, "female" => 0, "age" => 0, 
            "white" => 0, "asian" => 0, "black" => 0, 
            "native" => 0, "hispanic" => 0)

        # get person_id
        line_parts = split(line, ",")
        person_id = parse(Int, line_parts[1])

        # get gender, age, race, ethnicity
        gender    = line_parts[2]
        age       = 2025 - parse(Int, line_parts[3])
        race      = line_parts[7]
        ethnicity = line_parts[8]

        if gender == "8507" 
            demo["male"] = 1
        elseif gender == "8532"
            demo["female"] = 1
        end

        demo["age"] = age

        if race == "8527"
            demo["white"] = 1
        elseif race == "8515"
            demo["asian"] = 1
        elseif race == "8516"
            demo["black"] = 1
        elseif race == "8657"
            demo["native"] = 1
        end

        if ethnicity == "38003564"
            demo["hispanic"] = 1
        end

        # push to set (for printing)
        push!(ids, person_id)
        # set demography
        demography[person_id] = demo
    end

    println("Getting type 2 diabetes mellitus diagnoses.")
    # DIABETES DATES
    # TODO: Get diabetes 2 dates
    # for each line in condition_occurrence.csv
    for line in eachline(condition)
        # get condition_concept_id
        # get person_id

        if startswith(line, "condition_occurrence_id") continue end

        line_parts = split(line, ",")
        person_id = parse(Int, line_parts[2])

        condition_concept_id = line_parts[3]
        
        if condition_concept_id == "201826" # diabetes type 2
            # get this.date = condition_start_date
            this_date = Date(line_parts[4], dateformat"yyyy-mm-dd")
            # push id to dm_ids set
            push!(dm_ids, person_id)

            # check for key and set date
            if !haskey(dm_dates, person_id)
                dm_dates[person_id] = this_date
            else
                if this_date > dm_dates[person_id]
                    dm_dates[person_id] = this_date
                end
            end
        end

    end

    # REOPEN CONDITION FILE
    condition = open(condition_file, "r")

    println("Getting selected comorbidities.")
    # COMORBIDS
    # for each line in condition_occurrence.csv
    for line in eachline(condition)
        # skip header
        if startswith(line, "condition_occurrence_id") continue end

        # get person_id
        line_parts = split(line, ",")
        person_id = parse(Int, line_parts[2])

        if !haskey(comorbids, person_id)
            # initialize a com Dict{String, Int}("hyp" => 0, "kid => 0) ...
            com = Dict{String, Int}("triglyc" => 0, "kidney" => 0, "lipid" => 0, 
                "tension" => 0)
            # set comorbids[person_id] = com
            comorbids[person_id] = com
        end
        # get condition_start_date
        condition_start_date = Date(line_parts[4], dateformat"yyyy-mm-dd")
        # if diabetes patient, and after diabetes date, skip
        if haskey(dm_dates, person_id)
            if condition_start_date > dm_dates[person_id]
                continue
            end
        end
        # get condition_concept_id
        condition_concept_id = line_parts[3]
        
        # if ... set com["hyp"] / "kid" / etc. = 1
        if condition_concept_id == "4120314" # hypertrigylcerides
            comorbids[person_id]["triglyc"] = 1
        elseif condition_concept_id == "432867" # hyperlipidemia
            comorbids[person_id]["lipid"] = 1
        elseif condition_concept_id == "320128" # essential hypertension
            comorbids[person_id]["tension"] = 1
        elseif condition_concept_id == "443614" # kidney disease
            comorbids[person_id]["kidney"] = 1
        end
    end 

    println("Getting latest A1C results.\n")
    # A1C MEASUREMENTS
    # for each line in measurement.csv
    for line in eachline(measurement)
        # skip header
        if startswith(line, "measurement_id") continue end
        # get measurement_concept_id
        line_parts = split(line, ",")
        measurement_concept_id = line_parts[3]
        # get person_id
        person_id = parse(Int, line_parts[2])
        # initialize a1c[person_id] = 0
        if !haskey(a1c, person_id)
            a1c[person_id] = 0
        end
        # if == a1c
        if measurement_concept_id == "3004410" # a1c
            # get measurement_date
            measurement_date = Date(line_parts[4], dateformat"yyyy-mm-dd")
            # if after dm_dates[person_id], skip
            # check first if this is a dm patient
            if haskey(dm_dates, person_id)
                if measurement_date > dm_dates[person_id] continue end
            end
            # get value
            value = parse(Float64, line_parts[9])
            # set a1c[person_id]
            a1c[person_id] = value
        end
    end

    println(GREEN_FG, "Printing to output at: $output_file")
    # write to output
    # write header
    # id
    write(output, "person_id")
    # demography columns
    for key in keys(demography[1])
        write(output, ",$key")
    end
    # comorbid columns
    for key in keys(comorbids[1])
        write(output, ",$key")
    end
    # a1c and dm_date
    write(output, ",a1c,dm_date,dm_true")
    # end header
    write(output, "\n")
    
    # write data
    for id in ids
        # write id
        write(output, "$id")
        # write demography
        for key in keys(demography[id])
            write(output, ",$(demography[id][key])")
        end
        # write comorbid
        if !haskey(comorbids, id)
            comorbids[id] = Dict{String, Int}("triglyc" => 0, "kidney" => 0, "lipid" => 0, 
                "tension" => 0)
        end
        for key in keys(comorbids[id])
            write(output, ",$(comorbids[id][key])")
        end
        # write a1c
        if haskey(a1c, id)
            write(output, ",$(a1c[id])")
        else
            write(output, ",0.0")
        end
        # write dm_date
        if haskey(dm_dates, id)
            write(output, ",$(dm_dates[id])")
        else
            write(output, ",NA")
        end
        # write dm_true
        if in(id, dm_ids)
            write(output, ",1")
        else
            write(output, ",0")
        end
        # write new line
        write(output, "\n")
    end

    # close files
    close(person)
    close(condition)
    close(measurement)

    close(output)

    println("Done!", Crayon(reset=true))
end

main()