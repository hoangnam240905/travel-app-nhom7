# Vietnam Travel Guide - Bàn giao team & kế hoạch dev tiếp theo

**Project:** Vietnam Travel Guide  
**Firebase project:** `travel-app-nhom7`  
**Dev chính:** Tấn Hùng  
**Mục tiêu tài liệu:** Chốt lại tình trạng project, phân việc mới cho Hùng - Nam - Toàn, hướng dẫn làm việc bằng Git branch/PR/merge để 2 bạn còn lại có thể dev thật nhưng ít xung đột code.

---

## 1. Tình trạng project hiện tại

Project hiện đã có nền tảng khá đầy đủ cho một app Flutter + Firebase:

- Firebase đã cấu hình bằng FlutterFire CLI.
- `main.dart` đã gọi `Firebase.initializeApp`.
- App ưu tiên chạy Android.
- Đã có UI cho User/Admin/Staff.
- Mock data trong `lib/data/` vẫn giữ lại để tham khảo/fallback, chưa xóa vội.
- Các module cơ bản đã hoạt động ở mức demo:
  - Auth + phân quyền.
  - User Home/Search/Favorites/Itinerary/Profile.
  - Destination Firestore.
  - Review/Report/Moderation.
  - Notification.
  - Admin Dashboard.
  - Admin User Management.
  - GPS Nearby.
  - SQLite local history/cache.

### 1.1. Auth và phân quyền

Hiện tại app đã có:

- Đăng nhập Firebase Auth thật.
- Đăng nhập bằng **email hoặc số điện thoại + mật khẩu**.
- Số điện thoại được chuẩn hóa:
  - `039...`
  - `8439...`
  - `+8439...`
  đều đưa về dạng ưu tiên `+84...`.
- Sau login đọc Firestore `users/{uid}` để lấy `role/status`.
- Điều hướng theo role:
  - `admin` -> Admin Dashboard
  - `staff` -> Staff Home
  - `user` -> Main Shell
- Chặn tài khoản `locked` hoặc `banned`.
- Đăng ký tạo Auth user + Firestore profile.
- Đăng ký hiện yêu cầu xác minh số điện thoại bằng OTP.
- OTP thành công thì tài khoản quay về login.
- Email reset password đã gửi được, thường rơi vào Spam.
- Email verification route vẫn giữ trong app, nhưng không còn là bước bắt buộc trong đăng ký.

### 1.2. Lưu ý cấu hình Firebase Auth

Trên Firebase Console cần có:

- Authentication > Sign-in method:
  - Email/Password: Enabled.
  - Phone: Enabled.
- Phone test number:
  - `+84392410917`
  - OTP: `123456`
- Nếu dùng SMS thật:
  - SMS region policy phải cho phép Việt Nam.
- Nếu demo bằng test number:
  - nhập đúng `+84392410917`
  - không nhập `0392410917`
  - không nhập `84392410917`

### 1.3. Destinations

Đã có:

- `DestinationModel` hỗ trợ Firestore.
- `DestinationService` dùng collection `destinations`.
- User chỉ thấy `status = published`.
- Admin/Staff có thể quản lý địa danh.
- Có thêm/sửa/ẩn/bỏ ẩn/xóa mềm ở mức cơ bản.
- `hidden/deleted` không hiện phía user.
- Ảnh địa danh dùng `imageUrl`.
- `AppImage` có placeholder/error fallback để tránh crash khi ảnh rỗng/sai link.

### 1.4. Search/Favorites/Itinerary/Profile/Notification

Đã có:

- Search đọc `published destinations`.
- Tìm theo `name`, `province`, `region`, `category`, `tags`.
- Filter vùng miền gồm Bắc/Trung/Nam.
- Search history dùng SQLite.
- Favorite/unfavorite đọc ghi Firestore thật.
- Itinerary có tạo/list/detail/add destination/remove destination/delete itinerary.
- Notification đọc theo `receiverId`, có mark read/mark all read.
- Profile đọc realtime theo current user.
- Edit Profile cập nhật `fullName`, `phone`, `bio`, `avatarUrl`.

### 1.5. Review/Report/Moderation

Đã có:

- Review đọc/ghi Firestore.
- User đã review một destination thì không tạo review trùng.
- Rating 1-2 sao bắt nhập comment.
- Có like/dislike review.
- User không report review của chính mình.
- Report có trạng thái `pending/resolved/dismissed`.
- Admin/Staff xử lý report/review.
- Review hidden có badge.
- Review hidden không reply/ẩn lặp.
- Admin/staff reply review một lần ở field hiện tại.

### 1.6. Admin/Staff

Đã có:

- Dashboard thống kê cơ bản từ Firestore.
- Card dashboard bấm sang trang tương ứng.
- Admin User Management:
  - list user
  - khóa/mở khóa
  - đổi role
  - chặn admin tự khóa/tự hạ quyền
  - tạo staff dựa trên UID Auth có sẵn
- Admin Destination Management:
  - list/add/edit/hide/unhide/soft delete
- Admin Report/Review:
  - xử lý report/review ở mức cơ bản

---

## 2. Nguyên tắc chi phí và công nghệ

Hiện tại chưa nên dùng phần tốn phí hoặc cần billing.

### 2.1. Chưa dùng Firebase Storage

Không triển khai upload ảnh thật qua Firebase Storage trong giai đoạn này.

Thay thế:

- Admin nhập `imageUrl`.
- App dùng `AppImage` để hiển thị ảnh.
- Ảnh lỗi/rỗng thì hiện placeholder.

### 2.2. Chưa dùng Google Maps API trả phí

Không tích hợp Google Maps SDK/API yêu cầu API key/billing.

Có thể làm miễn phí:

- GPS hiện tại bằng `geolocator`.
- Tính khoảng cách bằng latitude/longitude.
- Nếu cần mở bản đồ thì dùng external link/app bản đồ qua `url_launcher`, không gọi Google Maps API key.
- Nếu chưa chắc thì để sau, không ảnh hưởng demo chính.

### 2.3. Có thể làm ngay bằng Firestore miễn phí

Các module có thể làm ngay, không cần dịch vụ trả phí:

- Thread comment/reply cho review.
- Check-in bằng GPS + Firestore.
- Nearby services bằng Firestore + `imageUrl`.
- Dashboard nâng cao.
- Staff Home hoàn chỉnh.
- Recent destinations bằng SQLite.
- Firestore Security Rules.

---

## 3. Collection Firestore đang dùng và đề xuất bổ sung

### 3.1. Collection đang dùng

Không đổi tên nếu chưa thống nhất:

```text
users
destinations
categories
reviews
reports
favorites
itineraries
notifications
bannedWords
```

### 3.2. Field quan trọng trong `users/{uid}`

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
authProviders     ['password'], ['password', 'phone'], ...
reviewCount
checkInCount
likeCount
createdAt
updatedAt
lastLoginAt
```

### 3.3. Field quan trọng trong `destinations/{id}`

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

### 3.4. Collection đề xuất cho Thread Comment

Dùng subcollection dưới review:

```text
reviews/{reviewId}/replies/{replyId}
```

Field:

```text
id
reviewId
destinationId
parentReplyId       null nếu là reply cấp 1
userId
userName
userAvatarUrl
userRole            user | staff | admin
content
status              visible | hidden | deleted
likeCount
reportCount
createdAt
updatedAt
```

Giai đoạn đầu chỉ cần làm **reply một cấp** dưới review. Chưa cần comment lồng vô hạn.

### 3.5. Collection đề xuất cho Check-in

```text
checkIns/{checkInId}
```

`checkInId` nên dùng dạng:

```text
userId_destinationId_yyyyMMdd
```

Field:

```text
id
userId
destinationId
destinationName
destinationImageUrl
latitude
longitude
distanceKm
checkedInAt
createdAt
```

Nghiệp vụ:

- User bấm check-in tại Destination Detail.
- App lấy vị trí hiện tại.
- Tính khoảng cách đến destination.
- Nếu trong bán kính cho phép, ví dụ 5km, thì cho check-in.
- Không cho check-in trùng cùng địa danh trong cùng ngày.
- `users/{uid}.checkInCount` có thể tăng sau khi check-in thành công.

### 3.6. Collection đề xuất cho Nearby Services

```text
nearbyServices/{serviceId}
```

Field:

```text
id
destinationId
name
type                hotel | restaurant | transport | activity | other
address
phone
imageUrl
rating
distanceText
status              active | hidden | deleted
createdAt
updatedAt
```

Nghiệp vụ:

- Admin/Staff thêm dịch vụ gần một địa danh.
- User mở Destination Detail thấy dịch vụ `status = active`.
- Nếu không có dịch vụ thì hiện empty state.

---

## 4. Phân vai mới cho team

Mục tiêu mới: Nam và Toàn không chỉ test, mà **dev module thật**, nhưng không đụng nhau quá nhiều.

---

## 5. Hùng - Dev chính / Core owner

### 5.1. Hùng giữ các phần lõi

Hùng phụ trách:

- Auth, Firebase config, Phone Auth, Email reset.
- Firestore schema tổng.
- Firestore Security Rules.
- Route chính.
- Review PR.
- Merge vào `main`.
- Build APK cuối.
- Tạo data demo Firebase.
- Quyết định thay đổi ảnh hưởng nhiều file.

### 5.2. File Hùng sở hữu chính

Các file này Nam/Toàn không tự sửa nếu chưa hỏi:

```text
lib/services/auth_service.dart
lib/services/user_service.dart
lib/services/destination_service.dart
lib/services/review_service.dart
lib/services/report_service.dart
lib/models/user_model.dart
lib/models/destination_model.dart
lib/models/review_model.dart
lib/constants/app_routes.dart
lib/main.dart
lib/firebase_options.dart
android/app/google-services.json
Firestore rules
```

### 5.3. Việc Hùng cần làm tiếp

- Freeze lại Auth nếu email/sđt/OTP đã chạy.
- Chốt data demo Firebase.
- Tạo tài khoản test:
  - admin
  - staff
  - user
- Kiểm tra mỗi Auth user có `users/{uid}` tương ứng.
- Chốt rules sau khi Nam/Toàn xong module mới.
- Chỉ merge PR khi:
  - `flutter analyze` không có error.
  - `flutter build apk --debug` pass.
  - Không sửa lan man ngoài phạm vi.

---

## 6. Nam - Dev User Feature

Nam phụ trách user-side và được giao module thật.

### 6.1. Phạm vi Nam

Nam phụ trách:

- User Home.
- Search/Search Results.
- Destination Detail phần user.
- Favorites.
- Review user-side.
- Thread comment user-side.
- Check-in user-side.
- Recent destinations.
- Notification user-side.
- Profile/My Reviews.

### 6.2. Task Nam ưu tiên 1: Thread Comment cho Review

Mục tiêu:

- User/admin/staff có thể trả lời dưới một review.
- Giai đoạn đầu làm reply một cấp, không cần thread lồng vô hạn.
- Không phá reply admin cũ nếu đang có field `reply`.

Nam tạo/sửa:

```text
lib/models/review_reply_model.dart
lib/services/review_reply_service.dart
lib/widgets/review_reply_item.dart
lib/widgets/review_reply_input.dart
lib/screens/destination/destination_detail_screen.dart
lib/screens/destination/review_list_screen.dart nếu cần
```

Nghiệp vụ:

- Mỗi review có danh sách replies.
- User đã login mới được reply.
- Guest bấm reply thì yêu cầu đăng nhập.
- Reply rỗng thì chặn.
- Reply lưu vào `reviews/{reviewId}/replies`.
- Reply có `status = visible`.
- Admin/staff reply thì hiển thị badge nhỏ `Quản trị viên` hoặc `Nhân viên`.
- Có thể report reply nếu kịp, nhưng chưa bắt buộc ở vòng đầu.
- Không sửa `ReviewService` cũ nếu không cần. Tạo `ReviewReplyService` riêng.

Ràng buộc tránh conflict:

- Branch này được sửa `destination_detail_screen.dart`.
- Toàn không sửa `destination_detail_screen.dart` trong cùng lúc.
- Nếu Toàn cần hiển thị nearby service ở detail, Toàn tạo widget/service trước, Hùng hoặc Nam tích hợp sau.

Branch đề xuất:

```bash
git checkout -b feature/nam-review-thread
```

Commit:

```bash
git commit -m "feat: add review thread replies"
```

### 6.3. Task Nam ưu tiên 2: Check-in thật

Mục tiêu:

- User có thể check-in tại địa danh.
- Tận dụng GPS đã có.
- Lưu Firestore `checkIns`.

Nam tạo/sửa:

```text
lib/models/check_in_model.dart
lib/services/check_in_service.dart
lib/widgets/check_in_button.dart
lib/screens/destination/destination_detail_screen.dart
lib/screens/profile/my_checkins_screen.dart nếu kịp
lib/screens/profile/profile_screen.dart nếu cần hiển thị số check-in
```

Nghiệp vụ:

- User mở Destination Detail.
- Nếu destination có latitude/longitude thì hiện nút Check-in.
- Bấm Check-in:
  - lấy current position.
  - tính khoảng cách đến destination.
  - nếu quá xa, báo "Bạn đang ở quá xa địa danh này để check-in."
  - nếu hợp lệ, lưu `checkIns`.
- Không cho check-in trùng cùng destination trong cùng ngày.
- Sau check-in thành công:
  - SnackBar thành công.
  - update `users/{uid}.checkInCount` nếu service làm được an toàn.

Branch:

```bash
git checkout -b feature/nam-check-in
```

### 6.4. Task Nam ưu tiên 3: Recent Destinations UI

Project đã có SQLite lưu recent destinations, nhưng cần UI hiển thị.

Nam sửa/tạo:

```text
lib/screens/home/search_screen.dart
lib/screens/home/home_screen.dart nếu phù hợp
lib/widgets/recent_destination_card.dart
```

Nghiệp vụ:

- Search hoặc Home có section `Đã xem gần đây`.
- Đọc từ SQLite.
- Bấm item mở Destination Detail.
- Nếu rỗng thì ẩn section hoặc empty state nhẹ.

Branch:

```bash
git checkout -b feature/nam-recent-destinations
```

### 6.5. Task Nam ưu tiên 4: User-side polish

Sau khi module chính xong:

- Sửa text nhỏ.
- Empty state user-side.
- Placeholder/error state.
- SnackBar rõ hơn.
- Test user flow và cập nhật `QA_USER_FLOW_NOTES.md`.

---

## 7. Toàn - Dev Admin/Staff Feature

Toàn phụ trách admin/staff và được giao module thật.

### 7.1. Phạm vi Toàn

Toàn phụ trách:

- Admin Dashboard.
- Admin Destination Management.
- Admin User Management.
- Admin/Staff Report/Review Moderation.
- Staff Home.
- Nearby Services Admin/Staff.
- Dashboard nâng cao.

### 7.2. Task Toàn ưu tiên 1: Nearby Services Admin/Staff

Mục tiêu:

- Thay mock dịch vụ lân cận bằng dữ liệu Firestore thật.
- Admin/Staff có thể thêm/sửa/ẩn/xóa mềm dịch vụ.

Toàn tạo/sửa:

```text
lib/models/nearby_service_model.dart
lib/services/nearby_service_service.dart
lib/screens/admin/admin_nearby_service_list_screen.dart
lib/screens/admin/admin_add_nearby_service_screen.dart
lib/screens/admin/admin_edit_nearby_service_screen.dart
lib/widgets/nearby_service_management_card.dart
```

Nghiệp vụ:

- Dịch vụ gắn với `destinationId`.
- Admin/Staff xem danh sách dịch vụ của một destination.
- Thêm dịch vụ:
  - name
  - type
  - address
  - phone
  - imageUrl
  - rating
  - distanceText
- Sửa dịch vụ.
- Ẩn/bỏ ẩn dịch vụ.
- Xóa mềm `status = deleted`.
- Không upload ảnh Storage, chỉ nhập `imageUrl`.

Ràng buộc tránh conflict:

- Toàn **không tự sửa `destination_detail_screen.dart`** ở task này.
- Toàn chỉ tạo service/model/admin screens.
- Sau khi PR merge, Hùng hoặc Nam sẽ tích hợp hiển thị nearby services phía user.

Branch:

```bash
git checkout -b feature/toan-nearby-services-admin
```

Commit:

```bash
git commit -m "feat: add admin nearby service management"
```

### 7.3. Task Toàn ưu tiên 2: Hiển thị Nearby Services phía user

Chỉ làm sau khi task admin nearby services đã merge.

Có 2 cách:

- Cách 1: Hùng giao Nam tích hợp ở Destination Detail.
- Cách 2: Toàn tạo widget riêng `NearbyServicesSection`, Hùng review rồi Nam/Hùng gắn vào Detail.

Nếu Toàn làm widget, tạo:

```text
lib/widgets/nearby_services_section.dart
```

Widget nhận:

```text
destinationId
```

và tự đọc service active.

Ràng buộc:

- Không sửa layout lớn Destination Detail nếu Nam đang làm Thread Comment/Check-in.
- Nếu phải sửa Destination Detail, hỏi Hùng trước.

### 7.4. Task Toàn ưu tiên 3: Dashboard nâng cao

Toàn sửa:

```text
lib/services/dashboard_service.dart
lib/screens/admin/admin_dashboard_screen.dart
```

Thống kê thêm:

- user active/locked/banned.
- destination published/hidden/deleted.
- report pending/resolved/dismissed.
- total nearby services.
- total check-ins nếu Nam đã merge check-in.

Yêu cầu:

- Nếu collection chưa có thì count = 0, không crash.
- Card route đúng.
- Không sửa auth/rules.

Branch:

```bash
git checkout -b feature/toan-dashboard-stats
```

### 7.5. Task Toàn ưu tiên 4: Staff Home hoàn chỉnh

Toàn sửa:

```text
lib/screens/staff/staff_home_screen.dart
```

Nghiệp vụ:

- Staff Home có card:
  - Quản lý địa danh.
  - Báo cáo chờ xử lý.
  - Đánh giá cần kiểm duyệt.
  - Dịch vụ lân cận.
- Staff không có quyền quản lý user/role.
- Không có nút chết.

Branch:

```bash
git checkout -b feature/toan-staff-home
```

---

## 8. Map tránh xung đột file

### 8.1. File dễ conflict

Các file dễ conflict nhất:

```text
lib/screens/destination/destination_detail_screen.dart
lib/constants/app_routes.dart
lib/main.dart
lib/services/review_service.dart
lib/services/destination_service.dart
lib/services/user_service.dart
lib/screens/admin/admin_dashboard_screen.dart
```

### 8.2. Quy tắc tránh conflict

- Một thời điểm chỉ 1 người sửa `destination_detail_screen.dart`.
- Route mới trong `app_routes.dart` và `main.dart` phải báo Hùng.
- Service/model mới thì người làm module được tạo.
- Service/model cũ thì không sửa nếu chưa hỏi Hùng.
- Nếu Nam đang làm thread/comment/check-in ở detail, Toàn không sửa detail.
- Nếu Toàn đang làm admin nearby service, Nam không sửa admin screens.

### 8.3. Lịch merge tránh conflict

Thứ tự đề xuất:

1. Hùng push main ổn định.
2. Nam làm `feature/nam-review-thread`.
3. Toàn làm `feature/toan-nearby-services-admin`.
4. Hùng merge Toàn trước nếu không đụng Detail.
5. Hùng merge Nam sau.
6. Nam làm `feature/nam-check-in`.
7. Toàn làm `feature/toan-dashboard-stats`.
8. Merge từng PR, không merge đồng thời nhiều PR lớn.
9. Cuối cùng Hùng làm rules + demo data.

---

## 9. Quy trình Git cho team chưa rành

### 9.1. Khái niệm ngắn gọn

- `main`: bản chính, ổn định nhất.
- `branch`: nhánh riêng để làm một task.
- `commit`: một mốc lưu thay đổi.
- `push`: đẩy nhánh lên GitHub.
- `Pull Request/PR`: yêu cầu nhập code từ nhánh vào `main`.
- `merge`: nhập code từ branch vào `main`.
- `conflict`: hai người sửa cùng một đoạn code, Git không tự biết giữ đoạn nào.

### 9.2. Luật bắt buộc

- Không code trực tiếp trên `main`.
- Không tự merge PR.
- Một branch chỉ làm một task nhỏ.
- Trước khi code luôn pull main mới nhất.
- Không commit:
  - `build/`
  - `.dart_tool/`
  - `.gradle/`
  - APK
  - cache
  - keystore
  - `local.properties`
- Không sửa Firebase config nếu chưa hỏi Hùng.
- Không sửa file lõi nếu không thuộc task.

---

## 10. Cách tạo branch mới

Đầu tiên luôn về main và kéo code mới:

```bash
git checkout main
git pull origin main
```

Tạo branch:

```bash
git checkout -b feature/ten-task
```

Ví dụ Nam:

```bash
git checkout -b feature/nam-review-thread
```

Ví dụ Toàn:

```bash
git checkout -b feature/toan-nearby-services-admin
```

Cài package:

```bash
flutter pub get
```

---

## 11. Trong lúc code

Xem đang sửa file gì:

```bash
git status
```

Xem nội dung thay đổi:

```bash
git diff
```

Format file Dart đã sửa:

```bash
dart format lib/duong_dan/file.dart
```

Nếu sửa nhiều file Dart:

```bash
dart format lib
```

---

## 12. Trước khi commit

Chạy:

```bash
flutter analyze
flutter build apk --debug
```

Nếu ổ C đầy hoặc Gradle lỗi cache:

```powershell
$env:GRADLE_USER_HOME='E:\gradle-cache'
flutter build apk --debug
```

Nếu build pass mới commit.

---

## 13. Commit và push

Thêm file đã sửa:

```bash
git add .
```

Nếu muốn an toàn hơn, chỉ add file liên quan:

```bash
git add lib/models/check_in_model.dart lib/services/check_in_service.dart
```

Commit:

```bash
git commit -m "feat: add review thread replies"
```

Push branch:

```bash
git push -u origin feature/nam-review-thread
```

Sau đó lên GitHub tạo Pull Request.

---

## 14. Quy trình Hùng review và merge PR

Hùng làm:

1. Mở PR trên GitHub.
2. Xem tab `Files changed`.
3. Kiểm tra có sửa file ngoài phạm vi không.
4. Nếu có file lõi bị sửa lung tung thì yêu cầu chỉnh lại.
5. Pull branch về máy nếu cần test:

```bash
git fetch origin
git checkout feature/nam-review-thread
flutter pub get
flutter analyze
flutter build apk --debug
```

6. Nếu OK thì merge PR trên GitHub.
7. Sau khi merge, Hùng cập nhật main local:

```bash
git checkout main
git pull origin main
```

---

## 15. Sau khi PR người khác đã merge, mình phải cập nhật branch như nào?

Ví dụ Nam đang làm branch `feature/nam-check-in`, nhưng Toàn vừa được merge vào `main`.

Nam cần làm:

```bash
git checkout main
git pull origin main
git checkout feature/nam-check-in
git merge main
```

Nếu không conflict thì tiếp tục code.

Nếu có conflict, đọc phần dưới.

---

## 16. Cách xử lý conflict

Khi merge mà báo conflict, Git sẽ đánh dấu trong file:

```text
<<<<<<< HEAD
code của mình
=======
code từ main
>>>>>>> main
```

Cách xử lý:

1. Mở file bị conflict.
2. Đọc kỹ 2 phần.
3. Giữ đoạn đúng, xóa dấu:

```text
<<<<<<<
=======
>>>>>>>
```

4. Format lại file:

```bash
dart format lib/file_bi_conflict.dart
```

5. Chạy:

```bash
flutter analyze
```

6. Add và commit:

```bash
git add lib/file_bi_conflict.dart
git commit -m "chore: resolve merge conflict"
```

7. Push lại:

```bash
git push
```

### Nếu conflict quá rối

Dừng lại, không bấm lung tung.

Có thể hủy merge:

```bash
git merge --abort
```

Sau đó báo Hùng.

---

## 17. Khi nào nên rebase, khi nào nên merge?

Vì team chưa rành Git, dùng **merge main vào branch** là dễ nhất.

Dùng:

```bash
git merge main
```

Không cần dùng rebase nếu chưa chắc.

---

## 18. Quy tắc đặt tên branch

Dùng format:

```text
feature/ten-nguoi-ten-task
fix/ten-nguoi-ten-loi
docs/ten-nguoi-ten-tai-lieu
qa/ten-nguoi-test-flow
```

Ví dụ:

```text
feature/nam-review-thread
feature/nam-check-in
feature/toan-nearby-services-admin
feature/toan-dashboard-stats
fix/nam-search-empty-state
fix/toan-admin-route-button
docs/hung-team-handoff
```

---

## 19. Quy tắc commit message

Dùng format:

```text
type: mô tả ngắn
```

Type gợi ý:

```text
feat     thêm chức năng
fix      sửa lỗi
docs     tài liệu
test     checklist/test note
chore    việc phụ/cấu hình
refactor chỉnh code không đổi nghiệp vụ
```

Ví dụ:

```bash
git commit -m "feat: add check-in service"
git commit -m "fix: prevent guest from writing review"
git commit -m "docs: update team handoff"
```

---

## 20. Pull Request checklist

Trước khi tạo PR, người làm phải ghi:

```text
Đã làm:
- ...

File sửa:
- ...

Cách test:
- ...

Kết quả:
- flutter analyze: OK / còn info
- flutter build apk --debug: OK

Lưu ý:
- ...
```

Hùng chỉ merge nếu:

```text
[ ] Không sửa ngoài phạm vi
[ ] Không commit file rác
[ ] Analyze không có error
[ ] Build debug pass
[ ] Chức năng chạy được hoặc có note rõ
```

---

## 21. Kế hoạch 3 vòng tiếp theo

### Vòng 1 - Chốt nền

Hùng:

- Push bản main mới nhất.
- Auth/email/phone/OTP ổn thì freeze.
- Tạo data demo cơ bản.
- Tạo task cụ thể cho Nam/Toàn.

Nam:

- Pull main.
- Làm `feature/nam-review-thread`.

Toàn:

- Pull main.
- Làm `feature/toan-nearby-services-admin`.

### Vòng 2 - Dev chức năng bổ sung

Nam:

- Check-in thật.
- Recent destinations UI.

Toàn:

- Dashboard nâng cao.
- Staff Home hoàn chỉnh.
- Nearby service user widget nếu được giao.

### Vòng 3 - Test chéo và chốt demo

Nam:

- Test user flow.
- Test comment/check-in/nearby service phía user.

Toàn:

- Test admin/staff.
- Test CRUD nearby services.
- Test dashboard.

Hùng:

- Review PR.
- Chốt Firestore Security Rules.
- Dọn data demo.
- Build APK cuối.

---

## 22. Thứ tự ưu tiên nếu bị thiếu thời gian

Nếu gần deadline, ưu tiên:

1. Auth + login email/sđt + mật khẩu phải ổn.
2. User xem destination/search/favorite/review/itinerary phải ổn.
3. Admin quản lý destination/user/report phải ổn.
4. Nearby services admin + user display.
5. Thread comment cho review.
6. Check-in thật.
7. Dashboard nâng cao.
8. Staff Home đẹp hơn.
9. Recent destinations UI.
10. Dọn warning deprecated.

Không ưu tiên lúc gấp:

- Firebase Storage upload ảnh.
- Google Maps API.
- Comment thread nhiều cấp phức tạp.
- Chat realtime.
- MFA Identity Platform.
- Tối ưu UI quá sâu.

---

## 23. Ghi chú cho báo cáo/thuyết trình

Có thể mô tả phần mở rộng như sau:

- Thread comment: giúp người dùng trao đổi dưới mỗi đánh giá, admin/staff có thể tham gia phản hồi.
- Check-in: xác nhận người dùng đã đến địa danh dựa trên GPS và lưu lịch sử.
- Nearby services: admin/staff quản lý dịch vụ gần địa danh như khách sạn, nhà hàng, phương tiện.
- Dashboard nâng cao: thống kê dữ liệu thực từ Firestore.
- App không dùng Google Maps API/Storage upload trong giai đoạn này để tránh phát sinh chi phí; ảnh dùng `imageUrl`, vị trí dùng GPS và tọa độ lưu trong Firestore.

---

## 24. Lệnh commit tài liệu này

Nếu chỉ commit tài liệu:

```bash
git add TEAM_HANDOFF_UPDATED.md
git commit -m "docs: update team handoff and dev plan"
git push origin main
```

Nếu tài liệu nằm trong README hoặc file khác:

```bash
git add README.md TEAM_HANDOFF_UPDATED.md
git commit -m "docs: update team workflow and feature split"
git push origin main
```

---

## 25. Chốt ngắn gọn

Phân việc mới:

```text
Hùng = Core/Firebase/Auth/Rules/Merge/Demo data.
Nam = User feature: Review thread, Check-in, Recent destinations, user polish.
Toàn = Admin/Staff feature: Nearby services, Dashboard nâng cao, Staff Home.
```

Nguyên tắc chính:

```text
Không code trực tiếp main.
Một branch = một task.
Không sửa cùng một file lớn cùng lúc.
PR phải qua Hùng review.
Build pass mới merge.
```
