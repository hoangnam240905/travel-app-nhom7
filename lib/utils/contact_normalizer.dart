class ContactNormalizer {
  ContactNormalizer._();

  static final RegExp _emailPattern = RegExp(
    r'^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$',
    caseSensitive: false,
  );

  static final RegExp _vietnamPhonePattern = RegExp(r'^\+84\d{9,10}$');

  static String normalizeEmail(String value) {
    return value.trim().toLowerCase();
  }

  static bool isValidEmail(String value) {
    return _emailPattern.hasMatch(normalizeEmail(value));
  }

  static String? emailError(String? value) {
    final email = normalizeEmail(value ?? '');
    if (email.isEmpty) return 'Vui lòng nhập email';
    if (!isValidEmail(email)) return 'Email không hợp lệ';
    return null;
  }

  static String normalizeVietnamPhone(String value) {
    var phone = value.trim();
    phone = phone.replaceAll(RegExp(r'[\s().-]'), '');

    if (phone.startsWith('00')) {
      phone = '+${phone.substring(2)}';
    }
    if (phone.startsWith('0')) {
      phone = '+84${phone.substring(1)}';
    } else if (phone.startsWith('84')) {
      phone = '+$phone';
    }

    return phone;
  }

  static bool isValidVietnamPhone(String value) {
    return _vietnamPhonePattern.hasMatch(normalizeVietnamPhone(value));
  }

  static String? vietnamPhoneError(String? value, {bool required = true}) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) return required ? 'Vui lòng nhập số điện thoại' : null;
    final phone = normalizeVietnamPhone(raw);
    if (!phone.startsWith('+84')) {
      return 'Số điện thoại phải dùng mã Việt Nam +84';
    }
    if (!_vietnamPhonePattern.hasMatch(phone)) {
      return 'Số điện thoại phải có dạng +84xxxxxxxxx hoặc 0xxxxxxxxx';
    }
    return null;
  }

  static List<String> phoneLookupCandidates(String value) {
    final normalized = normalizeVietnamPhone(value);
    final candidates = <String>{value.trim(), normalized};
    if (normalized.startsWith('+84')) {
      final national = '0${normalized.substring(3)}';
      candidates.add(national);
      candidates.add(normalized.substring(1));
    }
    candidates.removeWhere((candidate) => candidate.isEmpty);
    return candidates.toList();
  }
}
