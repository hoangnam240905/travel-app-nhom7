# Vietnam Travel Guide - Bàn Giao Team

File này dùng để Hưng, Nam và Toàn nắm tình trạng project, cách làm việc chung trên GitHub, cách chia việc để ít xung đột và checklist kiểm thử theo từng nhóm chức năng.

## 1. Vai trò trong team

### Hưng - Dev chính

Trách nhiệm:

- Giữ kiến trúc chính của app.
- Quản lý Firebase config, Firestore schema, service, model và route.
- Review Pull Request của Nam và Toàn trước khi merge.
- Quyết định các thay đổi ảnh hưởng nhiều file hoặc ảnh hưởng nghiệp vụ lõi.
- Chốt Firestore Security Rules.
- Build APK demo cuối cùng.

Hưng nên hạn chế để Nam/Toàn sửa trực tiếp các file lõi như:

- `lib/services/auth_service.dart`
- `lib/services/destination_service.dart`
- `lib/services/review_service.dart`
- `lib/services/report_service.dart`
- `lib/services/user_service.dart`
- `lib/models/*`
- `lib/constants/app_routes.dart`
- `main.dart`
- Firebase config/rules

### Nam - Dev nhóm User Flow

Phạm vi chính:

- Home user-side
- Search/Search Results
- Destination Detail user-side
- Favorites
- Profile/My Reviews
- Review user-side
- Notification user-side

Nam ưu tiên kiểm thử luồng user trước, sau đó nhận các task UI/empty state/text nhỏ trong đúng nhóm màn của mình.

### Toàn - Dev nhóm Admin/Staff Flow

Phạm vi chính:

- Admin Dashboard
- Admin Destination Management
- Admin User Management
- Admin Report/Review Moderation
- Staff Home
- Staff destination/review/report flow nếu có dùng chung màn admin

Toàn ưu tiên kiểm thử luồng admin/staff và đối chiếu dữ liệu Firebase trước, sau đó nhận các task UI/logic nhỏ trong đúng nhóm màn của mình.

## 2. Tình trạng project hiện tại

Project đã có nền tảng cơ bản cho app Flutter + Firebase:

- Firebase đã cấu hình bằng FlutterFire CLI.
- `main.dart` đã gọi `Firebase.initializeApp`.
- Firebase project ID: `travel-app-nhom7`.
- App ưu tiên chạy Android.
- Đã có UI cho User/Admin/Staff.
- Mock data trong `lib/data/` vẫn còn để tham khảo/fallback, không xóa vội.

## 3. Các module đã làm được

### Auth và phân quyền

- Đăng nhập Firebase Auth thật.
- Đăng nhập bằng email hoặc số điện thoại + mật khẩu.
- Số điện thoại được chuẩn hóa:
  - `039...`
  - `8439...`
  - `+8439...`
  đều được đưa về dạng ưu tiên `+84...`.
- Sau login đọc Firestore `users/{uid}` để lấy `role/status`.
- Điều hướng theo role:
  - `admin` -> Admin Dashboard
  - `staff` -> Staff Home
  - `user` -> Main Shell
- Chặn tài khoản `locked` hoặc `banned`.
- Đăng ký tạo Auth user + Firestore profile.
- Đăng ký hiện chỉ yêu cầu xác minh số điện thoại bằng OTP, OTP thành công thì quay lại login.
- Email verification route còn giữ trong app nhưng không còn là bước bắt buộc trong đăng ký.

Điểm cần kiểm tra thêm:

- Phone Auth phải được bật trong Firebase Console.
- SMS region policy phải cho phép Việt Nam nếu dùng SMS thật.
- Nếu demo, nên cấu hình test phone number trong Firebase Console.
- Quên mật khẩu bằng phone chỉ ổn khi tài khoản đã link phone provider thật.

### Main shell/navigation user

- User có bottom tab:
  - Home
  - Search
  - Favorites
  - Itinerary
  - Profile
- Back vật lý:
  - ở tab khác -> về Home
  - ở Home -> hỏi xác nhận thoát app
- Một số nút Home/Profile/Search đã được chỉnh để không mất bottom tab.

### Destinations

- `DestinationModel` hỗ trợ Firestore.
- `DestinationService` dùng collection `destinations`.
- User chỉ thấy `status = published`.
- Admin/Staff có thể quản lý địa danh.
- Có thêm/sửa/ẩn/bỏ ẩn/xóa mềm ở mức cơ bản.
- `hidden/deleted` không hiện phía user.
- Ảnh địa danh ưu tiên `imageUrl`.
- `AppImage` dùng placeholder/error fallback để tránh crash khi ảnh rỗng/sai link.

Điểm cần kiểm tra thêm:

- Storage upload ảnh có thể chưa dùng được nếu Firebase Storage bucket/billing chưa sẵn sàng.
- Tạm thời có thể nhập link ảnh vào `imageUrl`.

### Categories

- `CategoryService` đọc collection `categories`.
- Home/Search ưu tiên danh mục active từ Firestore.
- Nếu Firestore rỗng/lỗi thì fallback sang danh mục mặc định.

### Search

- Search đọc danh sách `published destinations` từ Firestore.
- Tìm local theo:
  - name
  - province
  - region
  - category
  - tags
- Có filter vùng miền gồm Bắc/Trung/Nam.
- Search history dùng SQLite.
- Empty/error state ở mức cơ bản.

### Favorites

- Favorite/unfavorite đã nối service thật.
- Favorites screen đọc theo current user.
- Empty state có nút khám phá về tab Search.
- Không nên hiện destination không còn `published` nếu service kiểm soát được.

### Reviews/Reports/Moderation

- Review đọc/ghi Firestore.
- User đã review một destination thì không tạo review trùng.
- Rating 1-2 sao bắt nhập comment.
- Có like/dislike review.
- User không report review của chính mình.
- Report có trạng thái pending/resolved/dismissed.
- Admin/Staff có luồng xử lý report/review cơ bản.
- Review hidden có badge và hạn chế ẩn lại/reply lại.
- Reply admin có lưu thông tin người phản hồi ở mức service hiện tại.

Điểm cần kiểm tra thêm:

- Luồng reply review kiểu comment thread chưa phải module hoàn chỉnh.
- Cần test kỹ hidden/reply/report để tránh phản hồi nhiều lần hoặc thao tác trên review đã hidden.

### Itinerary

- Có tạo/list/detail itinerary.
- Có add destination vào itinerary.
- Có chặn add trùng ở service.
- Chi tiết itinerary có xóa itinerary.
- Bỏ địa danh khỏi itinerary có confirm.
- Tap destination trong itinerary mở detail nếu destination còn `published`.

Điểm cần chốt nghiệp vụ:

- `checkInCount` hiện đang gần với số itinerary, chưa phải check-in thật.
- Check-in thật nên là module riêng: user xác nhận đã đến địa danh, có timestamp và có thể có vị trí.

### Notifications

- Notification đọc theo `receiverId`.
- Có mark as read và mark all as read.
- Home icon notification có badge unread realtime.
- Notification có thể mở destination liên quan nếu còn `published`.
- Destination hidden/deleted/non-published sẽ không mở detail.

### Profile

- Profile đọc realtime theo current user.
- Nếu chưa đăng nhập thì không hiện profile giả.
- Các chỉ số có thể điều hướng:
  - Đánh giá -> My Reviews
  - Lịch trình -> Itinerary
  - Yêu thích -> Favorites
- Edit Profile có cập nhật fullName/phone/bio/avatarUrl.
- Avatar rỗng/link lỗi không crash.

### Admin

- Dashboard có số liệu từ service ở mức cơ bản.
- Card dashboard có thể bấm sang trang tương ứng.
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

## 4. Collection Firestore đang dùng

Không đổi tên collection nếu chưa thống nhất:

- `users`
- `destinations`
- `categories`
- `reviews`
- `reports`
- `favorites`
- `itineraries`
- `notifications`
- `bannedWords` nếu có dùng lọc từ cấm

Field quan trọng trong `users/{uid}`:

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

Field quan trọng trong `destinations/{id}`:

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

## 5. Quy tắc GitHub cho team mới

Vì Nam và Toàn chưa quen push/pull/merge, cả team nên dùng quy trình đơn giản và an toàn.

### Luật quan trọng

- Không code trực tiếp trên `main`.
- Không tự merge PR.
- Không sửa cùng một nhóm file với người khác.
- Trước khi code luôn pull code mới nhất.
- Một branch chỉ làm một task nhỏ.
- Commit ít file, đúng phạm vi.
- Không commit `build/`, `.dart_tool/`, APK, cache, keystore.
- Không sửa `google-services.json`, `firebase_options.dart`, Firebase rules nếu chưa hỏi Hưng.
- Không xóa dependency trong `pubspec.yaml` nếu chưa hỏi Hưng.
- Không sửa service/model/route nếu chỉ đang làm QA/UI.

### Bắt đầu một task

```bash
git checkout main
git pull origin main
git checkout -b ten-branch
flutter pub get
```

Ví dụ:

```bash
git checkout -b qa/nam-user-flow
git checkout -b qa/toan-admin-flow
```

### Trong lúc làm

Kiểm tra file đã sửa:

```bash
git status
```

Xem thay đổi:

```bash
git diff
```

Format file đã sửa:

```bash
dart format <file_da_sua>
```

### Trước khi push

```bash
flutter analyze
flutter build apk --debug
git status
```

Nếu build chậm hoặc ổ C đầy:

```powershell
$env:GRADLE_USER_HOME='E:\gradle-cache'
flutter build apk --debug
```

### Commit và push

```bash
git add <file_da_sua>
git commit -m "type: noi dung ngan gon"
git push -u origin ten-branch
```

Ví dụ:

```bash
git add QA_USER_FLOW_NOTES.md
git commit -m "test: add user flow qa notes"
git push -u origin qa/nam-user-flow
```

Sau đó tạo Pull Request trên GitHub và báo Hưng review.

### Khi bị conflict

Không tự bấm lung tung `accept all`.

Quy trình:

```bash
git checkout main
git pull origin main
git checkout ten-branch-cua-minh
git merge main
```

Nếu hiện conflict:

- Dừng lại đọc file conflict.
- Nếu conflict ở service/model/route/Firebase config thì báo Hưng.
- Nếu conflict ở file UI nhỏ thì resolve cẩn thận.
- Sau khi resolve:

```bash
dart format <file_vua_resolve>
flutter analyze
git add <file_vua_resolve>
git commit -m "chore: resolve merge conflict"
git push
```

## 6. Phân việc cho Nam

### Nhóm chức năng Nam phụ trách

Nam phụ trách user-side:

- Home user flow
- Search/Search Results
- Destination Detail phần user
- Favorites
- Review user-side
- Notification user-side
- Profile/My Reviews

### File Nam được ưu tiên đọc/test

- `lib/screens/home/home_screen.dart`
- `lib/screens/home/search_screen.dart`
- `lib/screens/home/search_results_screen.dart`
- `lib/screens/destination/destination_detail_screen.dart`
- `lib/screens/destination/favorites_screen.dart`
- `lib/screens/destination/write_review_screen.dart`
- `lib/screens/destination/review_list_screen.dart`
- `lib/screens/profile/profile_screen.dart`
- `lib/screens/profile/edit_profile_screen.dart`
- `lib/screens/profile/my_reviews_screen.dart`
- `lib/screens/notification/notification_screen.dart`

### Việc Nam nên làm trước

Tạo file:

```text
QA_USER_FLOW_NOTES.md
```

Test và ghi lỗi theo format:

```text
Màn hình:
Tài khoản test:
Bước test:
Kết quả mong đợi:
Kết quả thực tế:
Screenshot/log:
Mức độ: blocker | high | medium | low
Đề xuất:
```

Checklist Nam:

- Login user bằng email/password.
- Login user bằng phone/password.
- User locked/banned không vào app.
- Home có bottom tab.
- Bấm search từ Home không mất bottom tab.
- Search theo name/province/region/category.
- Search history không crash.
- Filter Bắc/Trung/Nam hoạt động.
- Destination `published` hiện phía user.
- Destination `hidden/deleted` không hiện phía user.
- `imageUrl` rỗng/sai link không crash.
- Favorite/unfavorite hoạt động.
- Favorites empty bấm Khám phá sang tab Search, không về login.
- User chưa login không được viết review.
- User đã review rồi không được review lần 2.
- Rating 1-2 sao bắt comment.
- Like/dislike review hoạt động.
- User không report review của mình.
- Notification unread badge cập nhật.
- Mark read/mark all read hoạt động.
- Profile hiển thị đúng user đăng nhập.
- Profile stat bấm được.
- My Reviews mở destination nếu còn `published`.

### Task code nhỏ có thể giao Nam

Chỉ giao sau khi Nam đã test và ghi note:

- Sửa text/empty state ở user-side.
- Sửa lỗi UI nhỏ không đụng service.
- Thêm thông báo SnackBar rõ hơn ở user-side.
- Cải thiện placeholder/error state.
- Ghi tài liệu test user flow.

Nam không nên tự sửa:

- AuthService
- ReviewService
- FavoriteService
- NotificationService
- UserModel/ReviewModel
- Firestore rules

## 7. Phân việc cho Toàn

### Nhóm chức năng Toàn phụ trách

Toàn phụ trách admin/staff-side:

- Admin Dashboard
- Admin Destination Management
- Admin User Management
- Admin Add Staff
- Admin Lock/Role User
- Admin Report List/Detail
- Admin Review Reply
- Staff Home
- Staff moderation flow nếu dùng chung với admin

### File Toàn được ưu tiên đọc/test

- `lib/screens/admin/*`
- `lib/screens/staff/*`
- `lib/widgets/admin_*`
- `lib/widgets/report_item.dart`
- `lib/widgets/review_management_item.dart`
- `lib/widgets/user_management_item.dart`

Toàn chỉ đọc service để hiểu luồng, không sửa nếu chưa hỏi:

- `lib/services/destination_service.dart`
- `lib/services/user_service.dart`
- `lib/services/report_service.dart`
- `lib/services/review_service.dart`

### Việc Toàn nên làm trước

Tạo file:

```text
QA_ADMIN_FIREBASE_NOTES.md
```

Test và ghi lỗi theo format:

```text
Màn hình:
Role test: admin | staff
Bước test:
Kết quả mong đợi:
Kết quả thực tế:
Firestore collection/doc liên quan:
Screenshot/log:
Mức độ: blocker | high | medium | low
Đề xuất:
```

Checklist Toàn:

- Admin login vào đúng dashboard.
- Staff login vào đúng staff home.
- Admin dashboard card bấm đúng route.
- Admin không tự khóa chính mình.
- Admin không tự hạ quyền mình.
- Admin tạo staff bằng UID Auth có sẵn.
- User mới tạo có `role/status` đúng.
- Admin list user không crash khi thiếu field.
- Add destination tạo document đúng field.
- Destination `published` user thấy.
- Hide destination user không thấy.
- Unhide/publish destination user thấy lại.
- Soft delete không xóa cứng document.
- Report pending xử lý được.
- Report resolved/dismissed không xử lý lặp.
- Review hidden có badge.
- Review hidden không reply được.
- Review đã reply không reply lần 2.
- Permission denied không làm app crash.

### Firebase data Toàn cần đối chiếu

Trong Firebase Console:

- `users/{uid}` document ID nên trùng Auth UID.
- `role` dùng lowercase: `user`, `staff`, `admin`.
- `status` dùng lowercase: `active`, `locked`, `banned`.
- `email` lowercase.
- `phone` dùng dạng `+84...`.
- `destinations.status` dùng `published`, `hidden`, `deleted`.
- `categories.isActive = true` để hiện trên Home/Search.

### Task code nhỏ có thể giao Toàn

Chỉ giao sau khi Toàn đã test và ghi note:

- Sửa badge/status text trong admin UI.
- Sửa empty/error state trong admin UI.
- Sửa button bị dead route trong admin UI.
- Sửa layout overflow nhỏ ở admin/staff screen.
- Ghi tài liệu QA admin/Firebase.

Toàn không nên tự sửa:

- AuthService
- UserService
- ReviewService
- ReportService
- DestinationService
- Models
- Firebase rules/config

## 8. Nhiệm vụ của Hưng - Dev chính

Hưng tiếp tục giữ các việc ảnh hưởng lớn:

- Review PR của Nam và Toàn.
- Chốt Security Rules Firestore.
- Chốt nghiệp vụ reset password bằng phone/email.
- Chốt Phone Auth: test number, SMS region policy, SHA-1/SHA-256.
- Chốt Storage: dùng Storage upload thật hay nhập `imageUrl`.
- Chốt nghiệp vụ check-in thật.
- Chốt review reply: admin-only reply hay thread comment nhiều người.
- Sửa lỗi service/model/rules.
- Dọn mojibake tiếng Việt nếu còn.
- Dọn deprecated warnings nếu có thời gian.
- Chuẩn bị data demo Firebase.
- Build APK demo cuối.

### Checklist Hưng cần làm tiếp

- [ ] Push bản nền mới nhất lên `main`.
- [ ] Tạo/tối ưu Firestore Security Rules.
- [ ] Tạo tài khoản test:
  - admin
  - staff
  - user
- [ ] Kiểm tra mỗi Auth user có `users/{uid}` tương ứng.
- [ ] Tạo data demo:
  - ít nhất 5 destinations `published`
  - 1 destination `hidden`
  - 1 destination `deleted`
  - vài categories active
  - vài reviews/reports/notifications
- [ ] Cấu hình Phone Auth test number nếu dùng OTP demo.
- [ ] Hướng dẫn Nam/Toàn tạo branch và PR.
- [ ] Chỉ merge PR khi build/analyze không có error.

## 9. Các chức năng mở rộng cần mô tả nghiệp vụ

Những phần này chưa nên để Nam/Toàn tự triển khai lớn nếu chưa có mô tả rõ.

### Check-in thật

Gợi ý nghiệp vụ:

- User bấm check-in tại destination.
- Có thể yêu cầu vị trí hiện tại gần destination trong bán kính nhất định.
- Lưu collection riêng, ví dụ `checkIns`.
- Field:
  - `userId`
  - `destinationId`
  - `checkedInAt`
  - `latitude`
  - `longitude`
- `checkInCount` nên đếm từ check-in thật, không dùng itinerary count nữa.

### Review reply/thread

Cần chốt:

- Chỉ admin/staff được reply review?
- Hay mọi user đều được trả lời như bình luận Facebook?
- Nếu làm thread comment, nên tạo subcollection:
  - `reviews/{reviewId}/replies/{replyId}`
- Cần chống spam, report reply, ẩn reply.

### Storage upload ảnh

Cần chốt:

- Nếu Firebase Storage dùng được:
  - upload main image
  - upload gallery
  - lưu download URL vào Firestore
- Nếu chưa dùng Storage:
  - chỉ nhập `imageUrl` từ link ngoài
  - validate URL và dùng placeholder khi lỗi

### Firestore Security Rules

Cần chốt theo role:

- User chỉ đọc published destinations.
- User chỉ sửa dữ liệu cá nhân của mình.
- User tạo review/favorite/itinerary của mình.
- Staff/Admin quản lý destinations/reviews/reports.
- Chỉ Admin quản lý users/roles.

## 10. Lịch làm việc gợi ý

### Vòng 1 - Test trước khi code

- Hưng push code mới nhất lên `main`.
- Nam tạo branch `qa/nam-user-flow`, test user flow và ghi `QA_USER_FLOW_NOTES.md`.
- Toàn tạo branch `qa/toan-admin-flow`, test admin/staff/Firebase và ghi `QA_ADMIN_FIREBASE_NOTES.md`.
- Không sửa code lớn trong vòng này.

### Vòng 2 - Sửa lỗi nhỏ ít xung đột

- Hưng đọc note và chia task nhỏ.
- Nam sửa user-side UI/empty state/text.
- Toàn sửa admin-side UI/badge/empty state.
- Hưng sửa service/model/rules nếu cần.

### Vòng 3 - Test lại và chốt demo

- Nam test lại user flow.
- Toàn test lại admin/staff flow.
- Hưng chốt Firebase data/rules và build APK.

## 11. Lệnh commit tài liệu này

Nếu chỉ commit tài liệu:

```bash
git add README.md TEAM_HANDOFF.md
git commit -m "docs: update vietnamese team handoff"
git push origin main
```

Nếu đang có code sửa cùng đợt và Hưng muốn commit tất cả:

```bash
git add .
git commit -m "chore: update team docs and stabilize flows"
git push origin main
```
