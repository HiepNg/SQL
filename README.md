# Project 4:SQL
Truy vấn và tối ưu câu truy vấn cho database bằng Postgresql
## Create table follow schema and populate data
Tạo 2 bảng orders và order_item
##  Optimization techniques
### 1.Total revenue per month
![alt text](image/image.png)
![alt text](image/image-1.png)
![alt text](image/image-16.png)
### 2.Orders filtered by seller and date
![alt text](image/image-2.png)
![alt text](image/image-3.png)
![alt text](image/image-17.png)
### 3.Filter data in order_item by product_id
![alt text](image/image-4.png)
![alt text](image/image-5.png)
![alt text](image/image-18.png)
### 4.Find order with highest total_amount
![alt text](image/image-6.png)
![alt text](image/image-7.png)
![alt text](image/image-19.png)
### 5.List products with highest quantity sold
![alt text](image/image-8.png)
![alt text](image/image-9.png)
![alt text](image/image-20.png)
### 6.Orders by Seller in October
![alt text](image/image-10.png)
![alt text](image/image-11.png)
![alt text](image/image-21.png)
### 7.Revenue per Product per Month
![alt text](image/image-12.png)
![alt text](image/image-13.png)
![alt text](image/image-22.png)
### 8.Products Sold per Seller
![alt text](image/image-14.png)
![alt text](image/image-15.png)
![alt text](image/image-23.png)

### Nhìn chung tốc độ truy vấn khi có thêm index và partition không nhanh hơn đáng kể so với scan toàn bộ,

## Making dynamic report (using function, procedure)
### Monthly Revenue Report
Mục tiêu: báo cáo doanh thu và tổng số đơn hàng được đặt hàng tháng
### Daily Revenue Report
Mục tiêu: báo cáo doanh thu và tổng số đơn hàng được đặt hàng tháng theo sản phẩm
### Top Products per Brand
Mục tiêu: xác định các sản phẩm bán chạy của mỗi thương hiệu dựa trên số lượng bán ra
### Seller Performance Report
Mục tiêu: so sánh người bán dựa trên tổng doanh thu và số lượng hàng bán ra
### Orders Status Summary
Mục tiêu: đếm số lượng đơn hàng thông qua trạng thái

## Cấu trúc thư mục
![alt text](image/image-24.png)

