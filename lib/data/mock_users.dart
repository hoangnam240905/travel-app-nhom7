import '../models/user_model.dart';

List<UserModel> getMockUsers() {
  return [
    const UserModel(
      id: 'u1',
      fullName: 'Nguyễn Văn A',
      email: 'nguyenvana@email.com',
      phone: '0901 234 567',
      role: 'user',
      status: 'active',
      bio: 'Người yêu du lịch & Nhiếp ảnh',
      reviewCount: 15,
      checkInCount: 32,
      likeCount: 120,
    ),
    const UserModel(
      id: 'u2',
      fullName: 'Trần Thị B',
      email: 'tranthib@email.com',
      phone: '0902 345 678',
      role: 'user',
      status: 'active',
      reviewCount: 5,
      checkInCount: 10,
    ),
    const UserModel(
      id: 'u3',
      fullName: 'Lê Văn C (Banned)',
      email: 'levanc@email.com',
      phone: '0903 456 789',
      role: 'user',
      status: 'locked',
      reviewCount: 0,
      checkInCount: 0,
    ),
    const UserModel(
      id: 'admin1',
      fullName: 'Admin System',
      email: 'admin@travelapp.com',
      phone: '0999 999 999',
      role: 'admin',
      status: 'active',
    ),
    const UserModel(
      id: 'staff1',
      fullName: 'Nhân viên hỗ trợ 1',
      email: 'support1@travelapp.com',
      phone: '0988 888 888',
      role: 'staff',
      status: 'active',
    ),
  ];
}
