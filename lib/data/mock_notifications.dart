import '../models/notification_model.dart';

final List<NotificationModel> mockNotifications = [
  NotificationModel(
    id: 'n1',
    title: 'Lê Quang Hải đã thích đánh giá của bạn',
    body:
        'Đánh giá của bạn về Vịnh Hạ Long đã nhận được sự quan tâm từ cộng đồng du lịch.',
    timeAgo: '2 phút trước',
    type: NotificationType.like,
    isRead: false,
  ),
  NotificationModel(
    id: 'n2',
    title: 'Chuyến đi Đà Nẵng của bạn sẽ bắt đầu vào ngày mai',
    body:
        'Hãy chuẩn bị hành trang và kiểm tra lại vé máy bay cho hành trình khám phá thành phố đáng sống.',
    timeAgo: '1 giờ trước',
    type: NotificationType.trip,
    isRead: false,
  ),
  NotificationModel(
    id: 'n3',
    title: 'Gợi ý địa điểm: Thác Bản Giốc',
    body:
        'Khám phá vẻ đẹp hùng vĩ của thác nước lớn nhất Việt Nam mùa này.',
    timeAgo: '1 ngày trước',
    type: NotificationType.suggestion,
    isRead: true,
    imageUrl:
        'https://images.unsplash.com/photo-1540202404-d0c7fe46a087?w=600',
  ),
  NotificationModel(
    id: 'n4',
    title: 'Hội An lên đèn lồng rực rỡ tháng này',
    body:
        'Festival đèn lồng Hội An tháng này hứa hẹn sẽ rực rỡ hơn bao giờ hết. Đừng bỏ lỡ!',
    timeAgo: '2 ngày trước',
    type: NotificationType.suggestion,
    isRead: true,
    imageUrl:
        'https://images.unsplash.com/photo-1559592413-7cec4d0cae2b?w=600',
  ),
  NotificationModel(
    id: 'n5',
    title: 'Cập nhật ứng dụng mới',
    body:
        'Phiên bản mới có thêm tính năng lên kế hoạch hành trình thông minh. Hãy cập nhật ngay!',
    timeAgo: '3 ngày trước',
    type: NotificationType.system,
    isRead: true,
  ),
];
