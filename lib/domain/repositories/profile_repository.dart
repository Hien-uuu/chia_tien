import 'package:chia_tien/domain/entities/friend_entity.dart';

abstract class ProfileRepository {
  Future<void> ensureLocalProfile();
  Future<LocalProfileEntity?> getLocalProfile();
  Future<bool> isProfileComplete();
  Future<void> saveLocalProfile({
    required String displayName,
    String? phone,
    String? email,
    String? qrNoteUri,
  });
}
