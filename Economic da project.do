* ====================================================
* Step 1: Data Loading & Exploratory Analysis
* ====================================================

* 1. Setup & Load Data
* Change the path below to where you saved your CSV file
cd "H:\My Drive\Internship\Muskaan\IP3- Economic" 
import delimited "Cost_of_Living_Index_2022.csv", clear

* 2. Data Health Check
* Basic overview of rows, columns, and variable types
describe

* Check for any missing values in the dataset
misstable summarize

* Ensure every country is unique (no duplicate rows)
duplicates report country

* 3. Descriptive Statistics
* Get mean, min, max, and percentiles for the 6 key indices
summarize costoflivingindex rentindex costoflivingplusrentindex groceriesindex restaurantpriceindex localpurchasingpowerindex, detail

* 4. Correlation Analysis
* Check how closely related the variables are (to justify PCA later)
correlate costoflivingindex rentindex costoflivingplusrentindex groceriesindex restaurantpriceindex localpurchasingpowerindex

* 5. Visualizations for Inspection
* Boxplots to identify outliers in the main costs
graph box costoflivingindex rentindex groceriesindex, title("Outlier Check: Key Cost Indices") name(boxplots, replace)

* Histograms to see if data is skewed
histogram costoflivingindex, normal title("Distribution of Cost of Living") name(hist_col, replace)
histogram localpurchasingpowerindex, normal title("Distribution of Purchasing Power") name(hist_purchasing, replace)


* ====================================================
* Step 2: Principal Component Analysis (PCA)
* ====================================================

* 1. Run PCA
* We include all 6 continuous cost indices
pca costoflivingindex rentindex costoflivingplusrentindex groceriesindex restaurantpriceindex localpurchasingpowerindex

* 2. Determine Number of Components (Scree Plot)
* Visually check where the curve flattens (the "elbow")
screeplot, yline(1) title("Scree Plot: Eigenvalues") name(scree, replace)

* 3. Interpret the Components (Loadings)
* This shows which original variables drive each component
estat loadings

* 4. Save the Principal Components
* Based on the Scree Plot (Eigenvalue > 1), we keep the first 2 components
* PC1 = Overall Cost, PC2 = Purchasing Power/Variance
predict pc1 pc2, score

* 5. Visualization of the Reduced Data
* Plot the countries on the new 2D map (PC1 vs PC2)
scatter pc2 pc1, mlabel(country) title("PCA Map: Cost vs. Purchasing Power") name(pca_map, replace)

* ====================================================
* Step 3: K-Means Clustering (Building the Archetypes)
* ====================================================

* 1. Perform K-Means Clustering
* We group countries based on the 2 components (Cost & Wealth)
* We choose k(3) based on the analysis (Low, Medium, High)
set seed 12345  // Ensures you get the same results every time
cluster kmeans pc1 pc2, k(3) name(archetype_id)

* 2. Check the Cluster Sizes
* See how many countries fall into each group
tabulate archetype_id

* 3. Profile the "Archetypes" (The Most Important Part)
* We calculate the REAL average costs for each group to name them.
* (e.g., Is Group 1 the "Rich" one or the "Poor" one?)
tabstat costoflivingindex rentindex localpurchasingpowerindex, by(archetype_id) stat(mean)

* 4. Visualize the Archetypes
* Scatter plot of the clusters on your PCA map
* Different colors = Different Economic Archetypes
twoway (scatter pc2 pc1 if archetype_id==1, mcolor(red) msize(small))   ///
       (scatter pc2 pc1 if archetype_id==2, mcolor(blue) msize(small))  ///
       (scatter pc2 pc1 if archetype_id==3, mcolor(green) msize(small)), ///
       legend(order(1 "Cluster 1" 2 "Cluster 2" 3 "Cluster 3"))          ///
       title("World Economic Archetypes")                                ///
       xtitle("PC1: Cost of Living (Expense)")                           ///
       ytitle("PC2: Purchasing Power (Wealth)")                          ///
       name(cluster_plot, replace)
	   
* ====================================================
* Step 4: Cluster Validation (Who is in which group?)
* ====================================================

* 1. Sort Data by Cluster
* This groups the countries together so we can read the list easily
sort archetype_id costoflivingindex

* 2. Inspect Cluster 1: "The Affluent West" (High Cost / High Wealth)
* Expectation: USA, Switzerland, Australia, Singapore, Northern Europe
list country costoflivingindex localpurchasingpowerindex if archetype_id==1, clean noobs

* 3. Inspect Cluster 2: "The Moderate Middle" (Medium Cost / Medium Wealth)
* Expectation: Southern/Eastern Europe (Spain, Poland), Wealthier Asian nations (China?)
list country costoflivingindex localpurchasingpowerindex if archetype_id==2, clean noobs

* 4. Inspect Cluster 3: "The Emerging Global South" (Low Cost / Low Wealth)
* Expectation: India, Pakistan, Latin America, Africa
list country costoflivingindex localpurchasingpowerindex if archetype_id==3, clean noobs

* 5. Export Final List for Your Report
* Save this to Excel so you can format it nicely for your final presentation
export excel country archetype_id costoflivingindex localpurchasingpowerindex using "Final_Cluster_Results.xlsx", firstrow(variables) replace

* ====================================================
* Step 5: Labeling & Final Visualization (FIXED)
* ====================================================

* 1. Define Labels (Optional, but good for tables)
label define cluster_names 1 "Affluent" 2 "Moderate" 3 "Emerging"
label values archetype_id cluster_names

* 2. Generate the Graph
* We plot them in numerical order so the legend is easy:
* Plot #1 = Cluster 1 (Affluent) -> RED
* Plot #2 = Cluster 2 (Moderate) -> BLUE
* Plot #3 = Cluster 3 (Emerging) -> GREEN

twoway (scatter pc2 pc1 if archetype_id==1, mcolor(red) msymbol(O) msize(small))   ///
       (scatter pc2 pc1 if archetype_id==2, mcolor(blue) msymbol(D) msize(small))    ///
       (scatter pc2 pc1 if archetype_id==3, mcolor(green) msymbol(T) msize(small)),    ///
       legend(order(1 "Affluent / High Cost" 2 "Moderate / Transition" 3 "Emerging / Low Cost")) ///
       title("Global Economic Archetypes (2022)")                                    ///
       subtitle("K-Means Clustering: Segmentation by Cost & Wealth")                 ///
       xtitle("PC1: Cost of Living (Expensive ->)")                                  ///
       ytitle("PC2: Purchasing Power (Wealth ->)")                                   ///
       note("Data: Cost of Living Index 2022. N=139 Countries.")                     ///
       name(Final_Cluster_Map_Fixed, replace)

	   
* ====================================================
* Step 6: Save Final Dataset
* ====================================================

* 1. Keep only the variables you need for the final report
keep country archetype_id costoflivingindex rentindex localpurchasingpowerindex pc1 pc2

* 2. Sort them nicely
sort archetype_id country

* 3. Save as a Stata file (for future use)
save "Project2_Final_Results.dta", replace

* 4. Export to Excel (for your supervisor/report)
* (Make sure the Excel file is CLOSED before running this!)
export excel using "Project2_Final_Results.xlsx", firstrow(variables) replace
