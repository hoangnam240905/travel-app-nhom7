# Báo cáo công việc Dev Nam — Vietnam Travel Guide

**Project:** Vietnam Travel Guide (`travel-app-nhom7`)  
**Dev:** Nam — User Feature  
**Dev chính:** Tấn Hùng  
**Tham chiếu:** `TEAM_HANDOFF_UPDATED.md` mục 6  
**Ngày hoàn thành:** 08/06/2026  

---

## 1. Tổng quan

Nam đã triển khai **4 task ưu tiên** theo handoff:

| # | Task | Trạng thái |
|---|------|------------|
| 1 | Thread Comment cho Review | ✅ Hoàn thành |
| 2 | Check-in thật (GPS + Firestore) | ✅ Hoàn thành |
| 3 | Recent Destinations UI (SQLite) | ✅ Hoàn thành |
| 4 | User-side polish | ✅ Hoàn thành |

**Build:** `flutter analyze` → **0 error** (chỉ còn info deprecated từ code cũ).

**Chưa làm (ngoài phạm vi / chờ Hùng):**
- Không sửa `AuthService`, `ReviewService`, `UserService`, `DestinationService`
- Không sửa Model cũ (`user_model`, `review_model`, `destination_model`)
- Không sửa Firebase config, `google-services.json`, Firestore Rules
- Chưa test runtime trên Android emulator/thiết bị thật

---

## 2. Task 1 — Thread Comment cho Review

### 2.1. Mục tiêu

Cho phép user/admin/staff **trả lời dưới mỗi review** (một cấp), không phá field `reply` admin cũ.

### 2.2. File mới tạo

| File | Mô tả |
|------|--------|
| `lib/models/review_reply_model.dart` | Model reply: id, reviewId, userId, userName, avatarUrl, role, content, status, createdAt, timeAgo |
| `lib/services/review_reply_service.dart` | Service đọc/ghi subcollection replies |
| `lib/widgets/review_reply_item.dart` | Card hiển thị một reply + badge role |
| `lib/widgets/review_reply_input.dart` | Ô nhập + nút gửi reply |
| `lib/widgets/review_replies_section.dart` | Gộp danh sách reply + input + phản hồi admin cũ |

### 2.3. File đã sửa

| File | Thay đổi |
|------|----------|
| `lib/screens/destination/destination_detail_screen.dart` | Mỗi review hiển thị `ReviewRepliesSection`; sửa text "Đánh giá của bạn" |
| `lib/screens/destination/review_list_screen.dart` | Mỗi item review có `ReviewRepliesSection` |

### 2.4. Nghiệp vụ đã implement

- Lưu reply vào Firestore: **`reviews/{reviewId}/replies/{replyId}`**
- Field document reply:
  - `reviewId`, `userId`, `userName`, `avatarUrl`, `role`, `content`, `status` (= `visible`), `createdAt`
- Chỉ hiển thị reply có `status = visible`
- Sắp xếp reply theo thời gian tăng dần (cũ → mới)
- **Guest** bấm ô trả lời → SnackBar *"Vui lòng đăng nhập để trả lời"*
- **User đã login** gửi reply → validate nội dung không rỗng
- **Admin** reply → badge **"Quản trị viên"**
- **Staff** reply → badge **"Nhân viên"**
- **Giữ phản hồi admin cũ** từ field `reply` + `repliedByName` trên `ReviewModel` (hiển thị phía trên thread mới)
- **Không sửa** `ReviewService` — dùng `ReviewReplyService` riêng

### 2.5. Luồng test đề xuất

1. Login user → mở Destination Detail → cuộn review → gõ trả lời → Gửi
2. Login admin/staff → trả lời → kiểm tra badge
3. Chưa login → bấm ô trả lời → thấy yêu cầu đăng nhập
4. Review đã có `reply` admin cũ → vẫn hiện + thread mới bên dưới

### 2.6. Cần Hùng bổ sung

Firestore Rules cho path `reviews/{reviewId}/replies/{replyId}`:
- User đã login được tạo reply
- User đọc reply `status = visible`

---

## 3. Task 2 — Check-in thật

### 3.1. Mục tiêu

User check-in tại địa danh bằng GPS, lưu Firestore `checkIns`.

### 3.2. File mới tạo

| File | Mô tả |
|------|--------|
| `lib/models/check_in_model.dart` | Model check-in |
| `lib/services/check_in_service.dart` | Logic check-in, kiểm tra trùng ngày, cập nhật counter |
| `lib/widgets/check_in_button.dart` | Nút Check-in trên Destination Detail |
| `lib/screens/profile/my_checkins_screen.dart` | Danh sách lịch sử check-in của user |

### 3.3. File đã sửa

| File | Thay đổi |
|------|----------|
| `lib/screens/destination/destination_detail_screen.dart` | Thêm `CheckInButton` dưới nút "Chọn lịch trình" |
| `lib/screens/profile/profile_screen.dart` | Menu mới **"Check-in của tôi"** |
| `lib/constants/app_routes.dart` | Route `myCheckIns = '/my-checkins'` |
| `lib/main.dart` | Đăng ký route `MyCheckInsScreen` |

### 3.4. Nghiệp vụ đã implement

- Collection Firestore: **`checkIns/{checkInId}`**
- Field document:
  - `checkInId`, `userId`, `destinationId`, `destinationName`
  - `latitude`, `longitude` (vị trí user lúc check-in)
  - `distanceKm` (khoảng cách tới destination)
  - `createdAt`
- Nút Check-in **chỉ hiện** khi destination có `latitude` hoặc `longitude` khác 0
- Lấy GPS qua `LocationService` (Geolocator)
- Không có quyền GPS / không lấy được vị trí → báo lỗi rõ
- Khoảng cách **> 5 km** → *"Bạn đang ở quá xa địa danh này để check-in."*
- **Không cho check-in trùng** cùng `destinationId` trong **cùng ngày** (theo `createdAt`)
- Sau check-in thành công:
  - SnackBar thành công
  - `users/{uid}.checkInCount` tăng 1 (FieldValue.increment)
  - Nút đổi sang trạng thái **"Đã check-in hôm nay"**
- Màn **Check-in của tôi**: list realtime, bấm item → mở Destination Detail (nếu còn `published`)

### 3.5. Luồng test đề xuất

1. Mở destination có tọa độ → bật GPS → Check-in gần địa danh → thành công
2. Check-in lần 2 cùng ngày → bị chặn
3. Tắt GPS / từ chối quyền → báo lỗi, không crash
4. Profile → Check-in của tôi → thấy lịch sử

### 3.6. Cần Hùng bổ sung

Firestore Rules cho collection `checkIns`:
- User chỉ tạo check-in với `userId` = uid hiện tại
- User chỉ đọc check-in của mình

---

## 4. Task 3 — Recent Destinations UI

### 4.1. Mục tiêu

Hiển thị địa danh **đã xem gần đây** từ SQLite (trước đó chỉ lưu, chưa có UI).

### 4.2. File mới tạo

| File | Mô tả |
|------|--------|
| `lib/widgets/recent_destination_card.dart` | Card ngang: ảnh, tên, tỉnh |
| `lib/widgets/recent_destinations_section.dart` | Section "Đã xem gần đây" — load SQLite + Firestore |

### 4.3. File đã sửa

| File | Thay đổi |
|------|----------|
| `lib/screens/home/home_screen.dart` | Thêm `RecentDestinationsSection` dưới hero banner |
| `lib/screens/home/search_screen.dart` | Thêm section trên "Tìm kiếm gần đây" |

### 4.4. Nghiệp vụ đã implement

- Đọc `LocalDatabaseService.getRecentDestinations()` (tối đa 10, sort `viewed_at DESC`)
- Dữ liệu lưu khi mở Destination Detail (`saveRecentDestination` — đã có sẵn)
- Ưu tiên load destination **published** từ Firestore; fallback dữ liệu SQLite nếu Firestore lỗi
- Bấm card → mở `DestinationDetailScreen`
- **Không có dữ liệu** → ẩn section (không chiếm chỗ)

### 4.5. Luồng test đề xuất

1. Mở 2–3 destination detail
2. Về Home → thấy "Đã xem gần đây"
3. Vào tab Search → cũng thấy section
4. Bấm card → mở đúng detail

---

## 5. Task 4 — User-side polish

### 5.1. File mới

| File | Mô tả |
|------|--------|
| `lib/widgets/login_required_body.dart` | Empty state có icon + message + nút **Đăng nhập** |

### 5.2. Các màn đã polish

| Màn hình | Thay đổi |
|----------|----------|
| `favorites_screen.dart` | Chưa login → `LoginRequiredBody` thay vì chỉ text |
| `itinerary_list_screen.dart` | `LoginRequiredBody`; tab bottom nav **không còn nút Back thừa** (pattern `isStandaloneRoute` giống Favorites) |
| `notification_screen.dart` | Chưa login → `LoginRequiredBody` |
| `my_reviews_screen.dart` | Chưa login → `LoginRequiredBody` |
| `add_to_itinerary_screen.dart` | Chưa login → `LoginRequiredBody` |
| `create_itinerary_screen.dart` | Bắt buộc chọn ngày bắt đầu/kết thúc; ngày bắt đầu **không được trước hôm nay**; ngày kết thúc ≥ ngày bắt đầu |
| `forgot_password_screen.dart` | Lỗi `user-not-found` hiển thị đúng theo chế độ email hoặc SĐT |
| `contact_normalizer.dart` | Bỏ số test `+84392410917` trong message validate |
| `destination_detail_screen.dart` | "Review của bạn" → **"Đánh giá của bạn"** |

### 5.3. Tài liệu QA

| File | Nội dung |
|------|----------|
| `docs/QA_USER_FLOW_NOTES.md` | Tóm tắt module Nam + checklist test |

---

## 6. Danh sách file — tổng hợp

### 6.1. File mới (12 file code + 2 file docs)

```
lib/models/review_reply_model.dart
lib/models/check_in_model.dart
lib/services/review_reply_service.dart
lib/services/check_in_service.dart
lib/widgets/review_reply_item.dart
lib/widgets/review_reply_input.dart
lib/widgets/review_replies_section.dart
lib/widgets/check_in_button.dart
lib/widgets/recent_destination_card.dart
lib/widgets/recent_destinations_section.dart
lib/widgets/login_required_body.dart
lib/screens/profile/my_checkins_screen.dart
docs/QA_USER_FLOW_NOTES.md
docs/NAM_WORK_DONE.md          ← file này
```

### 6.2. File đã sửa (15 file)

```
lib/screens/destination/destination_detail_screen.dart
lib/screens/destination/review_list_screen.dart
lib/screens/destination/favorites_screen.dart
lib/screens/home/home_screen.dart
lib/screens/home/search_screen.dart
lib/screens/profile/profile_screen.dart
lib/screens/profile/my_reviews_screen.dart
lib/screens/itinerary/itinerary_list_screen.dart
lib/screens/itinerary/add_to_itinerary_screen.dart
lib/screens/itinerary/create_itinerary_screen.dart
lib/screens/notification/notification_screen.dart
lib/screens/auth/forgot_password_screen.dart
lib/utils/contact_normalizer.dart
lib/constants/app_routes.dart
lib/main.dart
```

### 6.3. File KHÔNG sửa (theo quy tắc team)

```
lib/services/auth_service.dart
lib/services/user_service.dart
lib/services/destination_service.dart
lib/services/review_service.dart
lib/services/report_service.dart
lib/models/user_model.dart
lib/models/review_model.dart
lib/models/destination_model.dart
lib/firebase_options.dart
android/app/google-services.json
```

---

## 7. Git — đề xuất commit

Handoff gốc tách 3 branch; Nam có thể gộp một PR hoặc tách theo task:

**Cách 1 — Một branch gộp:**

```bash
git checkout main
git pull origin main
git checkout -b feature/nam-user-features
git add docs/NAM_WORK_DONE.md docs/QA_USER_FLOW_NOTES.md
git add lib/models/review_reply_model.dart lib/models/check_in_model.dart
git add lib/services/review_reply_service.dart lib/services/check_in_service.dart
git add lib/widgets/ lib/screens/profile/my_checkins_screen.dart
git add lib/screens/destination/ lib/screens/home/ lib/screens/profile/
git add lib/screens/itinerary/ lib/screens/notification/
git add lib/screens/auth/forgot_password_screen.dart
git add lib/utils/contact_normalizer.dart lib/constants/app_routes.dart lib/main.dart
dart format .
flutter analyze
flutter build apk --debug
git commit -m "feat: add review thread, check-in, recent destinations and user polish"
git push -u origin feature/nam-user-features
```

**Cách 2 — Tách theo handoff:**

| Branch | Commit message |
|--------|----------------|
| `feature/nam-review-thread` | `feat: add review thread replies` |
| `feature/nam-check-in` | `feat: add destination check-in` |
| `feature/nam-recent-destinations` | `feat: add recent destinations section` |

Sau đó tạo PR trên GitHub — **không tự merge**, chờ Hùng review.

---

## 8. Việc cần Hùng xử lý sau PR Nam

1. **Review & merge PR** sau khi `flutter analyze` + `build apk` pass
2. **Firestore Security Rules** cho:
   - `reviews/{reviewId}/replies/{replyId}`
   - `checkIns/{checkInId}`
3. **Data demo** — destination cần có `latitude`/`longitude` để test check-in
4. Xác nhận `checkInCount` trên `users/{uid}` — hiện Profile stat "LỊCH TRÌNH" vẫn bind `checkInCount` (logic cũ từ itinerary); Nam không đổi để tránh conflict model

---

## 9. Checklist test trên Android (Nam / QA)

- [ ] Gửi reply dưới review (user thường)
- [ ] Reply với tài khoản admin/staff → thấy badge
- [ ] Guest không gửi được reply
- [ ] Check-in thành công khi đứng gần destination có GPS
- [ ] Check-in bị chặn khi quá xa / đã check-in hôm nay
- [ ] Từ chối quyền vị trí → không crash
- [ ] "Đã xem gần đây" hiện sau khi mở detail
- [ ] Màn chưa login có nút Đăng nhập (Favorites, Itinerary, …)
- [ ] Tạo lịch trình không chọn ngày quá khứ

---

## 9b. Log test Android (08/06/2026) & các issue phát sinh

### 9b.0. Kết quả test cơ bản — **PASS** (Nam xác nhận)

| Luồng | Kết quả | Ghi chú |
|-------|---------|---------|
| Tải/cài app (APK hoặc `flutter run`) | ✅ OK | Build debug chạy được trên Android |
| Đăng nhập (email/password) | ✅ OK | Vào được app sau login |
| Xem nội dung user-side | ✅ OK | Home, destination, các tab xem được bình thường |

**Kết luận:** Phần **demo cơ bản** (cài app → login → vào xem) **ổn**. Các lỗi bên dưới là edge case / tính năng mới (OTP số thật, Check-in GPS, review count) — ghi riêng cho Hùng hoặc test tiếp.

### 9b.1. Chạy app trên Android emulator

- Thiết bị: Android emulator `emulator-5554` (Android 16 / API 36)
- Trạng thái: Build + install OK, app chạy qua `flutter run`
- Nam xác nhận: tải app, đăng nhập, vào xem được

### 9b.2. OTP Verification báo `[BILLING_NOT_ENABLED]`

**Hiện tượng:** Màn OTP hiển thị lỗi `An internal error has occurred. [ BILLING_NOT_ENABLED ]`

**Nguyên nhân:** Firebase Phone Auth đang gửi OTP tới **số thật** → cần bật **billing (Blaze plan)** trên Firebase project. Đây là vấn đề cấu hình Firebase/Console, không phải bug UI/logic app.

**Cách test workaround (không cần billing):**
- Dùng test number trên Firebase Console (theo handoff):
  - Phone: `+84392410917`
  - OTP: `123456`

**Việc cần Hùng:**
- Bật Blaze hoặc cấu hình test numbers/region policy để dùng SMS thật.

### 9b.3. Lệch dữ liệu: ngoài hiển thị “2 nhận xét” nhưng “Xem tất cả” trống

**Hiện tượng:** Ở Destination Detail, phần rating/reviewCount hiển thị có nhận xét; bấm “Xem tất cả” → màn list `Chưa có đánh giá nào`.

**Nguyên nhân:** UI ngoài đang lấy `destinations.rating` + `destinations.reviewCount` (dữ liệu trên document destination), còn màn list lấy reviews thật từ collection `reviews` (chỉ `status=visible`). Khi Firestore chưa có review `visible` hoặc destination demo ghi sẵn số, sẽ bị lệch.

**Fix đã làm (UI-only):**
- `lib/screens/destination/destination_detail_screen.dart`:
  - Hiển thị rating + số nhận xét tính từ stream `reviews` thật.
  - Khi `reviewCount == 0` → hiển thị “Chưa có nhận xét” và ẩn nút “Xem tất cả”.
- `lib/screens/destination/review_list_screen.dart`:
  - Empty state rõ hơn: “Chưa có đánh giá hiển thị…”

### 9b.4. Check-in: `TimeoutException` khi lấy GPS trên emulator

**Hiện tượng:** Bấm “Check-in tại đây” → hiện `TimeoutException after 0:00:10...`

**Nguyên nhân:** Emulator có thể chưa set mock location / GPS trả về chậm. Ngoài ra trước đó `LocationService.getCurrentPosition` chưa `await` nên lỗi timeout không được bắt đúng cách.

**Fix đã làm (UI/UX + timeout handling):**
- `lib/services/location_service.dart`
  - Thêm `await` cho `getCurrentPosition`
  - Timeout tăng lên 20s
  - Fallback `getLastKnownPosition`
- `lib/widgets/check_in_button.dart`
  - Thông báo tiếng Việt hướng dẫn set location emulator
  - Map lỗi `TimeoutException` sang message thân thiện

**Cách test GPS trên emulator:**
- Emulator → nút `⋮` → **Location** → nhập lat/lng gần địa danh → **Set Location**
- Settings → Location → ON

### 9b.5. Check-in vẫn báo “quá xa” dù đã set location

**Giải thích:** App so khoảng cách giữa **tọa độ emulator** và **tọa độ destination trong Firestore**. Nếu destination lưu sai `latitude/longitude` thì vẫn “quá xa”.

**Cải thiện message để debug nhanh:**
- `lib/services/check_in_service.dart`: Khi quá xa, message có:
  - khoảng cách km thực tế
  - tọa độ destination đang dùng (`destination.latitude`, `destination.longitude`)
  - nhắc admin cập nhật lat/lng đúng trên Firestore

**Việc cần Hùng/Data demo:**
- Bảo đảm destination demo có `latitude/longitude` đúng để check-in được.

---

## 10. Ghi chú báo cáo / thuyết trình

Có thể mô tả phần Nam làm:

- **Thread comment:** Người dùng trao đổi dưới từng đánh giá; admin/staff tham gia phản hồi có badge phân quyền.
- **Check-in:** Xác nhận đã đến địa danh dựa GPS, lưu lịch sử Firestore.
- **Đã xem gần đây:** Gợi ý nhanh từ lịch sử local SQLite.
- **Polish:** Empty state và validation thân thiện hơn phía user.

---

*Tài liệu do Dev Nam tạo. Cập nhật khi có thêm PR hoặc kết quả test runtime.*
