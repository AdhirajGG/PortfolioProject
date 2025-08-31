/*
Cleaning Data Queries
*/

Select * from NashvilleHousing order by ParcelID 

-- Standardize date formate
Select SaleDate2, Convert(Date,saledate)
from NashvilleHousing



Alter table NashvilleHousing
add SaleDate2 DATE;

update NashvilleHousing
Set SaleDate2=Convert(Date,saledate)

-- Populate Property Address Data
Select  PropertyAddress from NashvilleHousing
where PropertyAddress is null

Select a.ParcelID , a.PropertyAddress , b.ParcelID, b.PropertyAddress, ISnull(a.PropertyAddress,b.PropertyAddress)
From NashvilleHousing a
join NashvilleHousing b
on a.ParcelID=b.ParcelID
and a.[UniqueID ]<> b.[UniqueID ]
Where a.PropertyAddress is null

update a
set a.PropertyAddress =ISnull(a.PropertyAddress,b.PropertyAddress)
From NashvilleHousing a
join NashvilleHousing b
on a.ParcelID=b.ParcelID
and a.[UniqueID ]<> b.[UniqueID ]
Where a.PropertyAddress is null

-- Breaking out Address into individual Columns (Address , city , state)
select PropertyAddress from NashvilleHousing

------------------------------------(TO WHERE)-------------------------------------------------
/* SUBSTRING(ColumnName, Starting,CHARINDEX('Searching the letter or word',InWhichColumn)-1) 
    SUBSTRING(expression, start, length)

    CHARINDEX(substring, expression, [start_location]) start_location (optional) → where to start searching
    SELECT CHARINDEX(',', '123 Main St, Nashville') AS CommaPosition;
-- Returns 12

*/
select SUBSTRING(PropertyAddress, 1,CHARINDEX(',',PropertyAddress)-1) as Address,
SUBSTRING(PropertyAddress,CHARINDEX(',',PropertyAddress)+1,Len(PropertyAddress)) as City
from NashvilleHousing

Alter table NashvilleHousing
add  PropertySplitAddress Nvarchar(255);

update NashvilleHousing
Set PropertySplitAddress=SUBSTRING(PropertyAddress, 1,CHARINDEX(',',PropertyAddress)-1)

Alter table NashvilleHousing
add  PropertySplitCity Nvarchar(255);

update NashvilleHousing
Set PropertySplitCity=SUBSTRING(PropertyAddress,CHARINDEX(',',PropertyAddress)+1,Len(PropertyAddress))

Select PropertySplitAddress , PropertySplitCity
from NashvilleHousing
/*
Getting orignal data in propertaddress from orignal file
UPDATE nh
SET nh.PropertyAddress = sh.PropertyAddress
FROM NashvilleHousing nh
JOIN dbo.Sheet sh
  ON nh.UniqueID = sh.UniqueID
*/;

/* 
	PARSENAME('string', part_number)
SELECT PARSENAME('Server.Database.Schema.Table', 1) AS TableName,   -- Table
       PARSENAME('Server.Database.Schema.Table', 2) AS SchemaName,  -- Schema
       PARSENAME('Server.Database.Schema.Table', 3) AS DatabaseName,-- Database
       PARSENAME('Server.Database.Schema.Table', 4) AS ServerName;  -- Server

*/

Select PARSENAME(REPLACE(owneraddress,',','.'),3),
PARSENAME(REPLACE(owneraddress,',','.'),2),
PARSENAME(REPLACE(owneraddress,',','.'),1)
from NashvilleHousing

Alter table NashvilleHousing
add  OwnerSplitAddress Nvarchar(255),
    OwnerSplitCity Nvarchar(255),
    OwnerSplitState Nvarchar(255);

update NashvilleHousing
Set OwnerSplitAddress=PARSENAME(REPLACE(owneraddress,',','.'),3)


update NashvilleHousing
Set OwnerSplitCity=PARSENAME(REPLACE(owneraddress,',','.'),2)


update NashvilleHousing
Set OwnerSplitState=PARSENAME(REPLACE(owneraddress,',','.'),1)

-- change Y and N to Yes and No in "Sold as vacant" field

Select distinct(SoldAsVacant), count(SoldAsVacant)
From NashvilleHousing
Group by SoldAsVacant
order by 2

Select SoldAsVacant,
CASE when SoldAsVacant = 'Y' Then 'Yes'
     when SoldAsVacant = 'N' Then 'No'
     Else SoldAsVacant
     END
from NashvilleHousing

Update NashvilleHousing
Set SoldAsVacant =CASE when SoldAsVacant = 'Y' Then 'Yes'
     when SoldAsVacant = 'N' Then 'No'
     Else SoldAsVacant
     END

--Remove Duplicates

WITH RowNumCTC AS(
Select * ,ROW_NUMBER() OVER(
    PARTITION BY ParcelId,
                 PropertyAddress,
                 SalePrice,
                 SaleDate,
                 LegalReference
                 ORDER BY uniqueID
) row_num
    From NashvilleHousing
    --order by ParcelID
)

Select * 
FROM RowNumCTC
Where row_num = 1
order by PropertyAddress

-- DELETE UNUSED COLUMNS

Alter Table NashvilleHousing
Drop Column ownerAddress , PropertyAddress, saledate

SELECT * FROM NashvilleHousing