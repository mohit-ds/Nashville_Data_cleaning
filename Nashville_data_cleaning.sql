--1.Cleaning Data in SQL

select * from nashville_housing_data 

--2. Standarize Date format--- which is in April 9, 2103 varchar(50) format to Date 2013-04-09

SELECT "SaleDate",
       TO_DATE(TRIM("SaleDate"), 'Month DD, YYYY')
FROM nashville_housing_data
LIMIT 5;


ALTER TABLE nashville_housing_data  
ALTER COLUMN "SaleDate" TYPE DATE
USING TO_DATE(TRIM("SaleDate"), 'Month DD, YYYY');

SELECT "SaleDate"  FROM nashville_housing_data


--3. Populate Property Address Data

SELECT *
FROM nashville_housing_data
--WHERE property_address IS NULL 
order by parcel_id 
-- so there are some similar parcel id's with different unique id's where one has address the other does'nt
--so we will use inner join to map the null address to its other similar parcel id that has an address


-- Using this query we get parcel_id which are similar have different unique id but 1 is null other has address
select a.parcel_id,a.property_address, b.parcel_id, b.property_address , Coalesce(a.property_address,b.property_address)
from nashville_housing_data a
join nashville_housing_data b on a.parcel_id=b.parcel_id
and a."UniqueID " <> b."UniqueID " 
where a.property_address is null

UPDATE nashville_housing_data a
SET property_address = COALESCE(a.property_address, b.property_address)
FROM nashville_housing_data b
WHERE a.parcel_id = b.parcel_id
  AND a."UniqueID " <> b."UniqueID "
  AND a.property_address IS NULL;


--4. Breaking Address into individual columns (City,State,address)

SELECT property_address 
FROM nashville_housing_data
--WHERE property_address IS NULL 

-- splits the address into 2 seperate outputs
SELECT 
substring(property_address FROM 1 FOR POSITION(',' IN property_address)-1) AS Address,
Trim(substring(property_address FROM POSITION(',' IN property_address)+1)) AS City
FROM nashville_housing_data 

--Adding Columns

ALTER TABLE nashville_housing_data 
ADD COLUMN property_split_address varchar(255);

ALTER TABLE nashville_housing_data 
ADD COLUMN property_split_city varchar(255);

-- updating values into new columns

UPDATE nashville_housing_data 
SET property_split_address=(substring(property_address FROM 1 FOR POSITION(',' IN property_address)-1))

UPDATE nashville_housing_data 
SET property_split_city=Trim(substring(property_address FROM POSITION(',' IN property_address)+1))

SELECT property_split_address,property_split_city FROM nashville_housing_data 

--Repeating the process for Owner Address

SELECT 
Trim(Split_Part(owner_address,',',1)) AS Address,
Trim(Split_Part(owner_address,',',2)) AS city,
Trim(Split_Part(owner_address,',',3)) AS State
FROM nashville_housing_data 


--Adding columns

ALTER TABLE nashville_housing_data 
ADD COLUMN owner_split_address varchar(255),
ADD COLUMN owner_split_city varchar(255),
ADD COLUMN owner_split_state varchar(255)

-- updating address,city,state values in new columns

UPDATE nashville_housing_data 
SET owner_split_address=Trim(Split_Part(owner_address,',',1)) 

UPDATE nashville_housing_data 
SET owner_split_city=Trim(Split_Part(owner_address,',',2))

UPDATE nashville_housing_data  
SET owner_split_state=Trim(Split_Part(owner_address,',',3))


SELECT owner_split_address,owner_split_city,owner_split_state,owner_address FROM nashville_housing_data
WHERE owner_address IS NOT NULL 

--5.Change Y and N to "Yes" and "No" in sold as vacant field


SELECT DISTINCT(sold_as_vacant),Count(sold_as_vacant) FROM nashville_housing_data nhd 
group BY sold_as_vacant ORDER BY 2


SELECT sold_as_vacant,
CASE WHEN sold_as_vacant = 'Y' THEN 'Yes'
     WHEN sold_as_vacant = 'N' THEN 'No'
     ELSE sold_as_vacant
END 
FROM nashville_housing_data nhd 


UPDATE nashville_housing_data 
SET sold_as_vacant=CASE WHEN sold_as_vacant = 'Y' THEN 'Yes'
     WHEN sold_as_vacant = 'N' THEN 'No'
     ELSE sold_as_vacant
END 


--6. Remove Duplicates

SELECT * FROM nashville_housing_data 

WITH duplicates AS (
    SELECT *,
    ROW_NUMBER() OVER(
        PARTITION BY 
            parcel_id,
            property_address,
            "SaleDate",
            "LegalReference"
        ORDER BY "UniqueID "
    ) AS row_num
    FROM nashville_housing_data
)
SELECT *
FROM duplicates
WHERE row_num > 1;

DELETE FROM nashville_housing_data
WHERE "UniqueID " IN (
    SELECT "UniqueID "
    FROM duplicates
    WHERE row_num > 1
);
WHERE row_num >1

--



