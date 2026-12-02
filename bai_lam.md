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
| 1 | `docker compose -f junior/docker-compose.yml config` báo đường dẫn build `./app` trỏ vào `junior/app` không tồn tại | Compose tính đường dẫn theo vị trí tệp compose | Đổi thành `../app` | `docker compose --env-file junior/.env.example -f junior/docker-compose.yml config --quiet` |
| 2 | API không kết nối được PostgreSQL khi chạy, do dùng cổng 5433 và không cùng mạng với DB | Trong network Compose, PostgreSQL nghe ở cổng 5432; API thiếu network `data` | Dùng `DB_PORT=5432`, nối API vào `data`, đợi DB healthy | `docker compose -f junior/docker-compose.yml ps`, `curl http://localhost:8090/actuator/health` khi Docker sẵn sàng |
| 3 | Gateway không phục vụ được ở cổng 8090 | Nginx nghe cổng 80 trong container nhưng Compose chuyển vào 8080 | Chuyển `8090:80`, đợi API healthy | `curl http://localhost:8090/api/version` khi Docker sẵn sàng |

### Pipeline phát hành (release.yml): lỗi đã sửa

Sửa `ubuntu-lastest` thành `ubuntu-latest`; chạy test trong `app/`; trỏ Dockerfile đến `./app/Dockerfile`; cấp quyền `packages: write` cho `GITHUB_TOKEN`. Workflow phát hành khi push tag `deploy-*` hoặc chạy tay; image đích là `ghcr.io/<owner>/shoplite-api:<tag>`. Chưa kiểm chứng được trên GitHub Actions hoặc GHCR trong môi trường hiện tại.

### Nhật ký dùng AI

| # | Bạn hỏi AI điều gì | AI gợi ý gì | Bạn giữ / sửa / bỏ, vì sao |
|---|---|---|---|
| 1 | Cách sửa các tệp Git, Docker, Compose và CI theo đề? | Gộp nhánh bằng merge commit, revert commit tắt test, đồng bộ tên biến và cổng, bổ sung workflow. | Giữ sau khi đối chiếu từng yêu cầu; sửa `PG_*` ánh xạ sang `DB_*` và UID 1001; bỏ mọi giá trị cấu hình sai. |
| 2 | Nguyên nhân hệ thống `junior/` hỏng và cách phát hành GHCR? | Kiểm tra build context, cổng, network, thứ tự khởi động và quyền workflow. | Giữ các sửa lỗi được `docker compose config` xác nhận; chưa nhận là chạy được container vì Docker daemon không truy cập được. |
