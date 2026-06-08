# QA User Flow Notes — Dev Nam

**Project:** Vietnam Travel Guide (`travel-app-nhom7`)  
**Dev:** Nam — User Feature  
**Ngày cập nhật:** 08/06/2026  

---

## Module Nam đã triển khai

### 1. Review Thread (Task ưu tiên 1)

- Model: `lib/models/review_reply_model.dart`
- Service: `lib/services/review_reply_service.dart`
- Widget: `review_reply_item.dart`, `review_reply_input.dart`, `review_replies_section.dart`
- Tích hợp: `destination_detail_screen.dart`, `review_list_screen.dart`
- Lưu Firestore: `reviews/{reviewId}/replies`, `status = visible`
- Guest bấm trả lời → SnackBar yêu cầu đăng nhập
- Admin/staff reply → badge Quản trị viên / Nhân viên
- Giữ phản hồi admin cũ (`reply` field) song song thread mới

### 2. Check-in thật (Task ưu tiên 2)

- Model: `lib/models/check_in_model.dart`
- Service: `lib/services/check_in_service.dart`
- Widget: `lib/widgets/check_in_button.dart`
- Màn hình: `lib/screens/profile/my_checkins_screen.dart`
- Tích hợp Destination Detail + menu Profile
- GPS quá xa (>5km) → báo lỗi
- Không check-in trùng cùng destination trong ngày
- Cập nhật `users/{uid}.checkInCount`

### 3. Recent Destinations UI (Task ưu tiên 3)

- Widget: `recent_destination_card.dart`, `recent_destinations_section.dart`
- Hiển thị trên Home và Search
- Đọc SQLite `recent_destinations`, bấm mở Destination Detail

### 4. User-side polish (Task ưu tiên 4)

- `LoginRequiredBody` cho Favorites, Itinerary, Notification, My Reviews, Add to Itinerary
- Itinerary tab: ẩn nút Back thừa (pattern `isStandaloneRoute`)
- Create Itinerary: validate ngày bắt buộc, không chọn quá khứ
- Forgot Password: message đúng theo email/phone
- Contact normalizer: bỏ số test trong message
- Destination Detail: "Đánh giá của bạn" thay "Review của bạn"

---

## Build

```
flutter analyze → 0 error (35 info deprecated)
```

## Cần Hùng review

- Firestore Rules cho `reviews/{id}/replies` và collection `checkIns`
- Route mới: `AppRoutes.myCheckIns` trong `main.dart`

## Cần test trên Android

- [ ] Gửi reply dưới review (user/admin/staff)
- [ ] Check-in khi đứng gần destination có GPS
- [ ] Check-in khi quá xa / đã check-in hôm nay
- [ ] Section "Đã xem gần đây" sau khi mở vài destination
