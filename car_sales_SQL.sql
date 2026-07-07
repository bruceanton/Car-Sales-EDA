-- Creating the Schema.

CREATE SCHEMA car_sales;

-- Creating the Table.

CREATE TABLE car_sales (
    car_id VARCHAR(12) PRIMARY KEY,
    sale_date DATE,
    customer_name VARCHAR(50),
    gender VARCHAR(10),
    annual_income INT,
    dealer_name VARCHAR(100),
    company VARCHAR(50),
    model VARCHAR(50),
    engine VARCHAR(50),
    transmission VARCHAR(10),
    color VARCHAR(20),
    price INT,
    dealer_no VARCHAR(15),
    body_style VARCHAR(20),
    phone VARCHAR(20),
    dealer_region VARCHAR(50)
);

LOAD DATA LOCAL INFILE 'C:\\Users\\Anton\\Downloads\\car_sales_clean_for_mysql.csv'
INTO TABLE car_sales
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- Testing Table imported correctly

SELECT *
FROM car_sales
LIMIT 15;

SELECT COUNT(*)
FROM car_sales;





-- (1) Now that the table has been imported and I have verified that it is correct - I see some light data cleaning / feature engineering I can do. I'd like to use the sale_date column to make a 
-- sale_month and sale_year column. I'd also like to classify individuals into income tiers based off of their annual income, and classify cars into price tiers based off of their price.

-- (2) However - first I will make a copy of the table that I will perform these changes to, so that the original table remains unaffected and I can reaccess it is necessary.

CREATE TABLE car_sales_clean
AS SELECT *
FROM car_sales;

SELECT *
FROM car_sales_clean
LIMIT 15;

SELECT COUNT(*)
FROM car_sales_clean;

-- (3) The first column I will be starting with is the sale_date.

ALTER TABLE car_sales_clean
ADD COLUMN sale_month INT,
ADD COLUMN sale_year INT;

UPDATE car_sales_clean
SET
	sale_month = MONTH(sale_date),
    sale_year = YEAR(sale_date);
    
SELECT sale_date, sale_month, sale_year
FROM car_sales_clean
LIMIT 15;

-- I've decided that I'd like to also store the months by their names in addition to their number.

ALTER TABLE car_sales_clean
ADD COLUMN sale_month_name VARCHAR(20);

UPDATE car_sales_clean
SET
	sale_month_name = MONTHNAME(sale_date);

SELECT sale_date, sale_month, sale_month_name, sale_year
FROM car_sales_clean
ORDER BY RAND()
LIMIT 15;

-- (4) These columns appear to have been added correctly. Now I will make the Income Tier column.

ALTER TABLE car_sales_clean
ADD COLUMN income_tier VARCHAR(50);

-- First I'm going to use a CASE statement to see if my classification works.

SELECT annual_income,
CASE
	WHEN annual_income < 30000 THEN 'Lower Income'
    WHEN annual_income < 50000 THEN 'Lower Middle Income'
    WHEN annual_income < 90000 THEN 'Middle Income'
    WHEN annual_income < 150000 THEN 'Upper Middle Income'
    WHEN annual_income < 200000 THEN 'High Income'
    ELSE 'Very High Income'
END AS income_tier
FROM car_sales_clean
WHERE annual_income > 13500 AND annual_income < 90000
LIMIT 15;

-- This is very odd - it seems like there are barely any values in this column beneath $200,000. I had already suspected that this dataset was synthetic, but this definitely confirms it. In any case,
-- let's see what the 10 highest salaries in this dataset are.

SELECT annual_income, price
FROM car_sales_clean
ORDER BY annual_income DESC
LIMIT 10;

-- This all but confirms that this dataset cannot be real. The highest income individual in this list has an annual income of $11,200,000 and bought a car for $26,001. 
-- The other ten entries in this output show similar disparities.

-- (5) In this case, I'm going to drop that income bracket column, seeing as it would not tell me very much.

ALTER TABLE car_sales_clean
DROP COLUMN income_tier;

-- (6) I'm going to take a look at the price column and see if it's similarly too high in value to make a meaningful scale of.

SELECT price
FROM car_sales_clean
ORDER BY price DESC
LIMIT 15;

-- It looks like the maximum value is $85,800. I think I'll test out a case statement and see if I can get the counts of each 'bracket' I make.

SELECT price,
CASE
	WHEN price < 20000 THEN 'Budget'
    WHEN price < 35000 THEN 'Affordable'
    WHEN price < 50000 THEN 'Mid-Range'
    WHEN price < 75000 THEN 'Premium'
    ELSE 'Luxury'
END AS price_tier
FROM car_sales_clean
LIMIT 15;

-- Looks good.

SELECT price_tier, COUNT(*)
FROM (
	SELECT price,
	CASE
		WHEN price < 20000 THEN 'Budget'
		WHEN price < 35000 THEN 'Affordable'
		WHEN price < 50000 THEN 'Mid-Range'
		WHEN price < 75000 THEN 'Premium'
		ELSE 'Luxury'
	END AS price_tier
	FROM car_sales_clean
) AS price_tier_groups
GROUP BY price_tier;

-- This looks more like what I would have expected. There are significantly more cars which are in the 'affordable' or 'budget' price tier than there are in the 'luxury' tier. This will be worth
-- adding to the table.

ALTER TABLE car_sales_clean
ADD COLUMN price_tier VARCHAR(20);

UPDATE car_sales_clean
SET
	price_tier = CASE
		WHEN price < 20000 THEN 'Budget'
		WHEN price < 35000 THEN 'Affordable'
		WHEN price < 50000 THEN 'Mid-Range'
		WHEN price < 75000 THEN 'Premium'
		ELSE 'Luxury'
END;

SELECT price, price_tier
FROM car_sales_clean
ORDER BY RAND()
LIMIT 15;

-- Looks good! I'm going to take a look at the table once more and see what EDA I want to do with this.

SELECT *
FROM car_sales_clean
LIMIT 15;

-- (7) First, let's take a look at how many total sales there are per month for the year of 2022.

SELECT sale_month_name, COUNT(*)
FROM car_sales_clean
WHERE sale_year = '2022'
GROUP BY sale_month_name;

-- This is interesting. It seems like the three months with the highest sales are December, November, and September, in that order (from highest to lowest), with the month with the lowest sales
-- being January. Perhaps this spike at the end of the year is caused by it being the 'holiday season', or the anticipation of end of year bonuses. The drop after the new year might be either due to
-- lower money after splurging during the holidays or a new 'fiscal awareness' being a common goal for people to add to their New Year's Resolutions.

-- Let's see if it's the same for 2023.

SELECT sale_month_name, COUNT(*)
FROM car_sales_clean
WHERE sale_year = '2023'
GROUP BY sale_month_name;

-- The three months with the most car sales remain December, November, and September by a significant margin - but it looks like February now has slightly less car sales than January.
-- Let's quickly compare the total sales in each year.

SELECT sale_year, COUNT(*)
FROM car_sales_clean
GROUP BY sale_year;

-- The numbers are in the same scale, although 2023 has more sales overall. In 2022, this dataset includes entries for 10,645 cars sold, and 13,261 for 2023.

-- (8) Now let's take a look at the brands of the top 10 most expensive cars in this dataset.

SELECT company, price
FROM car_sales_clean
ORDER BY price DESC
LIMIT 10;

-- Once again, this dataset shows that it is synthetic indeed. Despite there being brands like Porsche included, six of the top 10 most expensive cars are Cadillacs, two are Toyota, one is Audi,
-- and one is Mercedes.

-- Let's see the total sales per company.

SELECT company, COUNT(*)
FROM car_sales_clean
GROUP BY company
ORDER BY COUNT(*) DESC;

-- The top 10 from highest to lowest are:
-- Chevrolet, Dodge, Ford, Volkswagen, Mercedes, Mitsubishi, Chrysler, Oldsmobile, Toyota, and Nissan.
-- Let's see if the total profits for each company are similar to this.

SELECT company, SUM(price) AS total_sales_dollars
FROM car_sales_clean
GROUP BY company
ORDER BY total_sales_dollars DESC;

-- Not too dissimilar! The top 10 from highest to lowest are:
-- Chevrolet, Ford, Dodge, Oldsmobile, Mercedes, Volkswagen, Mitsubishi, Toyota, Chrysler, and Lexus.
-- Let's see the average car price per company from this dataset.

SELECT company, ROUND(AVG(price), 2) AS avg_price
FROM car_sales_clean
GROUP BY company
ORDER BY avg_price DESC;

-- Agreeing with what we saw earlier, Cadillac seems to have the highest car price by average in this dataset, with an average price of $40,972.09. 
-- Interestingly, the car company with the most overall money received in sales - Chevrolet - is relatively low in the ranking of company by average car price, with an average car price of $26,198.61.

-- (9) Let's quickly take a look at the gender breakdown in total cars purchased, then average price of car purchased.

SELECT gender, COUNT(*)
FROM car_sales_clean
GROUP BY gender;

-- It seems that there are over 3 times as many male car buyers in this dataset than female car buyers.
-- The count of male car buyers in this dataset is 18,798. The count of female car buyers is 5,108.

SELECT gender, ROUND(AVG(price), 2) AS avg_price
FROM car_sales_clean
GROUP BY gender;

-- The average price of cars purchased only differs by a few hundred dollars with respect to gender.
-- For males, it is $28,0139.43. For females, it is $28,277.27.

-- (10) Finally, let's take a look at the count of cars by color, and the average price of cars based by color.

SELECT color, COUNT(*)
FROM car_sales_clean
GROUP BY color
ORDER BY COUNT(*) DESC;

-- There are only three colors listed in this dataset. Their respective counts are:
-- Pale White: 11,256; Black: 7,857; Red: 4,793.

SELECT color, ROUND(AVG(price), 2) AS avg_price
FROM car_sales_clean
GROUP BY color
ORDER BY avg_price DESC;

-- There seems to be extremely minimal variance in price based off of color.
-- Red: $28,736.32; Black: $28,564.80; Pale White: $27,483.89.










































