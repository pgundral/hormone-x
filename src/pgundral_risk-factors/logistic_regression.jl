# Import Packages
using Pkg
using DataFrames
using CSV
using Plots
using GLM
using StatsBase
# using Lathe
using MLBase
# using ClassImbalance
using ROCAnalysis

using BSON

using Crayons
using Crayons.Box

# fm = @formula(DM2 ~ CONDITION1 + CONDITION2 + AGE + RACE + GENDER... etc)
# logit = glm(fm, train, Binomial(), ProbitLink())

function main()
    # intro
    println(GREEN_FG, "\nTraining logistic regression model...\n", Crayon(reset=true))

    # data extract file
    println("Opening data extract.")
    df = DataFrame(CSV.File("/oscar/data/methods2025/0_data/team02_data/regression_data_extract.csv"))

    # output file
    output_file = "/oscar/data/methods2025/0_data/team02_data/glm_output.txt"
    output = open(output_file, "w")

    # define formula
    # person_id,asian,male,white,native,female,black,hispanic,age,tension,lipid,triglyc,kidney,a1c,dm_date,dm_true
    fm = @formula(dm_true ~ male + female + age + white + black + asian + native + hispanic + triglyc 
    + lipid + tension + kidney + a1c)

    println("Training regression on formula: $fm\n")
    logit = glm(fm, df, Binomial(), ProbitLink())

    println(GREEN_FG, "Writing output to: $output_file...")
    write(output, "$logit")

    coef_df = DataFrame(term = coefnames(logit), estimate = coef(logit))
    coef_dict = Dict{String, Float64}()

    for row in eachrow(coef_df)
        coef_dict[row.term] = row.estimate
    end

    BSON.@save "/oscar/data/methods2025/pgundral/m25t02-HormoneX/app/coefficients.bson" coef_dict

    println("Done!\n", Crayon(reset=true))
end

main()