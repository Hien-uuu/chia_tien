import 'package:chia_tien/core/constants/app_constants.dart';
import 'package:chia_tien/data/datasources/local/hive_local_storage.dart';
import 'package:chia_tien/domain/entities/friend_entity.dart';
import 'package:chia_tien/domain/repositories/profile_repository.dart';

class HiveProfileRepository implements ProfileRepository {
  HiveProfileRepository(this._storage);

  final HiveLocalStorage _storage;

  @override
  Future<void> ensureLocalProfile() async {
    if (_storage.getProfile() != null) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    await _storage.saveProfile(
      LocalProfileEntity(
        id: AppConstants.localProfileId,
        displayName: '',
        updatedAt: now,
      ).toMap(),
    );
  }

  @override
  Future<LocalProfileEntity?> getLocalProfile() async {
    final map = _storage.getProfile();
    if (map == null) return null;
    return LocalProfileEntity.fromMap(map);
  }

  @override
  Future<bool> isProfileComplete() async {
    final p = await getLocalProfile();
    return p?.isComplete ?? false;
  }

  @override
  Future<void> saveLocalProfile({
    required String displayName,
    String? phone,
    String? email,
    String? qrNoteUri,
  }) async {
    await ensureLocalProfile();
    final existing = await getLocalProfile();
    final now = DateTime.now().millisecondsSinceEpoch;
    await _storage.saveProfile(
      LocalProfileEntity(
        id: AppConstants.localProfileId,
        displayName: displayName.trim(),
        avatarUri: existing?.avatarUri,
        deviceLabel: existing?.deviceLabel,
        phone: phone?.trim().isEmpty == true ? null : phone?.trim(),
        email: email?.trim().isEmpty == true ? null : email?.trim(),
        qrNoteUri: qrNoteUri?.trim().isEmpty == true ? null : qrNoteUri?.trim(),
        updatedAt: now,
      ).toMap(),
    );
  }
}
