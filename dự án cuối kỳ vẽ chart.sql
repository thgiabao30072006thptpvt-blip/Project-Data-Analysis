--Tổng doanh thu, Tổng sản phẩm bán ra
SELECT
               sum(cogs) as sum_cogs
FROM [dữ liệu final test vẽ chart]

SELECT
               sum(Quantity) as sum_cogs
FROM [dữ liệu final test vẽ chart]

--+Giá trị đơn hàng trung bình (Average Order Value)
--AOV = Tổng doanh thu / Tổng số hóa đơn
SELECT
               sum(cogs)/ COUNT(Invoice_ID) as AOV
FROM [dữ liệu final test vẽ chart]

--Tổng doanh thu các chi nhánh.Tìm chi nhánh nào có doanh thu lớn nhất và thấp nhất
with cte as 
(
               SELECT Branch,
                              sum(cogs) as sum_cogs_branch
               FROM [dữ liệu final test vẽ chart]
               GROUP By Branch
)
Select*
From cte 
WHERE sum_cogs_branch = (
               SELECT max(sum_cogs_branch) as max_cogs_branch
               FROM cte
) Or sum_cogs_branch = (
               SELECT min(sum_cogs_branch) as min_cogs_branch
               FROM cte
)

--Tổng số lượng sản phẩm bán theo chi nhánh
SELECT Branch, 
               Sum(Quantity) as So_luong_ban
FROM [dữ liệu final test vẽ chart]
GROUP By Branch

--Số lượng bán trung bình của các chi nhánh
with cte as (
               SELECT Branch, 
                              Sum(Quantity) as So_luong_ban
               FROM [dữ liệu final test vẽ chart]
               GROUP By Branch
)

SELECT AVG(So_luong_ban) as So_luong_ban_trung_binh
FROM cte    


--Tổng doanh thu các thành phố.Tìm thành phố nào có doanh thu lớn nhất và thấp nhất
with cte as 
(
               SELECT City,
                              sum(cogs) as sum_cogs_city
               FROM [dữ liệu final test vẽ chart]
               GROUP By City
)
Select*
From cte 
WHERE sum_cogs_city = (
               SELECT max(sum_cogs_city) as max_cogs_city
               FROM cte
) Or sum_cogs_city = (
               SELECT min(sum_cogs_city) as min_cogs_city
               FROM cte
)


--Product_Line nào bán nhiều nhất nào bán ít nhất
Select Product_line,
               SUM(Cogs) as sum_cogs,
               ROUND(SUM(Cogs)*100/SUM(SUM(Cogs)) OVER(),2) as _Ty_le_Phan_tram,
               RANK() OVER(Order BY SUM(Cogs)) as _rank
FROM [dữ liệu final test vẽ chart]
Group BY Product_line


--Product line nào đc bán nhiều và thấp nhất

Select Product_line,
               SUM(Quantity) as sum_cogs,
               ROW_NUMBER() OVER(Order BY SUM(Quantity)) as xep_hang
FROM [dữ liệu final test vẽ chart]
Group BY Product_line

--Khách hàng ưu tiên thanh toán qua cái nào nhiều nhất
SELECT  Payment,
               COUNT(*) _so_luong_thanh_toan
FROM [dữ liệu final test vẽ chart]
GROUP BY Payment


--Loại khách hàng nào chi tiền nhiều hơn member hay là normal
with cte as (
SELECT Customer_type,         
               SUM(cogs) as sum_cogs_customertype
FROM  [dữ liệu final test vẽ chart]
GROUP BY Customer_type
)
SELECT *,
ROUND(sum_cogs_customertype * 100 / SUM(sum_cogs_customertype) OVER(),2)  as _Phantram
FROM cte


--Nếu không có WINDOW FUNCTION thì ko thể tính thêm SUM(sum_cogs_customertype)
--Giới tính nào mua nhiều 

with cte as (
SELECT Gender,         
               SUM(cogs) as sum_cogs_gender
FROM  [dữ liệu final test vẽ chart]
GROUP BY Gender
)
SELECT *,
ROUND(sum_cogs_gender * 100 / SUM(sum_cogs_gender) OVER(),2)  as _Phantram
FROM cte


--+Doanh thu theo giờ trong ngày (giờ nào bán chạy nhất)

SELECT DATEPART(Hour,[Time]) as time_hour,
               sum(cogs) as sum_cogs_hour,
               LAG(sum(cogs)) OVER(ORDER BY DATEPART(Hour,[Time])) as previous_hour_revenue
FROM [dữ liệu final test vẽ chart]
GROUP BY DATEPART(Hour,[Time])

--Số đơn hàng theo giờ trong ngày (Khác với doanh thu theo giờ vì có thể giờ 
--đó bán nhiều đơn nhưng giá trị thấp).
SELECT DATEPART(Hour,[Time]) as time_hour,
               count(*) as sum_cogs_hour,
               LAG(count(*)) OVER(ORDER BY DATEPART(Hour,[Time])) as previous_hour_revenue
FROM [dữ liệu final test vẽ chart]
GROUP BY DATEPART(Hour,[Time])

--Doanh thu theo ngày trong tuần
SELECT DATENAME(WEEKDAY,DATE) as _day,
               Sum(cogs) as sum_cogs_day
FROM [dữ liệu final test vẽ chart]
GROUP BY DATENAME(WEEKDAY,DATE)
ORDER BY _day

--Doanh thu theo từng tháng
Select DATENAME(MONTH,DATE) as _MONTH,
               SUM(cogs) as sum_cogs_month,
               LAG(SUM(cogs)) OVER(Order BY MONTH([Date])) Previous_MONTH_Revenue
FROM [dữ liệu final test vẽ chart] 
GROUP BY DATENAME(MONTH,DATE),MONTH([Date])

--Số lượng đơn hàng theo từng tháng
Select DATENAME(MONTH,DATE) as _MONTH,
               Count(*) as count_cogs_month,
               LAG(Count(*)) OVER(Order BY MONTH([Date])) as Previous_MONTH_Invoice
FROM [dữ liệu final test vẽ chart] 
GROUP BY DATENAME(MONTH,DATE),MONTH([Date])

--Không có Month([Date]) thì nó sẽ trả về theo chữ cái là Februraru->Jan->Mar
--Có Month([Date]) nó mới sắp xếp theo thứ tự

--doanh số giữa các ngày
with cte as (
    Select CONVERT(date, Date) as _date,
           Sum(cogs) as sum_cogs_day
    FROM [dữ liệu final test vẽ chart]
    Group By CONVERT(date, Date)
)
SELECT *,
       LAG(sum_cogs_day) OVER(Order BY _date) as previous_sum_cogs_day
FROM cte



--Số lượng đơn hàng giữa các ngày
with cte as (
    Select CONVERT(date, Date) as _date,
           Count(*) as count_cogs_day
    FROM [dữ liệu final test vẽ chart]
    Group By CONVERT(date, Date)
)
SELECT *,
       LAG(count_cogs_day) OVER(Order BY _date) as _count_cogs_day_before
FROM cte

--Doanh thu theo giới tính và loại khách hàng 
SELECT Customer_type,Gender,
               sum(cogs) as _sum_Customertype_Gender
FROM [dữ liệu final test vẽ chart]
GROUP BY Customer_type,Gender

--+Product line yêu thích của nam và nữ (nam mua nào nhiều nhất nữ mua nào nhiều nhất)
with cte as (
SELECT  Product_line,Gender,
               SUM(cogs) as gender_sum_productline,
               RANK() OVER(Partition By Gender ORDER BY SUM(cogs) DESC) as Ranking
FROM [dữ liệu final test vẽ chart]
GROUP BY Product_line,Gender
)
SELECT*
FROM cte 
WHERE Ranking = 1 