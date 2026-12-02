# Bài làm DevOps – ShopLite

Họ tên:Phạm Ngọc Linh
Mã sinh viên:PTIT_HN_082
Lớp:HNK24CNTT4
Repository:https://github.com/embedangyeunhathemattroi/HN-KS24-CNTT4_DevOps_DanhGiaNangLuc_De03

## Pha 1 (không dùng AI) – tự đánh dấu phần đã push trước mốc 1

- [ ] 4.1.1 Git  - [ ] 4.1.2 Nginx  - [ ] 4.1.3 PostgreSQL
- [ ] 4.2.1 Dockerfile  - [ ] 4.2.2 docker-compose  - [ ] 4.2.3 CI

Các ô pha 1 chưa được xác nhận vì chưa có bằng chứng push trước mốc 1. Phần hoàn thiện với AI được ghi ở pha 2.

## Pha 2 (được dùng AI)

### Báo cáo sự cố hệ thống junior/

| # | Hiện tượng (lỗi gì, xem ở đâu) | Nguyên nhân | Cách sửa | Kiểm chứng bằng lệnh nào |
|---|---|---|---|---|
| 1 | `docker compose -f junior/docker-compose.yml up -d --build` sẽ không tìm thấy đường dẫn build `junior/app` | Compose tính `./app` theo vị trí tệp compose | Đổi thành `../app` | `docker compose --env-file junior/.env.example -f junior/docker-compose.yml config` để kiểm tra build context; chạy `up -d --build` khi Docker sẵn sàng |
| 2 | API không kết nối được PostgreSQL khi chạy, do dùng cổng 5433 và không cùng mạng với DB | Trong network Compose, PostgreSQL nghe ở cổng 5432; API thiếu network `data` | Dùng `DB_PORT=5432`, nối API vào `data`, đợi DB healthy | `docker compose -f junior/docker-compose.yml ps`, `curl http://localhost:8090/actuator/health` khi Docker sẵn sàng |
| 3 | Gateway không phục vụ được ở cổng 8090 | Nginx nghe cổng 80 trong container nhưng Compose chuyển vào 8080 | Chuyển `8090:80`, đợi API healthy | `curl http://localhost:8090/api/version` khi Docker sẵn sàng |
| 4 | Chạy thiếu `junior/.env` làm Compose không có mật khẩu DB | Biến `DB_PASSWORD` chưa được khai báo | Dùng `${DB_PASSWORD:?Set DB_PASSWORD in junior/.env}` và giữ `junior/.env.example` làm mẫu | `cp junior/.env.example junior/.env` rồi `docker compose -f junior/docker-compose.yml config --quiet` |

### Pipeline phát hành (release.yml): lỗi đã sửa

| Hiện tượng | Nguyên nhân | Cách sửa | Kiểm chứng |
|---|---|---|---|
| Job không khởi động | `runs-on: ubuntu-lastest` sai tên runner | Đổi thành `ubuntu-latest` | Mở tab Actions khi push tag `deploy-*` |
| Test và build image thất bại | Gradle wrapper nằm trong `app/`; Dockerfile nằm ở `app/Dockerfile` | Chạy test với `working-directory: app`; đặt `file: ./app/Dockerfile` | Xem bước Test và Build and push trên Actions |
| GHCR từ chối push | Workflow thiếu quyền ghi packages | Thêm `permissions: packages: write` | Xem bước Login GHCR và Build and push trên Actions |
| Image thiếu `latest` và `/api/version` là `dev` | Chưa truyền tag vào image | Đẩy hai tag; truyền `APP_VERSION` vào Docker build và image runtime | `docker run -e SPRING_PROFILES_ACTIVE=local -p 8080:8080 ghcr.io/<tk>/shoplite-api:deploy-1`; `curl http://localhost:8080/api/version` |

Image đích là `ghcr.io/<tài khoản chữ thường>/shoplite-api:<tag>`. Cần đổi package sang Public trên GitHub sau lần phát hành đầu. Chưa kiểm chứng được Actions, GHCR hay container thực chạy trong môi trường hiện tại.

### Nhật ký dùng AI

| # | Bạn hỏi AI điều gì | AI gợi ý gì | Bạn giữ / sửa / bỏ, vì sao |
|---|---|---|---|
| 1 | Cách sửa các tệp Git, Docker, Compose và CI theo đề? | Gộp nhánh bằng merge commit, revert commit tắt test, đồng bộ tên biến và cổng, bổ sung workflow. | Giữ sau khi đối chiếu từng yêu cầu; sửa `PG_*` ánh xạ sang `DB_*` và UID 1001; bỏ mọi giá trị cấu hình sai. |
| 2 | Nguyên nhân hệ thống `junior/` hỏng và cách phát hành GHCR? | Kiểm tra build context, cổng, network, thứ tự khởi động và quyền workflow. | Giữ các sửa lỗi được `docker compose config` xác nhận; chưa nhận là chạy được container vì Docker daemon không truy cập được. |
| 3 | Có thể đạt các tiêu chí Junior+ nào? | Thêm restart cho mọi dịch vụ, giới hạn 512 MB cho API, đẩy `latest` sau test, truyền tên tag vào `APP_VERSION`. | Giữ vì đúng tiêu chí và có thể kiểm tra bằng Compose config, Actions và `/api/version`; việc package Public cần thao tác trên GitHub. |
