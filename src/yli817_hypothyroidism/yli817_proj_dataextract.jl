using CSV, DataFrames, Statistics

# ─── Helpers ──────────────────────────────────────────────────────────────────

# Save a sorted list of Int IDs
function save_ids_to_file(ids::Set{Int}, path::AbstractString)
    open(path, "w") do io
        for id in sort(collect(ids))
            println(io, id)
        end
    end
end

# Summarize demographics for one cohort
function summarize_group(df::DataFrame, label::AbstractString)
    io = IOBuffer()
    println(io, "\n--- Summary for $label ---")

    # compute age
    df.age = 2025 .- df.year_of_birth

    # age stats
    println(io, "\nAge Summary:")
    println(io, describe(DataFrame(age = df.age)))

    # gender %
    println(io, "\nGender Concept ID Distribution (%):")
    gd = combine(groupby(df, :gender_concept_id), nrow => :count)
    gd.percent = round.(100 .* gd.count ./ sum(gd.count), digits=1)
    println(io, gd[:, [:gender_concept_id, :percent]])

    # race %
    println(io, "\nRace Concept ID Distribution (%):")
    rd = combine(groupby(df, :race_concept_id), nrow => :count)
    rd.percent = round.(100 .* rd.count ./ sum(rd.count), digits=1)
    println(io, rd[:, [:race_concept_id, :percent]])

    return String(take!(io))
end

# Summarize one biomarker for all three cohorts
function summarize_biomarker(meas::DataFrame, code::Int, name::AbstractString)
    io = IOBuffer()
    println(io, "\n=== $name (concept_id=$code) ===")

    sub = filter(row -> row.measurement_concept_id == code, meas)

    tbl = DataFrame(cohort=String[], n=Int[], mean=Float64[],
                    median=Float64[], std=Float64[], min=Float64[], max=Float64[])

    for cohort in ["T2DM", "Hypothyroid", "Both"]
        # <<< FIX: collect the iterator so length/min/etc work >>> 
        vals = collect(skipmissing(sub.value_as_number[sub.group .== cohort]))

        push!(tbl, (
            cohort,
            length(vals),
            length(vals)>0 ? mean(vals)    : NaN,
            length(vals)>0 ? median(vals)  : NaN,
            length(vals)>0 ? std(vals)     : NaN,
            length(vals)>0 ? minimum(vals) : NaN,
            length(vals)>0 ? maximum(vals) : NaN,
        ))
    end

    println(io, tbl)
    return String(take!(io))
end

# ─── 1. Identify our three cohorts ────────────────────────────────────────────

function identify_cohorts(t2dm_c::String, hypo_cond_c::String, hypo_drug_c::String)
    cond_csv = "/oscar/data/shared/ursa/synthetic_ri/adult_omop/condition_occurrence.csv"
    drug_csv = "/oscar/data/shared/ursa/synthetic_ri/adult_omop/drug_era.csv"

    t2dm_str = Set{String}()
    hypo_str = Set{String}()

    for r in CSV.File(cond_csv)
        c, p = string(r.condition_concept_id), string(r.person_id)
        if c == t2dm_c
            push!(t2dm_str, p)
        elseif c == hypo_cond_c
            push!(hypo_str, p)
        end
    end
    for r in CSV.File(drug_csv)
        if string(r.drug_concept_id) == hypo_drug_c
            push!(hypo_str, string(r.person_id))
        end
    end

    # convert to Int
    t2dm_ids = Set(parse.(Int, collect(t2dm_str)))
    hypo_ids = Set(parse.(Int, collect(hypo_str)))
    both_ids = intersect(t2dm_ids, hypo_ids)

    return t2dm_ids, hypo_ids, both_ids
end

# ─── 2. Load demographics and make summaries ─────────────────────────────────

const T2DM_CODE   = "201826"
const HYPO_COND   = "4309027"
const HYPO_DRUG   = "1501700"

println("🔍  Identifying cohorts…")
t2dm_ids, hypo_ids, both_ids = identify_cohorts(T2DM_CODE, HYPO_COND, HYPO_DRUG)

println("  • T2DM only:        ", length(t2dm_ids))
println("  • Hypothyroid only: ", length(hypo_ids))
println("  • Both:             ", length(both_ids))

# Save the both‐IDs for reference
save_ids_to_file(both_ids, "both_diseases_ids.txt")

println("📥  Loading person.csv…")
person_df = CSV.File("/oscar/data/shared/ursa/synthetic_ri/adult_omop/person.csv") |> DataFrame

# build each slice
t2dm_df  = filter(r->r.person_id in t2dm_ids,  person_df)
hypo_df  = filter(r->r.person_id in hypo_ids,  person_df)
both_df  = filter(r->r.person_id in both_ids,  person_df)

# Demographic summaries
println("📊  Computing demographics…")
s_t2dm  = summarize_group(t2dm_df, "T2DM")
s_hypo  = summarize_group(hypo_df, "Hypothyroidism")
s_both  = summarize_group(both_df, "Both Conditions")

# write out
open("yli817_group_summary_stats.txt","w") do io
    write(io, s_t2dm * "\n\n" * s_hypo * "\n\n" * s_both)
end

println("✅ Written group summary CSVs.")

# ─── 3. Subset and summarize measurement.csv ──────────────────────────────────

# biomarker codes
const GLUCOSE = 3004501    # Glucose [Mass/volume]
const T4FREE  = 3008598    # Thyroxine (T4) free [Mass/volume]

println("📥  Loading and subsetting measurement.csv…")
measurement_file = "/oscar/data/shared/ursa/synthetic_ri/adult_omop/measurement.csv"
wanted = Set([GLUCOSE, T4FREE])

meas = CSV.File(measurement_file;
        select=[:person_id, :measurement_concept_id, :value_as_number]) |>
       DataFrame

# coerce person_id to Int so it matches our cohorts
meas.person_id = parse.(Int, string.(meas.person_id))

# label each row by cohort
function cohort_label(pid)
    pid in both_ids   && return "Both"
    pid in t2dm_ids   && return "T2DM"
    pid in hypo_ids   && return "Hypothyroid"
    return missing
end

meas.group = cohort_label.(meas.person_id)

# drop rows not in one of the three cohorts
filter!(row -> !ismissing(row.group), meas)

# drop rows that aren’t one of our two biomarkers
filter!(row -> row.measurement_concept_id in wanted, meas)

println("  → Kept $(nrow(meas)) rows across the three cohorts")


# Summaries
b_s1 = summarize_biomarker(meas, GLUCOSE, "Glucose")
b_s2 = summarize_biomarker(meas, T4FREE,  "Free T4")

# write biomarker file
open("biomarker_summary_stats.txt","w") do io
    write(io, b_s1 * "\n\n" * b_s2)
end

println("✅ Written biomarker_summary_stats.csv")