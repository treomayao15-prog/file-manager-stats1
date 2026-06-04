# File Manager Stats

App Flutter quản lý file + thống kê dung lượng.

## Build APK bằng GitHub Actions

1. Upload toàn bộ nội dung thư mục này lên GitHub, không upload mỗi file ZIP.
2. Vào tab Actions.
3. Chọn `Build APK`.
4. Bấm `Run workflow`.
5. Build xong, tải artifact `file-manager-stats-apk`.

## Build APK bằng Codemagic

1. Kết nối repo GitHub với Codemagic.
2. Codemagic sẽ đọc file `codemagic.yaml`.
3. Chạy workflow `Android APK`.
4. Tải file `app-release.apk` trong Artifacts.
