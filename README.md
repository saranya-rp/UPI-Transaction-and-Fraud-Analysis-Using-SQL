# ***# UPI Transaction Analysis Using SQL***





## \## 1.Project Overview:



This project focuses on analysing UPI transactions using MySQL **to identify transaction patterns, user behaviour, merchant performance, and potential fraudulent activities.**



The project uses a relational database containing four tables: **transactions, users, merchants, and fraud\_labels.**



SQL queries are used to solve real-world business questions and generate meaningful insights that can support data-driven decision-making.







## \## 2.Project Objectives:



* Analyse overall UPI transaction volume and transaction value.



* Understand transaction success and failure patterns.



* Identify high-risk transactions and potential fraud indicators.



* Evaluate merchant transaction performance.



* Analyse user transaction behaviour and spending patterns.



* Generate meaningful business insights using SQL.





### 

## \## 3. Dataset Description:



The project uses a synthetic UPI transaction dataset designed for fraud detection and spending analytics.



#### \### 3.1 Dataset Details



\- \*\*Dataset Source:\*\* \[UPI Fraud Detection Dataset – GitHub](https://github.com/iamgokulchowdary/UPI-Fraud-Detection-System)



* **transactions: 20,000**



* **Total users: 2,000**



* **Total merchants: 400**



* **Time period: January 2024 – December 2024**



* **Data format: CSV files**



##### \### 3.2 Dataset Files



The dataset consists of four CSV files:



1\. **transactions\_clean.csv** – Contains transaction details, including amount, timestamp, payment app, transaction status, and fraud indicators.



2\. **users.csv** – Contains user information and behavioural attributes.



3\. **merchants.csv** – Contains merchant details and business attributes.



4\. **fraud\_labels.csv** – Contains fraud labels and related transaction risk indicators.



The CSV files were imported into MySQL to create a relational database for analysis.







## \## 4.Database Schema:



The project database, **upi\_payments**, contains four related tables designed to analyse UPI transactions, user behaviour, merchant performance, and potential fraudulent activities.



##### \### 4.1 Transactions



Stores individual UPI transaction records, including:



* Transaction ID, user ID and receiver details.
* 
* Transaction amount, date and timestamp.
* 
* Payment app, device type and transaction type.
* 
* Transaction status (Success, Failed or Pending).



Behavioural and risk-related attributes such as transaction velocity, amount deviation and fraud indicator.



##### \### 4.2 Users



Contains user-level information, including:



* Age group and city details.



* KYC status and account age.



* Linked bank count.



* Average monthly transactions and transaction value.



* Preferred payment app and device.



* Loyalty score and high-risk user indicator.



##### \### 4.3 Merchants



Contains merchant-level information, including:



* Merchant name and category.
* 
* Merchant size and city.
* 
* City tier and average daily transactions.
* 
* Registration status and merchant rating.



##### \### 4.4 Fraud Labels



Contains transaction-level fraud labelling and risk indicators, including:



* Transaction ID, user ID and receiver ID.



* Transaction amount and timestamp.



* Fraud indicator.



* New device flag and IP location mismatch.



* Failed attempts, transaction velocity and amount deviation score.





##### \### 4.5 Table Relationships



1. **transactions.user\_id → users.user\_id**

2. **fraud\_labels.transaction\_id → transactions.transaction\_id**

3. **fraud\_labels.user\_id → users.user\_id**



**Merchant records are linked during analysis using transactions.receiver\_id = merchants.merchant\_id when receiver\_type = Merchant. This is a logical join, not an enforced foreign-key relationship.**



##### 

##### \### 4.6 Entity Relationship Diagram (ERD)



The ER diagram shows the four database tables and their declared relationships.



**Diagram: Documentation/UPI\_Tables\_ER\_Diagram.png**



**Editable model: Documentation/UPI\_Tables\_ER\_Diagram.mwb**





## \## 5. SQL Skills \& Concepts Used:



The project was **developed using MySQL 8.0.46**, applying SQL techniques to analyse transaction data and answer business questions.



##### \### 5.1 SQL Concepts



* **Filtering and Sorting:** WHERE, ORDER BY, LIMIT



* **Aggregation:** COUNT(), SUM(), AVG(), MIN(), MAX()



* **Grouping:** GROUP BY and HAVING



* **Conditional Logic:** CASE WHEN



* **Joins:** INNER JOIN and LEFT JOIN



* **Subqueries:** Nested queries for business analysis



* **Common Table Expressions:** CTEs using WITH



* **Window Functions:** DENSE\_RANK() and NTILE()



* **Data Formatting:** ROUND(), CONCAT() and CONCAT\_WS()



* **Analytical Calculations:** Percentage calculations, transaction rankings and aggregate comparisons.



**These techniques were applied across transaction, fraud, merchant and user behaviour analysis.**





## \## 6. SQL Analysis Modules:



The project is organised into **four SQL analysis modules**, each focusing on a different business area.



##### &#x20;### 6.1 Transaction Analysis



**File: transaction\_analysis.sql**



Analyses overall transaction performance, including:



* Total transaction volume and transaction value.



* Transaction status distribution.



* Transaction trends over time.



* Transaction behaviour across different categories.



##### \### 6.2 Fraud Analysis



**File: fraud\_analysis.sql**



Examines fraud patterns and transaction risk indicators, including:



* Fraud and non-fraud transaction distribution.



* Fraud transaction rates.



* Risk indicators associated with fraudulent transactions.



* Fraud patterns across transaction characteristics.



##### \### 6.3 Merchant Analysis



**File: merchant\_analysis.sql**



Evaluates merchant performance, including:



* Merchant transaction volume.



* Total transaction value by merchant.



* Average transaction value.



* Merchant performance comparisons.



##### \### 6.4 User Analysis



**File: user\_analysis.sql**



Studies user transaction behaviour, including:



* User transaction activity.



* Transaction value by user.



* User behaviour and transaction patterns.



* User-level transaction failure rates.



## 

## \## 7. Key Business Insights:



##### \### 7.1 Transaction Analysis



* **Overall Performance:**The dataset contains 20,000 transactions with a total transaction value of ₹1.75 crore. The transaction success rate is 88.14%, while the remaining transactions are 

&#x20;   failed or pending.



* **Transaction Preferences:** P2M (Person-to-Merchant) payments recorded the highest transaction volume with 7,014 transactions, indicating strong merchant-payment activity in the dataset.



* **Payment App Usage:** GPay accounted for the largest share of transactions (32.19%), followed by PhonePe (29.32%). Together, these two applications contributed 61.51% of the total transaction volume.



* **Transaction Timing:** Weekdays accounted for 71.86% of transaction activity, with 2 PM emerging as the busiest hour. This highlights the concentration of payment activity during regular

&#x20;  working hours.



* **Monthly Trends:** December recorded the highest monthly transaction value of ₹16.04 lakh, while January had the highest transaction count with 1,761 transactions.



##### \### 7.2 Fraud Analysis



* **Overall Fraud Pattern:** Out of 20,000 transactions, 763 were labelled as fraudulent, resulting in an overall fraud rate of 3.82%.



* **New Device Risk:** Transactions from new devices recorded a fraud rate of 12.35%, compared with 3.22% for previously used devices. This indicates a considerably higher fraud association with new-device transactions.



* **Location Mismatch:** Transactions with IP location mismatches had a fraud rate of 9.75%, compared with 3.58% for transactions without mismatches.



* **Failed Attempt Pattern:** Transactions associated with three or more failed attempts recorded a fraud rate of 6.56%, the highest among the failed-attempt groups.



* **Amount Deviation:** Transactions in the highest amount-deviation quartile (Q4) recorded a fraud rate of 4.89%, compared with 3.16% in the lowest quartile (Q1).



* **Combined Risk Indicators:** Among 643 transactions containing three or more suspicious characteristics, 73 were labelled as fraudulent. This demonstrates the analytical value of examining multiple risk indicators together.



##### \### 7.3 Merchant Analysis



* **Category Performance:** Food \& Dining generated the highest transaction value at ₹21.56 lakh, followed by Grocery at ₹18.68 lakh, highlighting their contribution to merchant payment activity.



* **Average Transaction Value:** Entertainment recorded the highest average transaction value of ₹958.82, indicating a higher average payment amount compared with the other merchant categories.



* **Category Transaction Volume:** Fuel recorded the lowest transaction volume, with 156 transactions across five merchants.



* **Merchant Revenue Contribution:** Merchant\_72 generated the highest transaction value of ₹63,685.58 among the analysed merchants.



* **Merchant Activity:** Merchant\_383 recorded the highest transaction count, with 53 transactions, showing that transaction volume and total transaction value can identify different top-performing merchants.



##### \### 7.4 User Analysis



* **User Activity:** All 2,000 registered users made at least one transaction during the dataset period, indicating activity across the entire registered user base.



* **Transaction Frequency:** USR01262 recorded the highest transaction count among the displayed users, with 22 transactions.



* **User Transaction Value:** USR01289 recorded the highest total transaction value among the displayed users, amounting to ₹32,554.62.



* **Transaction Failure Behaviour:** The displayed user-level results include failure rates reaching 45.45%. Such patterns can help identify users whose transaction failures may require further investigation.



**Note**: This project uses a synthetic UPI transaction dataset for educational and analytical purposes. All insights, transaction patterns, and fraud indicators are derived from the available 



dataset and should not be interpreted as actual banking statistics or confirmed real-world fraud cases. The analysis demonstrates how SQL can support transaction monitoring, user behaviour 



analysis, merchant performance evaluation, and the identification of potential risk patterns. The findings indicate associations within the dataset and do not establish causation.



## 

## \## 8. Project Folder Structure:





UPI\_SQL\_PROJECT/

│

├── Dataset/

│   ├── transactions\_clean.csv

│   ├── users.csv

│   ├── merchants.csv

│   └── fraud\_labels.csv

│

├── SQL\_Queries/

│   ├── transaction\_analysis.sql

│   ├── fraud\_analysis.sql

│   ├── merchant\_analysis.sql

│   └── user\_analysis.sql

│

├── Documentation/

│   ├── Database\_Schema\_Documentation.docx

│   ├── UPI\_Tables\_ER\_Diagram.mwb

│   └── UPI\_Tables\_ER\_Diagram.png

│

└── README.md





## \## 9. What I Learned:



Through this project, I gained practical experience in:



* &#x20;Writing SQL queries to solve business-related analytical questions.



* &#x20;Retrieving and analysing data from multiple relational tables using JOINs.



* &#x20;Applying aggregate functions, GROUP BY, HAVING, and ORDER BY for data summarisation.



* &#x20;Using subqueries and conditional logic to perform detailed analysis.



* &#x20;Analysing transaction trends, user behaviour, and merchant performance.



* &#x20;Identifying potential fraud patterns through transaction-level risk indicators.



* &#x20;Converting SQL query results into meaningful business insights.



* &#x20;Understanding how relational databases support data-driven decision-making.







## \## 10. Future Scope:



This project can be extended with additional analytical capabilities:



* **Dashboard Development:** Build an interactive Power BI dashboard to visualise transaction trends, merchant performance, and fraud patterns.



* **Advanced Fraud Detection:** Apply machine learning techniques to identify potentially fraudulent transactions.



* **Real-Time Transaction Monitoring:** Extend the analysis to monitor transaction activity and flag unusual patterns in near real time.



* **Advanced User Analytics:** Explore customer segmentation, spending behaviour, and transaction patterns.



* **Performance Optimisation:** Improve query performance using indexing and query optimisation techniques.



* **Larger Dataset Analysis:** Extend the project using larger and more diverse transaction datasets to explore additional business patterns.







## \## 11. Conclusion:



This project demonstrates the practical application of MySQL for analysing UPI transaction data and solving business-related analytical problems using structured SQL queries.



Through four major analysis areas—transaction performance, fraud patterns, merchant performance, and user behaviour—the project explores payment trends, identifies potential risk indicators, and generates meaningful business insights from relational data.



It provided hands-on experience in SQL concepts such as joins, subqueries, aggregations, CTEs, and window functions, while strengthening my ability to translate business questions into analytical queries and interpret the results.



Generative AI tools were also used as supporting resources during the project development process for technical guidance, understanding SQL concepts, and improving project documentation. The SQL analysis, query execution, and interpretation of results formed the core of the project.



Overall, this project strengthened my practical SQL and analytical problem-solving skills and demonstrated how data analysis can support informed, data-driven business decisions.

