import '../models/report_model.dart';

List<ReportModel> getMockReports() {
  return [
    ReportModel(
      id: 'r1',
      userId: 'u1',
      userName: 'Nguyễn Văn A',
      targetId: 'rev1',
      targetType: 'review',
      reason: 'Ngôn từ không phù hợp',
      description: 'Đánh giá này có chứa lời lẽ xúc phạm người khác.',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      status: 'pending',
    ),
    ReportModel(
      id: 'r2',
      userId: 'u2',
      userName: 'Trần Thị B',
      targetId: 'dest1',
      targetType: 'destination',
      reason: 'Thông tin sai lệch',
      description: 'Giá vé đã thay đổi nhưng trên app vẫn để giá cũ.',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      status: 'resolved',
    ),
    ReportModel(
      id: 'r3',
      userId: 'u3',
      userName: 'Lê Văn C',
      targetId: 'rev2',
      targetType: 'review',
      reason: 'Spam/Quảng cáo',
      description: 'Người này liên tục comment quảng cáo link trang web khác.',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      status: 'dismissed',
    ),
  ];
}
