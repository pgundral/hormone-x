
# using DataFrames
# using CSV
# using Statistics
using Dates

# intro
println("Julia!")

condition_file   = "/oscar/data/shared/ursa/synthetic_ri/demo_omop/condition_occurrence.csv"
condition = open(condition_file, "r")


comorbids = Dict{Int, Dict{String, Int}}()
dm_dates = Dict{Int, Date}()
dm_ids = Set()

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

close(condition)

println(keys(comorbids))


