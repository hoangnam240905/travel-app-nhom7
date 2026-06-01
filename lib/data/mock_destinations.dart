import '../models/destination_model.dart';

final List<DestinationModel> mockDestinations = [
  DestinationModel(
    id: '1',
    name: 'Vịnh Hạ Long',
    location: 'Thành phố Hạ Long, Quảng Ninh, Việt Nam',
    province: 'Quảng Ninh',
    region: 'Miền Bắc',
    category: 'Biển đảo',
    imageUrl:
        'https://images.unsplash.com/photo-1528360983277-13d401cdc186?w=800',
    rating: 4.8,
    reviewCount: 1200,
    description:
        'Vịnh Hạ Long là một kỳ quan thiên nhiên thế giới nằm ở vùng Đông Bắc Việt Nam. '
        'Được UNESCO công nhận là Di sản Thiên nhiên Thế giới, vịnh có hơn 1.600 hòn đảo '
        'đá vôi kỳ vĩ nhô lên từ mặt biển ngọc bích. Đây là điểm đến lý tưởng cho các '
        'hoạt động ngắm cảnh, chèo thuyền kayak và tham quan hang động.',
    distance: '150km',
    transport: 'Xe khách',
    duration: '3h 30p',
    estimatedCost: '500k - 1tr',
    isFavorite: true,
    galleryImages: [
      'https://images.unsplash.com/photo-1528360983277-13d401cdc186?w=400',
      'https://images.unsplash.com/photo-1573408301185-9519f94816c8?w=400',
    ],
    reviews: [
      ReviewModel(
        id: 'r1',
        userName: 'Minh Anh',
        avatarUrl: 'https://i.pravatar.cc/100?img=1',
        rating: 5.0,
        comment:
            'Cảnh sắc tuyệt vời, dịch vụ tàu tham quan vịnh rất chuyên nghiệp. Nhất định sẽ quay lại!',
        timeAgo: '2 ngày trước',
      ),
      ReviewModel(
        id: 'r2',
        userName: 'Trung Kiên',
        avatarUrl: 'https://i.pravatar.cc/100?img=2',
        rating: 4.0,
        comment:
            'Không gian rộng lớn và hùng vĩ. Một trải nghiệm đáng giá cho kỳ nghỉ gia đình.',
        timeAgo: '1 tuần trước',
      ),
    ],
  ),
  DestinationModel(
    id: '2',
    name: 'Bãi Sao, Phú Quốc',
    location: 'Kiên Giang, Việt Nam',
    province: 'Kiên Giang',
    region: 'Miền Nam',
    category: 'Biển đảo',
    imageUrl:
        'https://images.unsplash.com/photo-1616675032523-fc748a23a39d?w=800',
    rating: 4.9,
    reviewCount: 856,
    description:
        'Bãi Sao là một trong những bãi biển đẹp nhất Phú Quốc với bãi cát trắng mịn, '
        'nước biển trong vắt màu ngọc lam. Đây là thiên đường nghỉ dưỡng lý tưởng.',
    distance: '900km',
    transport: 'Máy bay',
    duration: '1h 30p',
    estimatedCost: '2tr - 5tr',
    isFavorite: false,
    galleryImages: [
      'https://images.unsplash.com/photo-1616675032523-fc748a23a39d?w=400',
    ],
    reviews: [],
  ),
  DestinationModel(
    id: '3',
    name: 'Phố cổ Hội An',
    location: 'Quảng Nam, Việt Nam',
    province: 'Quảng Nam',
    region: 'Miền Trung',
    category: 'Di tích',
    imageUrl:
        'https://images.unsplash.com/photo-1559592413-7cec4d0cae2b?w=800',
    rating: 4.7,
    reviewCount: 2100,
    description:
        'Phố cổ Hội An là đô thị cổ được bảo tồn tốt nhất Đông Nam Á. Kiến trúc '
        'đặc trưng với những ngôi nhà cổ có mái ngói rêu phong, những chiếc đèn lồng '
        'rực rỡ sắc màu tạo nên vẻ đẹp huyền ảo vào ban đêm.',
    distance: '800km',
    transport: 'Máy bay',
    duration: '1h 15p',
    estimatedCost: '1tr - 3tr',
    isFavorite: true,
    galleryImages: [
      'https://images.unsplash.com/photo-1559592413-7cec4d0cae2b?w=400',
    ],
    reviews: [],
  ),
  DestinationModel(
    id: '4',
    name: 'Tràng An, Ninh Bình',
    location: 'Hoa Lư, Ninh Bình, Việt Nam',
    province: 'Ninh Bình',
    region: 'Miền Bắc',
    category: 'Núi rừng',
    imageUrl:
        'https://images.unsplash.com/photo-1578922746465-3a80a228f223?w=800',
    rating: 4.8,
    reviewCount: 1800,
    description:
        'Tràng An là quần thể danh thắng kỳ vĩ với hệ thống núi đá vôi, hồ nước, '
        'hang động và thung lũng ngập nước. Hành trình chèo thuyền qua các hang động '
        'mang lại trải nghiệm thiên nhiên độc đáo.',
    distance: '100km',
    transport: 'Xe máy / Xe khách',
    duration: '2h',
    estimatedCost: '300k - 800k',
    isFavorite: false,
    galleryImages: [],
    reviews: [],
  ),
  DestinationModel(
    id: '5',
    name: 'Bản Cát Cát, Sapa',
    location: 'Sa Pa, Lào Cai, Việt Nam',
    province: 'Lào Cai',
    region: 'Miền Bắc',
    category: 'Núi rừng',
    imageUrl:
        'https://images.unsplash.com/photo-1509803874385-db7c23652552?w=800',
    rating: 4.9,
    reviewCount: 2500,
    description:
        'Cảnh quan hùng vĩ và văn hóa đặc sắc của đồng bào dân tộc H\'Mông. '
        'Ruộng bậc thang uốn lượn trên sườn núi tạo nên bức tranh thiên nhiên tuyệt đẹp.',
    distance: '350km',
    transport: 'Tàu hỏa / Xe khách',
    duration: '6h',
    estimatedCost: '500k - 1.5tr',
    isFavorite: true,
    galleryImages: [],
    reviews: [],
  ),
  DestinationModel(
    id: '6',
    name: 'Cầu Vàng, Bà Nà Hills',
    location: 'Hoà Ninh, Hoà Vang, Đà Nẵng',
    province: 'Đà Nẵng',
    region: 'Miền Trung',
    category: 'Di tích',
    imageUrl:
        'https://images.unsplash.com/photo-1556760544-74068565f05c?w=800',
    rating: 4.8,
    reviewCount: 3200,
    description:
        'Cầu Vàng nằm trên đỉnh Bà Nà Hills, được đỡ bởi hai bàn tay đá khổng lồ. '
        'Đây là công trình kiến trúc ấn tượng thu hút hàng triệu du khách mỗi năm.',
    distance: '960km',
    transport: 'Máy bay',
    duration: '1h 20p',
    estimatedCost: '1.5tr - 3tr',
    isFavorite: false,
    galleryImages: [],
    reviews: [],
  ),
  DestinationModel(
    id: '7',
    name: 'Ngũ Hành Sơn',
    location: 'Hoà Hải, Ngũ Hành Sơn, Đà Nẵng',
    province: 'Đà Nẵng',
    region: 'Miền Trung',
    category: 'Di tích',
    imageUrl:
        'https://images.unsplash.com/photo-1599571234909-29ed5d1321d6?w=800',
    rating: 4.7,
    reviewCount: 850,
    description:
        'Ngũ Hành Sơn là quần thể danh thắng gồm 5 ngọn núi đá vôi và cẩm thạch, '
        'nơi có nhiều hang động và chùa chiền cổ kính.',
    distance: '960km',
    transport: 'Máy bay',
    duration: '1h 20p',
    estimatedCost: '1.5tr - 3tr',
    isFavorite: false,
    galleryImages: [],
    reviews: [],
  ),
  DestinationModel(
    id: '8',
    name: 'Biển Mỹ Khê',
    location: 'Phước Mỹ, Sơn Trà, Đà Nẵng',
    province: 'Đà Nẵng',
    region: 'Miền Trung',
    category: 'Biển đảo',
    imageUrl:
        'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800',
    rating: 4.9,
    reviewCount: 3500,
    description:
        'Biển Mỹ Khê là một trong những bãi biển đẹp nhất hành tinh theo bình chọn '
        'của tạp chí Forbes. Bãi biển dài hơn 900m với sóng biển vừa phải, lý tưởng '
        'cho các hoạt động bơi lội và thể thao nước.',
    distance: '960km',
    transport: 'Máy bay',
    duration: '1h 20p',
    estimatedCost: '1.5tr - 3tr',
    isFavorite: true,
    galleryImages: [],
    reviews: [],
  ),
  DestinationModel(
    id: '9',
    name: 'Mù Cang Chải',
    location: 'Mù Cang Chải, Yên Bái, Việt Nam',
    province: 'Yên Bái',
    region: 'Miền Bắc',
    category: 'Núi rừng',
    imageUrl:
        'https://images.unsplash.com/photo-1596401057633-54a8e0f4e571?w=800',
    rating: 4.9,
    reviewCount: 1100,
    description:
        'Mù Cang Chải nổi tiếng với những thửa ruộng bậc thang vàng óng vào mùa lúa chín. '
        'Cảnh sắc hùng vĩ của núi rừng Tây Bắc khiến nơi đây trở thành thiên đường '
        'cho nhiếp ảnh gia và người yêu thiên nhiên.',
    distance: '300km',
    transport: 'Xe máy / Xe khách',
    duration: '5h',
    estimatedCost: '400k - 1tr',
    isFavorite: false,
    galleryImages: [],
    reviews: [],
  ),
];

List<DestinationModel> getDestinationsByRegion(String region) {
  return mockDestinations.where((d) => d.region == region).toList();
}

List<DestinationModel> getDestinationsByCategory(String category) {
  return mockDestinations.where((d) => d.category == category).toList();
}

List<DestinationModel> getFavoriteDestinations() {
  return mockDestinations.where((d) => d.isFavorite).toList();
}

List<DestinationModel> searchDestinations(String query) {
  final q = query.toLowerCase();
  return mockDestinations.where((d) {
    return d.name.toLowerCase().contains(q) ||
        d.province.toLowerCase().contains(q) ||
        d.location.toLowerCase().contains(q) ||
        d.category.toLowerCase().contains(q);
  }).toList();
}

List<DestinationModel> getNearbyDestinations() {
  return mockDestinations.take(4).toList();
}

List<DestinationModel> getTopRatedDestinations() {
  final sorted = List<DestinationModel>.from(mockDestinations);
  sorted.sort((a, b) => b.rating.compareTo(a.rating));
  return sorted.take(5).toList();
}
