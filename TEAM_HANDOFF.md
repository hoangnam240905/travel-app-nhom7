# Vietnam Travel Guide - Team Handoff

Ngay hien tai ban chinh cua project da co nen tang gan day du cho app Flutter + Firebase. File nay dung de ban dev chinh va 2 ban dev khac nam duoc hien trang, cach pull code, cach lam viec tren GitHub, va cach chia viec de it xung dot.

## 1. Tong quan project

- Ten app: Vietnam Travel Guide
- Firebase project ID: `travel-app-nhom7`
- Tech stack:
  - Flutter / Dart
  - Firebase Core
  - Firebase Authentication
  - Cloud Firestore
  - Firebase Storage dependency van giu trong project
  - Geolocator
  - SQLite local qua `sqflite`
- Nen tang dang uu tien: Android
- Firebase da cau hinh:
  - `lib/firebase_options.dart`
  - `android/app/google-services.json`
  - `main.dart` da goi `Firebase.initializeApp`

## 2. Nhung phan da thuc hien

### Auth va Role

- Dang nhap bang Firebase Auth that.
- Sau login doc Firestore `users/{uid}` de lay `role/status`.
- Dieu huong theo role:
  - `admin` -> Admin Dashboard
  - `staff` -> Staff Home
  - con lai -> User Main Shell
- Chan user co `status = locked` hoac `banned`.
- Xoa stack login sau khi dang nhap thanh cong de back khong quay ve login.
- Email/sdt da duoc chuan hoa trong code:
  - Email trim + lowercase
  - Phone ho tro `+843...`, `843...`, `03...`
  - Luu/query phone uu tien format `+84...`
- Dang ky co tao Auth user + Firestore profile.
- Co luong xac minh phone OTP va email verification, nhung can kiem tra Firebase Console de dam bao Phone provider/test number dung.

### User Shell va Navigation

- Co `MainShell` voi bottom tab:
  - Home
  - Search
  - Favorites
  - Itinerary
  - Profile
- Cac nut mo Home/Search/Profile/Favorites da duoc chinh de khong mat bottom tab bar khi dung trong shell.
- Back vat ly:
  - Dang o tab khac -> ve Home
  - Dang o Home -> hoi xac nhan thoat app

### Destinations

- Model `DestinationModel` da ho tro Firestore.
- `DestinationService` doc/ghi Firestore collection `destinations`.
- User chi xem destination `status = published`.
- Admin doc danh sach quan ly, them/sua/an/xoa mem.
- Hidden/deleted khong hien phia user.
- Anh destination hien bang `imageUrl`; `AppImage` co placeholder/error fallback.
- Firebase Storage dependency van giu, nhung upload anh Storage co the bi gioi han neu Firebase plan/chua bat bucket.

### Category

- `CategoryService` doc Firestore collection `categories`.
- Search va Home uu tien doc danh muc active tu Firestore.
- Neu Firestore rong/loi thi fallback sang danh muc mac dinh.

### Search

- Search doc Firestore destinations.
- Search local tren list Firestore theo:
  - name
  - province
  - region
  - category
  - tags
- Search history dung SQLite.
- Empty/error state da co muc co ban.

### Favorites

- Favorite/unfavorite da noi service that.
- Favorites screen doc danh sach cua current user.
- Empty state co nut "Kham pha" dieu huong ve tab Search, khong out ve login.
- User counter `likeCount` duoc sync/cap nhat theo favorites.

### Review / Report / Moderation

- Review doc/ghi Firestore.
- User da review mot destination thi khong duoc tao review moi trung lap.
- Co like/dislike cho review.
- User khong report review cua chinh minh.
- Report pending/resolved/dismissed co service.
- Admin/staff co luong xu ly report/review.
- Review bi an co badge va han che thao tac lap lai.
- Admin reply co luu thong tin nguoi phan hoi va han che reply nhieu lan theo service hien tai.

### Itinerary

- Co tao/list/detail itinerary.
- Co add destination vao itinerary.
- Co chan add trung o muc service/man hinh hien tai.
- Counter `checkInCount` hien dang duoc dung nhu so luong itinerary vi chua co module check-in that.

### Notification

- Notification doc theo `receiverId`.
- Home icon notification co badge realtime unread count.
- Notification co mark read / mark all as read.
- Co ho tro target de bam thong bao den destination/review lien quan neu co du lieu.

### Profile

- Profile doc realtime theo current user.
- Thong tin ca nhan dong theo Firestore/Auth.
- Cac chi so:
  - danh gia
  - lich trinh
  - yeu thich
- Bam so danh gia -> mo danh sach danh gia cua user.
- Bam item danh gia -> mo destination detail neu destination con `published`.
- Bam lich trinh/yeu thich -> mo man hinh tuong ung.

### Admin

- Admin Dashboard co thong ke tu service.
- Cac card so lieu tren Dashboard bam duoc:
  - Nguoi dung -> Admin User List
  - Dia danh -> Admin Destination List
  - Bao cao cho -> Admin Report List
  - Danh gia -> Admin Review Reply
- Admin User Management:
  - list user
  - khoa/mo khoa user
  - chinh role
  - chan admin tu khoa/ha quyen chinh minh
  - tao staff profile dua tren UID Firebase Auth co san

### GPS va SQLite

- GPS nearby co fallback khi user tu choi quyen vi tri.
- SQLite dung cho search history/recent data.
- App khong nen crash khi khong co GPS hoac khong cap quyen vi tri.

## 3. Nhung phan chua chac / de dev chinh kiem tra sau

Day la cac phan nen de dev chinh kiem soat, khong giao code lon cho 2 ban moi neu chua ro.

- Firebase Security Rules:
  - Hien code da xu ly role o app/service.
  - Rules can duoc sieu chat sau khi schema on dinh.
- Phone Auth:
  - Can kiem tra Phone provider, test number, SMS region policy, quota/billing.
  - Reset password bang phone chi dung neu user da link phone provider that.
- Email verification:
  - Hien app van cho login khi email chua verified va hien thong bao.
  - Neu muon bat buoc verified moi vao app thi dev chinh quyet dinh sau.
- Check-in:
  - Chua co module check-in that.
  - Hien `checkInCount` dang duoc dung nhu itinerary count.
  - Check-in that nen la module rieng: user xac nhan da den dia danh, co timestamp/location tuy nghiep vu.
- Firebase Storage:
  - Dependency con trong project.
  - Neu chua co bucket/plan thi image upload se loi; hien co the dung `imageUrl` nhap link.
- Text mojibake:
  - Mot so text tieng Viet trong source dang bi loi ma hoa hien thi.
  - Chua nen sua dong loat neu dang gap deadline; co the giao QA note lai.
- Build warnings:
  - `flutter analyze` con cac info deprecated cu nhu `withOpacity`, RadioListTile groupValue.
  - Khong phai loi build.

## 4. Firestore collections dang dung

Nen giu ten collection nay de tranh vo service:

- `users`
- `destinations`
- `categories`
- `reviews`
- `reports`
- `favorites`
- `itineraries`
- `notifications`
- `bannedWords` neu co dung loc tu cam

Field quan trong trong `users/{uid}`:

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

Field quan trong trong `destinations/{id}`:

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

## 5. Huong dan setup cho dev moi

### Clone project

```bash
git clone https://github.com/tanhung-05/travel-app-nhom7.git
cd travel-app-nhom7
```

Neu folder repo that tren may co ten khac thi vao dung folder co `pubspec.yaml`.

### Lay code moi nhat

```bash
git checkout main
git pull origin main
flutter pub get
```

### Kiem tra may co thiet bi

```bash
flutter devices
```

### Chay app

```bash
flutter run -d <device_id>
```

### Build test

```bash
flutter analyze
flutter build apk --debug
```

Neu may Windows bi day o C hoac build cham, dev chinh dang dung cache Gradle o E:

```powershell
$env:GRADLE_USER_HOME='E:\gradle-cache'
flutter build apk --debug
```

## 6. Cach lam viec tren GitHub de it loi

Quy tac chung:

- Khong code truc tiep tren `main`.
- Moi viec tao branch rieng.
- Truoc khi code phai `git pull`.
- Mot branch chi lam mot nhom viec nho.
- Khong sua cung mot file voi nguoi khac neu khong can.
- Khong commit `build/`, `.dart_tool/`, file APK, cache, keystore.
- Khong sua `google-services.json` neu khong duoc giao.
- Khong xoa Firebase dependency neu khong duoc dev chinh dong y.

### Quy trinh moi lan lam viec

```bash
git checkout main
git pull origin main
git checkout -b ten-branch-cua-minh
flutter pub get
```

Lam xong:

```bash
dart format <cac_file_da_sua>
flutter analyze
flutter build apk --debug
git status
git add <cac_file_da_sua>
git commit -m "noi dung commit ngan gon"
git push -u origin ten-branch-cua-minh
```

Sau do tao Pull Request tren GitHub, khong tu merge neu chua co dev chinh review.

### Cach dat ten branch

```text
qa/user-flow-checklist
qa/admin-flow-checklist
fix/ui-text-profile
fix/empty-state-favorites
docs/team-handoff
```

### Cach commit message

Dung dang ngan gon:

```text
docs: add team handoff checklist
test: add user flow qa notes
fix: improve profile empty state text
fix: update admin user validation
```

### Khi bi conflict

Dung quy trinh:

```bash
git checkout main
git pull origin main
git checkout ten-branch-cua-minh
git merge main
```

Neu conflict:

- Dung lai, doc file conflict ky.
- Khong chon "accept all incoming/current" neu khong hieu.
- Bao dev chinh neu conflict o file logic nhu service/model/route.
- Sau khi resolve:

```bash
dart format <file_conflict_da_sua>
flutter analyze
git add <file_conflict_da_sua>
git commit -m "chore: resolve merge conflict"
git push
```

## 7. Phan viec de it xung dot

Khuyen nghi: 2 ban kia test truoc trong 1 vong, chua code logic lon. Dev chinh giu service/model/rules. Cach nay it gay vo app nhat.

### Dev 1 - QA User Flow va Profile/Favorites/Search

Pham vi:

- Khong sua service.
- Khong sua model.
- Khong sua Firebase config.
- Neu can code, chi sua text/empty state trong cac file duoc giao sau khi bao dev chinh.

Man hinh can test:

- Login/Register/Forgot Password/OTP
- Home
- Search/Search Results
- Destination Detail
- Write Review
- Review List
- Favorites
- Itinerary List/Detail
- Profile
- My Reviews
- Notification

Checklist test:

- User login email dung -> vao main shell.
- User login phone/password dung -> vao main shell neu Firestore phone da dung.
- User locked -> khong vao app.
- Home co bottom tab.
- Bam avatar Home -> sang tab Profile, van co bottom tab.
- Bam search Home -> sang tab Search, van co bottom tab.
- Search theo name/province/region/category.
- Search history khong crash.
- Destination hidden/deleted khong hien phia user.
- ImageUrl rong/sai link khong crash.
- Favorite/unfavorite cap nhat Favorites.
- Favorites empty bam Kham pha -> sang tab Search, khong ve login.
- Da review destination roi -> khong tao review trung.
- Review 1-2 sao bat comment.
- Like/dislike review hoat dong.
- User khong report review cua minh.
- Profile stat danh gia/lich trinh/yeu thich bam duoc.
- Notification unread badge cap nhat.

Output Dev 1 nen nop:

- File docs: `QA_USER_FLOW_NOTES.md`
- Ghi theo format:

```text
Man hinh:
Tai khoan test:
Buoc test:
Ket qua mong doi:
Ket qua thuc te:
Screenshot/log neu co:
Muc do: blocker | high | medium | low
```

### Dev 2 - QA Admin/Staff Flow va Firebase Data

Pham vi:

- Khong sua AuthService, DestinationService, ReviewService neu chua hoi dev chinh.
- Khong sua rules neu chua co yeu cau.
- Co the kiem tra data tren Firebase Console va ghi note.

Man hinh can test:

- Admin Dashboard
- Admin Destination List/Add/Edit
- Admin User List
- Admin Add Staff
- Admin Lock/Role User
- Admin Report List/Detail
- Admin Review Reply
- Staff Home
- Staff destination management neu co

Checklist test:

- Admin login dung -> vao Admin Dashboard.
- Staff login dung -> vao Staff Home.
- Admin dashboard card bam dung route.
- Admin khong tu khoa chinh minh.
- Admin khong tu ha quyen minh.
- Add destination co `status = published` thi user thay.
- Hide destination thi user khong thay.
- Unhide/publish destination thi user thay lai.
- Soft delete thi khong hien trong user.
- Admin add staff profile dung UID Auth.
- Report pending -> xu ly resolve/dismiss.
- Review hidden co badge.
- Review hidden khong reply duoc.
- Review da reply khong reply lan 2.
- Permission denied Firebase thi app khong crash, co thong bao ro.

Firebase data can doi chieu:

- `users/{uid}` document ID trung Firebase Auth UID.
- `role/status` dung lowercase.
- `email` lowercase.
- `phone` dung `+84...`.
- `destinations.status` chi dung `published/hidden/deleted`.
- `categories.isActive = true` de hien tren Home/Search.

Output Dev 2 nen nop:

- File docs: `QA_ADMIN_FIREBASE_NOTES.md`
- Ghi ro loi Firebase la rule, provider, data field hay code.

## 8. Viec nen de dev chinh lam

Day la cac viec de ban dev chinh lam tiep, vi anh huong logic/rules nhieu:

- Chot Security Rules Firestore.
- Quyet dinh co bat buoc email verified moi login khong.
- Quyet dinh nghiep vu check-in that.
- Chot Storage upload hay chi dung imageUrl.
- Chot format text tieng Viet va sua mojibake dong loat.
- Refactor deprecated warnings neu co thoi gian.
- Kiem tra phone OTP voi Firebase provider/test number.
- Review/merge PR cua 2 dev kia.

## 9. De xuat lich lam viec

### Ngay 1

- Dev chinh push code nen tang moi nhat.
- Dev 1 test user flow va ghi `QA_USER_FLOW_NOTES.md`.
- Dev 2 test admin/staff/Firebase data va ghi `QA_ADMIN_FIREBASE_NOTES.md`.

### Ngay 2

- Dev chinh doc QA notes, gom loi theo muc do.
- Neu loi nho UI/text/empty state:
  - giao Dev 1 sua user-side file rieng.
  - giao Dev 2 sua admin-side file rieng.
- Neu loi service/model/rules:
  - dev chinh tu sua.

### Ngay 3

- Ca nhom test lai.
- Dev chinh chot Firebase rules va data mau.
- Build APK debug de demo.

## 10. Checklist cho dev chinh truoc khi giao viec

- [ ] Commit/push code hien tai len `main`.
- [ ] Dam bao `.gitignore` khong commit `build/`, `.dart_tool/`, APK.
- [ ] Tao 2 branch mau hoac huong dan 2 ban tao branch rieng.
- [ ] Tao tai khoan Firebase Auth test:
  - admin
  - staff
  - user
- [ ] Kiem tra Firestore `users/{uid}` co role/status dung.
- [ ] Tao it nhat 3 destinations `published`.
- [ ] Tao 1 destination `hidden` de test.
- [ ] Tao categories `isActive = true`.
- [ ] Tao phone test trong Firebase Phone Auth neu test OTP.
- [ ] Gui file nay cho 2 dev.

## 11. Lenh commit/push goi y cho file nay

```bash
git add TEAM_HANDOFF.md
git commit -m "docs: add team handoff and qa plan"
git push
```

Neu commit ca nhung sua doi code truoc do:

```bash
git add .
git commit -m "chore: stabilize app foundation and add team handoff"
git push
```

