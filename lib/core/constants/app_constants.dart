/// Hằng số toàn app.
abstract final class AppConstants {
  AppConstants._();

  static const String localProfileId = 'local_profile';
  static const String metadataSchemaVersion = 'schema_version';
  static const String metadataDevicePublicId = 'device_public_id';
  static const String metadataLocalFriendId = 'local_friend_id';

  /// Khóa mã hóa chung thẻ QR thông tin cá nhân (obfuscation app-wide).
  static const String profileCardAppKey =
      'chia_tien_profile_card_v1_shared_key';

  static const String roleOwner = 'owner';
  static const String roleMember = 'member';
  static const String acceptanceAccepted = 'accepted';
  static const String paymentConfirmed = 'confirmed';
  static const String paymentReported = 'reported';
}
