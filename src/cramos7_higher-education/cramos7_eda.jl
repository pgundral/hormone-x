using CSV
using DataFrames
using Plots  # Now we're using Plots as intended

# Load the data
file_path = "/oscar/data/methods2025/cramos7/2_project/cramos7_data_extract.txt"
data = CSV.read(file_path, DataFrame, delim=',')  # Assuming it's comma-delimited

# Print the column names to verify them (optional, for debugging)
println("Column names in the dataset: ", names(data))

# Access the columns by name
has_higher_ed_column = data[!, :has_higher_ed]
age_at_dx_column = data[!, :age_at_dx]

# Check the first few values to confirm
println("First few values of 'has_higher_ed': ", first(has_higher_ed_column, 5))
println("First few values of 'age_at_dx': ", first(age_at_dx_column, 5))

# Create the boxplot using Plots
boxplot([age_at_dx_column[has_higher_ed_column .== 0], age_at_dx_column[has_higher_ed_column .== 1]],
    labels=["No Higher Ed", "Has Higher Ed"],
    xlabel="Has Higher Education (0 = No, 1 = Yes)",
    ylabel="Age at Diagnosis",
    title="Boxplot of Age at Diagnosis by Education Level",
    color=[:blue, :orange],  # Color for each group
    legend=false              # No legend
)

# Save the plot as a PNG image
savefig("/oscar/data/methods2025/cramos7/2_project/boxplot_age_at_dx_by_education.png")

println("✅ Boxplot saved successfully!")
