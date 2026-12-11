*------------------ 1. Import dữ liệu ------------------*
import excel "E:\dự báo\dữ liệu sau khi xử lý.xlsx", sheet("Demo") firstrow
* Import file Excel, lấy sheet Demo, dòng đầu là tên biến

*------------------ 2. Loại bỏ biến không cần thiết ------------------*
drop GiaDieuChinh ThayDoi E F KhoiLuongKhopLenh GiaTriKhopLenh GiaMoCua GiaCaoNhat GiaThapNhat
* Giữ lại chủ yếu biến Ngay và GiaDongCua

*------------------ 3. Xử lý biến ngày ------------------*
gen Ngay1 = daily(Ngay , "DMY")
* Chuyển biến ngày dạng chuỗi sang dạng ngày Stata (day-month-year)

format Ngay1 %td
* Định dạng hiển thị kiểu ngày

drop Ngay 
rename Ngay1 Ngay 
* Thay thế biến ngày cũ bằng biến ngày đã chuẩn hóa

*------------------ 4. Thiết lập chuỗi thời gian ------------------*
tsset Ngay
* Khai báo dữ liệu chuỗi thời gian theo biến Ngay

tsline GiaDongCua
* Vẽ đồ thị giá đóng cửa

*------------------ 5. Kiểm định tính dừng ------------------*
dfuller GiaDongCua , regress
* Kiểm định ADF cho chuỗi gốc

gen dgia = d.GiaDongCua
* Lấy sai phân bậc 1

dfuller d.GiaDongCua , regress
* Kiểm định ADF cho chuỗi sau sai phân

ac dgia
* Vẽ ACF của chuỗi sai phân

pac dgia
* Vẽ PACF của chuỗi sai phân

*------------------ 6. Ước lượng mô hình ARIMA ------------------*
arima GiaDongCua , arima(0,1,0)
* Mô hình ARIMA(0,1,0) tương đương random walk

estat ic 
* Xem AIC, BIC

// không chạy estat aroots vì mô hình AR(0) và MA(0)

*------------------ 7. Kiểm định phần dư ------------------*
predict erro , resid
* Lấy phần dư

dfuller erro, regress lags(1)
* Kiểm định tính dừng của phần dư

wntestq erro




*------------------ 8. Dự báo 30 ngày tiếp theo ------------------*
tsappend, add(30)
* Thêm 30 quan sát tương lai

predict fgia, y dynamic(td(31dec2025))
* Dự báo động từ 31/12/2025

label variable fgia "forecasted Gia"
* Đặt nhãn cho biến dự báo



tsline GiaDongCua fgia
* Vẽ giá thực tế và dự báo

tsline GiaDongCua future if Ngay >= td(01nov2025), ///
legend(label(1 "Thực tế") label(2 "Dự báo"))
* Vẽ riêng giai đoạn cuối để nhìn rõ dự báo

*------------------ 9. Tính sai số dự báo ------------------*
gen error = GiaDongCua - fgia
* Sai số

gen abs_error = abs(error)
summ abs_error
* MAE (trung bình sai số tuyệt đối)

gen sq_error = error^2
summ sq_error
* MSE

display sqrt(r(mean))
* RMSE

gen ape = abs(erro/GiaDongCua)*100
summ ape
* MAPE (% sai số tuyệt đối trung bình)

*------------------ 10. Tính R2 thủ công ------------------*

* Trung bình giá thực tế
summ GiaDongCua 
scalar mean_y = r(mean)

* Tổng bình phương sai số (SSE)
gen sse = erro^2
summ sse 
scalar SSE = r(sum)

* Tổng bình phương toàn phần (SST)
gen sst = (GiaDongCua - mean_y)^2
summ sst 
scalar SST = r(sum)

display 1 - (SSE/SST)
* Công thức tính R2
