import 'dart:convert';

import 'package:chia_tien/core/constants/app_constants.dart';

/// Thẻ thông tin cá nhân — mã hóa chung toàn app (không theo từng người).
class ProfileCardPayload {
  const ProfileCardPayload({
    required this.displayName,
    required this.devicePublicId,
    this.phone,
    this.email,
    this.qrNoteUri,
  });

  final String displayName;
  final String devicePublicId;
  final String? phone;
  final String? email;
  final String? qrNoteUri;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'v': 1,
        'displayName': displayName,
        'devicePublicId': devicePublicId,
        if (phone != null && phone!.isNotEmpty) 'phone': phone,
        if (email != null && email!.isNotEmpty) 'email': email,
        if (qrNoteUri != null && qrNoteUri!.isNotEmpty) 'qrNoteUri': qrNoteUri,
      };

  factory ProfileCardPayload.fromJson(Map<String, dynamic> json) =>
      ProfileCardPayload(
        displayName: json['displayName'] as String? ?? '',
        devicePublicId: json['devicePublicId'] as String? ?? '',
        phone: json['phone'] as String?,
        email: json['email'] as String?,
        qrNoteUri: json['qrNoteUri'] as String?,
      );
}

class ProfileCardCodec {
  ProfileCardCodec._();

  static List<int> get _keyBytes => utf8.encode(AppConstants.profileCardAppKey);

  static String encode(ProfileCardPayload payload) {
    final plain = utf8.encode(jsonEncode(payload.toJson()));
    final cipher = _xor(plain, _keyBytes);
    return base64Url.encode(cipher);
  }

  static ProfileCardPayload? decode(String encoded) {
    try {
      final t = encoded.trim();
      if (t.isEmpty) return null;
      final cipher = base64Url.decode(t);
      final plain = _xor(cipher, _keyBytes);
      final json = jsonDecode(utf8.decode(plain));
      if (json is! Map<String, dynamic>) return null;
      final card = ProfileCardPayload.fromJson(json);
      if (card.displayName.trim().isEmpty) return null;
      if (card.devicePublicId.trim().isEmpty) return null;
      return card;
    } catch (_) {
      return null;
    }
  }

  static List<int> _xor(List<int> data, List<int> key) {
    if (key.isEmpty) return data;
    return List<int>.generate(
      data.length,
      (i) => data[i] ^ key[i % key.length],
    );
  }
}
