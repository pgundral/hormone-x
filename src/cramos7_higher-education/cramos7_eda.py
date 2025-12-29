import pandas as pd
from scipy.stats import ttest_ind
import matplotlib.pyplot as plt

# Load the data
file_path = "cramos7_data_extract.txt"
data = pd.read_csv(file_path, sep=",")  # Adjusted delimiter to ','

# Rename columns for clarity
data.rename(columns={
    'age_at_dx': 'AgeAtDiagnosis',
    'has_higher_ed': 'Education'
}, inplace=True)

# Map Education column to meaningful labels
data['Education'] = data['Education'].map({1: 'Higher', 0: 'NoHigher'})

# Ensure the necessary columns exist
if 'Education' not in data.columns or 'AgeAtDiagnosis' not in data.columns:
    raise ValueError("The required columns 'Education' and 'AgeAtDiagnosis' are missing in the dataset.")

# Create groups based on education level
higher_education = data[data['Education'] == 'Higher']
no_higher_education = data[data['Education'] == 'NoHigher']

# Box plot
plt.figure(figsize=(8, 6))
plt.boxplot(
    [higher_education['AgeAtDiagnosis'], no_higher_education['AgeAtDiagnosis']],
    tick_labels=['Higher Education', 'No Higher Education']  # Updated parameter
)
plt.title('Age at Diagnosis by Education Level')
plt.ylabel('Age at Diagnosis')
plt.savefig("cramos7_boxplot.png")
plt.close()

# Summary statistics
summary_stats = {
    "Higher Education": higher_education['AgeAtDiagnosis'].describe(),
    "No Higher Education": no_higher_education['AgeAtDiagnosis'].describe()
}

# Save summary statistics to a file
with open("cramos7_summary_stats.txt", "w") as f_summary:
    for group, stats in summary_stats.items():
        f_summary.write(f"{group}:\n{stats}\n\n")

# Perform a t-test on the two groups
t_stat, p_value = ttest_ind(
    higher_education['AgeAtDiagnosis'].dropna(),
    no_higher_education['AgeAtDiagnosis'].dropna(),
    equal_var=False  # Welch's t-test, does not assume equal variance
)

# Save t-test results to a separate file
with open("cramos7_ttest_results.txt", "w") as f_ttest:
    f_ttest.write(f"T-Statistic: {t_stat}\n")
    f_ttest.write(f"P-Value: {p_value}\n")

# Append t-test results to the summary statistics file
with open("cramos7_summary_stats.txt", "a") as f_summary_append:
    f_summary_append.write(f"T-Test Results:\n")
    f_summary_append.write(f"T-Statistic: {t_stat}\n")
    f_summary_append.write(f"P-Value: {p_value}\n")
    if p_value < 0.05:
        f_summary_append.write("Interpretation: The difference in means is statistically significant (p < 0.05).\n")
    else:
        f_summary_append.write("Interpretation: The difference in means is not statistically significant (p >= 0.05).\n")