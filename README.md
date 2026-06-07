# Vietnam Travel Guide

Ứng dụng Flutter + Firebase phục vụ đồ án hướng dẫn du lịch Việt Nam.

Repo GitHub: `tanhung-05/travel-app-nhom7`

Firebase project ID:

```text
travel-app-nhom7
```

## 1. Thành viên

- Dev chính: Hưng
- Dev hỗ trợ 1: Nam
- Dev hỗ trợ 2: Toàn

Hiện tại Hùng là người giữ luồng kiến trúc chính, review code, merge Pull Request và chốt các thay đổi liên quan Firebase/service/rules. Nam và Toàn ưu tiên nhận từng nhóm chức năng riêng để ít đụng file nhau.

## 2. Công nghệ sử dụng

- Flutter / Dart
- Firebase Core
- Firebase Authentication
- Cloud Firestore
- Firebase Storage dependency vẫn còn trong project
- SQLite local qua `sqflite`
- GPS/location qua `geolocator`
- Android là nền tảng ưu tiên hiện tại

## 3. Tình trạng hiện tại

Project đã có khung sườn chức năng cơ bản:

- Auth thật bằng Firebase Authentication.
- Đăng nhập bằng email hoặc số điện thoại + mật khẩu.
- Đăng ký tạo Firebase Auth user và Firestore profile.
- Đăng ký hiện xác minh số điện thoại bằng OTP, sau đó quay lại đăng nhập.
- Đọc `role/status` từ Firestore `users/{uid}` để điều hướng user/staff/admin.
- Chặn tài khoản `locked` hoặc `banned`.
- User main shell có Home, Search, Favorites, Itinerary, Profile.
- Destinations đã đọc/ghi Firestore ở mức cơ bản.
- Category đọc Firestore, có fallback nếu dữ liệu rỗng.
- Search đọc Firestore và lưu search history SQLite.
- Favorites, Itinerary, Review, Report, Notification đã có service và UI cơ bản.
- Admin có Dashboard, quản lý user, quản lý địa danh, review/report moderation.
- Profile đọc realtime theo user đăng nhập.

Một số phần vẫn cần tiếp tục kiểm thử và hoàn thiện:

- Firestore Security Rules cần chốt lại sau khi schema ổn định.
- Phone Auth cần cấu hình đúng Phone provider, SMS region policy, SHA-1/SHA-256 hoặc test number trong Firebase Console.
- Storage upload ảnh có thể chưa dùng được nếu Firebase Storage bucket/billing chưa sẵn sàng. Tạm thời app ưu tiên `imageUrl`.
- Check-in chưa phải module riêng; hiện `checkInCount` đang được dùng gần với số itinerary.
- Một số text/cảnh báo deprecated còn tồn tại nhưng không làm fail build.

## 4. Cấu trúc thư mục chính

```text
lib/constants       Màu sắc, route, asset, text style
lib/models          Model dữ liệu
lib/data            Mock data còn giữ để tham chiếu/fallback
lib/services        Service Firebase/SQLite/business logic
lib/widgets         Widget dùng chung
lib/screens         Màn hình Auth/User/Staff/Admin
lib/firebase_options.dart
android/app/google-services.json
```

## 5. Cài đặt và chạy project

Clone repo:

```bash
git clone https://github.com/tanhung-05/travel-app-nhom7.git
cd travel-app-nhom7
```

Cài package:

```bash
flutter pub get
```

Kiểm tra thiết bị:

```bash
flutter devices
```

Chạy app:

```bash
flutter run -d <device_id>
```

Build APK debug:

```bash
flutter build apk --debug
```

Chạy analyzer:

```bash
flutter analyze
```

Nếu máy Windows bị đầy ổ C hoặc Gradle cache làm chậm, có thể dùng cache ở ổ E:

```powershell
$env:GRADLE_USER_HOME='E:\gradle-cache'
flutter build apk --debug
```

## 6. Firebase

Firebase đã được cấu hình bằng FlutterFire CLI:

```bash
flutterfire configure --project=travel-app-nhom7 --platforms=android
```

Các file quan trọng:

- `lib/firebase_options.dart`
- `android/app/google-services.json`
- `firebase.json`

Không tự ý sửa/xóa các file Firebase config nếu chưa thống nhất với dev chính.

## 7. Collection Firestore đang dùng

Các collection chính:

- `users`
- `destinations`
- `categories`
- `reviews`
- `reports`
- `favorites`
- `itineraries`
- `notifications`

Field quan trọng của `users/{uid}`:

```text
uid
id
fullName
email
phone
avatarUrl
bio
role              user | staff | admin
status            active | locked | banned
emailVerified
phoneVerified
authProviders
reviewCount
checkInCount
likeCount
createdAt
updatedAt
lastLoginAt
```

Field quan trọng của `destinations/{id}`:

```text
name
location
province
region
category
imageUrl
rating
reviewCount
description
distance
transport
duration
estimatedCost
galleryImages
latitude
longitude
status            published | hidden | deleted
tags
createdAt
updatedAt
```

## 8. Quy tắc làm việc GitHub

Tất cả thành viên cần làm theo quy tắc này để tránh mất code:

- Không code trực tiếp trên `main`.
- Luôn `git pull origin main` trước khi tạo branch mới.
- Mỗi task tạo một branch riêng.
- Một branch chỉ làm một nhóm việc nhỏ.
- Không sửa file ngoài phạm vi được giao nếu không cần.
- Không tự merge Pull Request khi chưa được dev chính review.
- Không commit `build/`, `.dart_tool/`, APK, cache, keystore, file signing.
- Không sửa Firebase config/rules/service/model nếu chưa hỏi dev chính.

Quy trình làm việc:

```bash
git checkout main
git pull origin main
git checkout -b ten-branch
flutter pub get
```

Sau khi làm xong:

```bash
dart format <file_da_sua>
flutter analyze
flutter build apk --debug
git status
git add <file_da_sua>
git commit -m "type: noi dung ngan gon"
git push -u origin ten-branch
```

Sau đó tạo Pull Request trên GitHub.

Ví dụ branch:

```text
qa/nam-user-review-flow
qa/toan-admin-destination-flow
fix/nam-profile-empty-state
fix/toan-admin-report-badge
docs/team-handoff-update
```

Ví dụ commit:

```text
docs: update team handoff
test: add user flow qa notes
fix: improve favorites empty state
fix: update admin report status badge
```

## 9. Phân việc hiện tại

Chi tiết phân việc nằm trong `TEAM_HANDOFF.md`.

Tóm tắt:

- Hùng: dev chính, giữ service/model/rules, review PR, xử lý lỗi lõi.
- Nam: nhóm User flow gồm Search, Favorites, Profile, Review, Notification user-side.
- Toàn: nhóm Admin/Staff flow gồm Dashboard, Destination management, User management, Report/Review moderation.

Nam và Toàn nên test trước, ghi chú lỗi rõ ràng, rồi mới nhận task code nhỏ để giảm xung đột.

## 10. Ghi chú build hiện tại

`flutter analyze` có thể còn một số `info` như deprecated `withOpacity` hoặc Radio API. Đây chưa phải lỗi build.

APK debug sau build nằm ở:

```text
build/app/outputs/flutter-apk/app-debug.apk
```

Không commit file APK này lên GitHub.
