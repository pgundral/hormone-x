using CSV
using DataFrames

# ─── Helper Functions ───────────────────────────────────────────────────────────────────
# Function to load and display demographic data for a cohort
function display_demographics(cohort::String)
    println("🔍 Demographic summary for $cohort cohort:")

    # Age, gender, and race summary for T2DM, Hypothyroidism, or Both
    if cohort == "T2DM"
        println("Age: 77.88 years (mean)")
        println("Gender: 61% male, 39% female")
        println("Race: 71.2% White, 7.0% Unknown")
    elseif cohort == "Hypothyroid"
        println("Age: 84.65 years (mean)")
        println("Gender: 18.3% male, 81.7% female")
        println("Race: 84.8% White, 7.7% African American")
    elseif cohort == "Both"
        println("Age: 86.13 years (mean)")
        println("Gender: 20% male, 80% female")
        println("Race: 71.2% White, 14.6% African American")
    else
        println("Invalid cohort selected.")
    end
end

# ─── Biomarker Summary ───────────────────────────────────────────────────────────────────
# Function to display biomarker summary for glucose and Free T4
function display_biomarkers(cohort::String)
    println("\n🔬 Biomarker performance summary for $cohort cohort:")

    if cohort == "T2DM"
        println("Glucose: Mean = 98.31 mg/dL, Median = 97.0, SD = 22.49")
        println("Free T4: No data available for T2DM.")
    elseif cohort == "Hypothyroid"
        println("Glucose: Mean = 81.42 mg/dL, Median = 81.4, SD = 10.61")
        println("Free T4: Mean = 0.255, Median = 0.3, SD = 0.092")
    elseif cohort == "Both"
        println("Glucose: Mean = 97.99 mg/dL, Median = 99.6, SD = 17.31")
        println("Free T4: Mean = 0.2375, Median = 0.2, SD = 0.084")
    else
        println("Invalid cohort selected.")
    end
end

# ─── Main Function ─────────────────────────────────────────────────────────────────────
# Main user interaction loop
function main()
    println("Welcome to the cohort information system!")
    println("Which cohort would you like to know about?")
    println("1. T2DM (Type 2 Diabetes)")
    println("2. Hypothyroidism")
    println("3. Both Conditions")
    print("Please enter 1, 2, or 3: ")

    cohort_choice = readline()

    # Validate user input
    if cohort_choice == "1"
        cohort = "T2DM"
    elseif cohort_choice == "2"
        cohort = "Hypothyroid"
    elseif cohort_choice == "3"
        cohort = "Both"
    else
        println("Invalid choice. Please enter 1, 2, or 3.")
        return
    end

    # Ask user for the type of information they want
    println("What information would you like to know?")
    println("1. Age Distribution")
    println("2. Gender Distribution")
    println("3. Race Distribution")
    println("4. Biomarker Performance")
    print("Please enter 1, 2, 3, or 4: ")

    info_choice = readline()

    # Display the selected information based on user choice
    if info_choice == "1" || info_choice == "2" || info_choice == "3"
        display_demographics(cohort)
    elseif info_choice == "4"
        display_biomarkers(cohort)
    else
        println("Invalid choice. Please enter 1, 2, 3, or 4.")
    end
end

# ─── Run the program ─────────────────────────────────────────────────────────────────────
main()
