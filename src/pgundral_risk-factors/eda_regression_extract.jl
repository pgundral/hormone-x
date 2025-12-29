using DataFrames
using CSV
using Statistics

using Crayons
using Crayons.Box

function main()
    println(BLUE_FG, "Extracting data from tables ...")

    println("Defining file paths...")
    # files
    cohort_file    = "/oscar/data/methods2025/0_data/team02_data/final_cohort.csv"
    condition_file = "/oscar/data/shared/ursa/synthetic_ri/adult_omop/condition_occurrence.csv"

    output_file    = "/oscar/data/methods2025/0_data/team02_data/condition_output.txt"

    println("Making handles...")
    # handles
    cohort     = CSV.File(cohort_file) |> DataFrame
    conditions = open(condition_file, "r")
    output     = open(output_file, "w")

    indx = Set()
    triglyc = Dict()
    hylip = Dict()
    hyptense = Dict()
    kidney = Dict()

    male = Dict()
    female = Dict()
    age = Dict()
    white = Dict()
    black = Dict()
    asian = Dict()
    native = Dict()
    hispanic = Dict()

    # get all person_id indxes
    for person in cohort.person_id
        push!(indx, person)
    end
    
    for person in indx
        if !haskey(triglyc, person) 
            triglyc[person] = 0
        end
        if !haskey(hylip, person) 
            hylip[person] = 0
        end
        if !haskey(hyptense, person) 
            hyptense[person] = 0
        end
        if !haskey(kidney, person) 
            kidney[person] = 0
        end

        if !haskey(white, person) 
            white[person] = 0
        end
        if !haskey(black, person) 
            black[person] = 0
        end
        if !haskey(asian, person) 
            asian[person] = 0
        end
        if !haskey(native, person) 
            native[person] = 0
        end

    end

    for line in eachline(conditions)

        line_parts = split(line, ",")

        if startswith(line, "condition_occurrence_id") continue end

        person_id = parse(Int, line_parts[2])
        condition_concept = parse(Int, line_parts[3])

        if in(person_id, indx)
            if condition_concept == 201826 continue end

            # check comorbids
            if condition_concept == 4120314 #hypertrigylcerides
                triglyc[person_id] = 1
            elseif condition_concept == 432867 #hyperlipidemia
                hylip[person_id] = 1
            elseif condition_concept == 320128 #essential hypertension
                hyptense[person_id] = 1
            elseif condition_concept == 443614 #chronic kidney disease stage 1
                kidney[person_id] = 1
            end

        end

    end

    for person in indx
        row = cohort[cohort.person_id .== person, :]

        patient_age = 2025 - row.year_of_birth[1]
        age[person] = patient_age

        gender = row.gender[1]
        if gender == "Male"
            male[person] = 1
            female[person] = 0
        elseif gender == "Female"
            male[person] = 0
            female[person] = 1
        else
            male[person] = 0
            female[person] = 0
        end 

        race = row.race[1]
        if race == "White"
            white[person] = 1
        elseif race == "Black or African American"
            black[person] = 1
        elseif race == "Asian"
            asian[person] = 1
        elseif race == "American Indian or Alaska Native"
            native[person] = 1
        end

        ethnicity = row.ethnicity[1]
        if ethnicity == "Hispanic or Latino"
            hispanic[person] = 1
        else
            hispanic[person] = 0
        end

    end

    println("Writing to output...")

    write(output, "person_id,male,female,age,white,black,asian,native,hispanic,")
    write(output, "hypertrigylcerides,hyperlipidemia,essential_hypertension,kidney_disease,dm2\n")

    for person in indx
        write(output, "$person,$(male[person]),$(female[person]),$(age[person]),$(white[person]),")
        write(output, "$(black[person]),$(asian[person]),$(native[person]),$(hispanic[person]),")
        write(output, "$(triglyc[person]),$(hylip[person]),$(hyptense[person]),$(kidney[person]),1\n")
    end

    close(conditions)
    close(output)
    println("Done!", Crayons(reset=true))
end

main()