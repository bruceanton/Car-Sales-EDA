# Car Sales Exploratory Data Analysis Project

![Gif](media/script_gif.gif)

## Technologies:
- MySQL

## Project Overview

This project was made using a synthetic dataset of car sales (the same dataset used to make the Car Sales Interactive Dashboard project in Excel). After loading the data into MySQL, I performed data cleaning, feature engineering, and exploratory data analysis.

## Dataset
This project was made using the **Car Sales Report** dataset from Kaggle.

**Source:**
https://www.kaggle.com/datasets/missionjee/car-sales-report/data

## Data Cleaning / Feature Engineering
After importing the csv file into a table in MySQL, a 'duplicate' table containing the same information was created, so as to preserve the original dataset.

Notable steps in this part of the process include:

**(1)** Made the 'sale_month' and 'sale_year' columns from the provided date column for grouping/aggregation purposes.

SQL:

![Date](media/date.png)

Sale Date, Sale Month, and Sale Year Columns:

![Date](media/date_table.png)

**(2)** Tested a query to create an 'income_tier' column, then deciding against it after seeing the output.

SQL:

![Income Tier](media/income_tier.png)

Only Two Entries Returned:

![Income Tier](media/income_tier_table.png)

After looking more at the values in the annual_income column, it was clear that they were unrealistic and any attempted analysis with them would not be very meaningful.

**(3)** Created the 'price_tier' column, which placed cars into brackets by price.

SQL:

![Price Tier](media/price_tier.png)

Price and Price Tier Columns:

![Price Tier](media/price_tier_table.png)

## Exploratory Data Analysis
Notable inquiries include:

**(1)** How many sales per month were there in 2022?

SQL Query:

![Per Month](media/sales_per_month.png)

Output:

![Per Month](media/per_month_output.png)

**(2)** What are the brands of the top 10 most expensive cars in this dataset?

SQL Query:

![Brands](media/top_10_brand.png)

Output:

![Brands](media/t10_brand_output.png)

**(3)** What are the total number of cars sold per company in this dataset?

SQL Query:

![Total Sales](media/total_sales.png)

Output:

![Total Sales](media/total_sales_output.png)

**(4)** What are the total profits for each company in this dataset?

SQL Query:

![Profit](media/profit.png)

Output:

![Profit](media/profit_output.png)

**(5)** What is the average price of cars sold per company?

SQL Query:

![Avg Price](media/avg_price.png)

Output:

![Avg Price](media/avg_price_output.png)

**(6)** How many cars were purchased per gender in this dataset?

SQL Query:

![Gender](media/gender.png)

Output:

![Gender](media/gender_output.png)

**(7)** What is the average price of cars per color in this dataset?

SQL Query:

![Color](media/color.png)

Output:

![Color](media/color_output.png)

