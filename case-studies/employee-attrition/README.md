# Employee Attrition & Workforce Analytics — Project 02
Author: Alanna Thornton

Source: IBM HR Analytics Employee Attrition & Performance, fictional data created by IBM data scientists and published by pavansubhasht on [Kaggle](https://www.kaggle.com/datasets/pavansubhasht/ibm-hr-analytics-attrition-dataset). Kaggle lists the database as [ODbL 1.0](https://opendatacommons.org/licenses/odbl/1-0/) and contents as [DbCL 1.0](https://opendatacommons.org/licenses/dbcl/1-0/). The CSV is unchanged from the supplied raw source. No real employee records are included.

Files: raw CSV, SQL execution and validation log, and Colab notebook with saved results. The public SQL and notebook replace the original Google Cloud project ID with YOUR_PROJECT_ID.

To reproduce: create a BigQuery project and dataset named employee_attrition; import the CSV into employees_raw with the schema inferred or explicitly set (Attrition, OverTime, and Over18 boolean; numeric fields integer; other fields string). Replace YOUR_PROJECT_ID with your own project ID. Review the SQL log and execute queries in order; step 13 creates employees_cleaned (use a fresh dataset or a new table name if this table already exists). Authenticate in Google Colab and rerun the notebook after replacing the project ID. Python libraries: pandas, numpy, matplotlib, seaborn, google-cloud-bigquery (and BigQuery dataframe dependencies). Google Colab authenticates to the user's own cloud account. The notebook includes saved outputs for viewing without access to BigQuery. [Published Tableau dashboard](https://public.tableau.com/app/profile/alanna.thornton/viz/EmployeeAttritionAnalysis_17982716802410/EmployeeAttritionAnalysis).

Observed attrition is a prevalence/proportion in this synthetic dataset, not an annualized turnover rate, and the findings are associative, not causal.
