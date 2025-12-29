# load packages
using BSON
using DataFrames
using Crayons
using Crayons.Box
RESET = Crayon(reset=true)

## FUNCTION FOR MANUAL ENTRY ##
function manual_entry()
    #intro
    println(LIGHT_MAGENTA_FG, "Manual entry mode selected. \n", Crayon(reset=true))
    # define variables
    params = Dict{String, Any}(
        "male" => 0, "female" => 0,
        "age" => 0, "white" => 0, "black" => 0, "asian" => 0, "native" => 0,
        "hispanic" => 0,
        "tension" => 0, "lipid" => 0, "kidney" => 0, "triglyc" => 0,
        "a1c" => 0.0
    )
    global patient_found = true
    global existing_diagnosis = false
    # define sets
    race_set = Set(["white", "black", "asian", "native"])
    gender_set = Set(["male", "female"])
    ethnicity_set = Set(["hispanic", "non-hispanic"])
    comorbids_set = Set(["y", "n"])

    # get demographics
    println(LIGHT_RED_BG, "Enter patient demographics:", Crayon(reset=true))

    # gender
    invalid = true
    while invalid
        print(LIGHT_RED_FG, "Sex (from 'male', 'female'): ", RESET)
        global gender = readline(stdin)

        if !in(gender, gender_set)
            println("Invalid input.")
            invalid = true
        elseif in(gender, gender_set)
            invalid = false
        end
    end

    # age
    invalid = true
    while invalid
        print(LIGHT_RED_FG, "Age (integer from 18 to 100): ", RESET)
        global age = tryparse(Int, readline(stdin))

        if age == nothing
            println("Invalid input.")
            invalid = true
        elseif age < 18 || age > 100
            println("Invalid input.")
            invalid = true
        else
            invalid = false
        end
    end

    # race
    invalid = true
    while invalid
        print(LIGHT_RED_FG, "Race (from 'white', 'black', 'asian', 'native'): ", RESET)
        global race = readline(stdin)

        if !in(race, race_set)
            println("Invalid input.")
            invalid = true
        elseif in(race, race_set)
            invalid = false
        end
    end

    # ethnicity
    invalid = true
    while invalid
        print(LIGHT_RED_FG, "Race (from 'hispanic', 'non-hispanic'): ", RESET)
        global ethnicity = readline(stdin)

        if !in(ethnicity, ethnicity_set)
            println("Invalid input.")
            invalid = true
        elseif in(ethnicity, ethnicity_set)
            invalid = false
        end
    end

    # get comorbdities/a1c
    println()
    println(LIGHT_GREEN_BG, "Enter clinical data:", Crayon(reset=true))

    # comorbidities: hypertension
    invalid = true
    while invalid
        print(LIGHT_GREEN_FG, "Existing diagnosis of hypertension (y/n)? ", RESET)
        global hypertension = readline(stdin)

        if !in(hypertension, comorbids_set)
            println("Invalid input.")
            invalid = true
        elseif in(hypertension, comorbids_set)
            invalid = false
        end
    end

    # comorbidities: hyperlipidemia
    invalid = true
    while invalid
        print(LIGHT_GREEN_FG, "... of hyperlipidemia (y/n)? ", RESET)
        global hyperlipidemia = readline(stdin)

        if !in(hyperlipidemia, comorbids_set)
            println("Invalid input.")
            invalid = true
        elseif in(hyperlipidemia, comorbids_set)
            invalid = false
        end
    end
    # comorbidities: kidney disease stage 1
    invalid = true
    while invalid
        print(LIGHT_GREEN_FG, "... of kidney disease, stage 1 (y/n)? ", RESET)
        global kidney = readline(stdin)

        if !in(kidney, comorbids_set)
            println("Invalid input.")
            invalid = true
        elseif in(kidney, comorbids_set)
            invalid = false
        end
    end
    # comorbidities: hypertriglyceridemia
    invalid = true
    while invalid
        print(LIGHT_GREEN_FG, "... of hypertriglyceridemia (y/n)? ", RESET)
        global triglyc = readline(stdin)

        if !in(triglyc, comorbids_set)
            println("Invalid input.")
            invalid = true
        elseif in(triglyc, comorbids_set)
            invalid = false
        end
    end

    # most recent a1c
    invalid = true
    while invalid
        print(LIGHT_GREEN_FG, "Most recent a1c measurement (0 if none): ", RESET)
        global a1c = tryparse(Float64, readline(stdin))

        if a1c == nothing
            println("Invalid input.")
            invalid = true
        elseif a1c < 0
            println("Invalid input.")
            invalid = true
        else
            invalid = false
        end
    end

    # construction params dictionary
    if gender == "male" params["male"] = 1 end
    if gender == "female" params["female"] = 1 end

    params["age"] = age

    if race == "white" params["white"] = 1 end
    if race == "black" params["black"] = 1 end
    if race == "asian" params["asian"] = 1 end
    if race == "native" params["native"] = 1 end

    if ethnicity == "hispanic" params["hispanic"] = 1 end

    if hyperlipidemia == "y" params["lipid"] = 1 end
    if hypertension == "y" params["tension"] = 1 end
    if kidney == "y" params["kidney"] = 1 end
    if triglyc == "y" params["triglyc"] = 1 end

    params["a1c"] = a1c

    return params

end

## FUNCTION FOR PATIENT ID INPUT ##
function patient_id_input()
    # intro
    println(LIGHT_MAGENTA_FG, "Patient ID entry mode selected. \n", Crayon(reset=true))

    # define variables
    global patient_set = Set()
    params = Dict{String, Any}(
        "male" => 0, "female" => 0,
        "age" => 0, "white" => 0, "black" => 0, "asian" => 0, "native" => 0,
        "hispanic" => 0,
        "tension" => 0, "lipid" => 0, "kidney" => 0, "triglyc" => 0,
        "a1c" => 0.0
    )
    global existing_diagnosis = false

    race_keys = Set(["white", "black", "asian", "native"])
    gender_keys = Set(["male", "female"])

    # get patient ID
    invalid = true
    while invalid
        print(LIGHT_BLUE_BG, "Enter patient_id:", RESET, " ")

        global patient_id = tryparse(Int, readline(stdin))
        if patient_id == nothing
            println("Invalid input.")
            invalid = true
        else
            invalid = false
        end
    end

    # load in data extract
    regression_data_file = "/oscar/data/methods2025/0_data/team02_data/regression_data_extract.csv"
    regression_data = open(regression_data_file, "r")

    # find patient_id in data extract
    for line in eachline(regression_data)
        # skip header
        if startswith(line, "person_id") continue end
        # split line into columns
        line_parts = split(line, ",")

        person_id = parse(Int, line_parts[1])
        push!(patient_set, person_id)

        # check if person_id matches
        if person_id != patient_id continue end

        # if person_id matches, create params dictionary
        params["male"] = parse(Int, line_parts[3])
        params["female"] = parse(Int, line_parts[6])
        params["age"] = parse(Int, line_parts[9])

        params["white"] = parse(Int, line_parts[4])
        params["black"] = parse(Int, line_parts[7])
        params["asian"] = parse(Int, line_parts[2])
        params["native"] = parse(Int, line_parts[5])

        params["hispanic"] = parse(Int, line_parts[8])

        params["tension"] = parse(Int, line_parts[10])
        params["lipid"] = parse(Int, line_parts[11])
        params["kidney"] = parse(Int, line_parts[13])
        params["triglyc"] = parse(Int, line_parts[12])

        params["a1c"] = parse(Float64, line_parts[14])

        global dm_true = parse(Int, line_parts[16])
    end

    # if patient_id is not in set, print error message
    if !in(patient_id, patient_set)
        println(LIGHT_RED_FG, "Patient ID not found in data extract.", RESET)
        println(LIGHT_RED_FG, "Please check the patient ID and try again.", RESET)
        global patient_found = false
    else
        println(LIGHT_BLUE_FG, "Patient ID found. Data retrieved...")
        # print data, demographics
        println("\n", LIGHT_RED_BG, "demographics:", RESET)
        
        # print gender
        print(LIGHT_RED_FG, "gender: ", RESET)
        for key in gender_keys
            if params[key] == 1 println(key) end
        end

        # print age
        println(LIGHT_RED_FG, "age: ", RESET, params["age"])

        # print race
        print(LIGHT_RED_FG, "race: ", RESET)
        for key in race_keys
            if params[key] == 1 println(key) end
        end

        # print ethnicity
        print(LIGHT_RED_FG, "ethnicity: ", RESET)
        if params["hispanic"] == 1 println("hispanic")
        else println("non-hispanic")
        end

        # print data, comorbids
        println("\n", LIGHT_GREEN_BG, "clinical data:", RESET)
        # print hypertension
        print(LIGHT_GREEN_FG, "hypertension: ", RESET)
        if params["tension"] == 1 println("yes")
        else println("no")
        end
        # print hyperlipidemia
        print(LIGHT_GREEN_FG, "hyperlipidemia: ", RESET)
        if params["lipid"] == 1 println("yes")
        else println("no")
        end
        # print kidney disease
        print(LIGHT_GREEN_FG, "kidney disease: ", RESET)
        if params["kidney"] == 1 println("yes")
        else println("no")
        end
        # print hypertriglyceridemia
        print(LIGHT_GREEN_FG, "hypertriglyceridemia: ", RESET)
        if params["triglyc"] == 1 println("yes")
        else println("no")
        end
        # print a1c
        println(LIGHT_GREEN_FG, "a1c: ", RESET, params["a1c"])

        # print dm_true
        if dm_true == 1 
            println("\n", LIGHT_MAGENTA_FG, "Patient has an existing diabetes diagnosis.")
            existing_diagnosis = true
        end

        global patient_found = true
    end
    # close file
    close(regression_data)

    return params
end

# main
function main()
    # intro
    println("\n", LIGHT_MAGENTA_BG, "Type 2 diabetes mellitus risk evaluator:", RESET, "\n")

    # load in data extract
    risk_data_file = "/oscar/data/methods2025/0_data/team02_data/regression_data_extract.csv"
    risk_file = open(risk_data_file, "r")

    # load in model coefficients
    coef_file = "/oscar/data/methods2025/pgundral/m25t02-HormoneX/app/coefficients.bson"
    coef_dict = BSON.load(coef_file)[:coef_dict]

    # mode
    invalid = true
    while invalid
        print(LIGHT_MAGENTA_FG, "Enter patient_id [P] or manual entry [M]? ", RESET)
        global mode = readline(stdin)

        if !in(mode, Set(["P", "M"]))
            println("Invalid mode '$mode'. Please enter either 'P' or 'M'.")
            invalid = true
        elseif in(mode, Set(["P", "M"]))
            invalid = false
        end
    end

    # println(coef_dict)

    if mode == "P"
        data = patient_id_input()
    elseif mode == "M"
        data = manual_entry()
    end

    ## CALCULATE RISK SCORE ##
    risk_score = coef_dict["(Intercept)"]

    for key in keys(coef_dict)
        if key == "(Intercept)" continue end
        risk_score += (coef_dict[key] * data[key])
    end

    println()
    if patient_found == false || existing_diagnosis == true
        probability = "NA"
    else
        # convert risk score to probability
        probability = 1 / (1 + exp(-risk_score))
    end
    println(LIGHT_MAGENTA_BG, "Risk score (0 to 1):", RESET, 
    LIGHT_MAGENTA_FG, " ", probability, RESET, "\n")

end

main()