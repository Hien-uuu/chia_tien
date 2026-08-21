import 'dart:convert';
import 'dart:io';

import 'package:chia_tien/data/share/share_bundle.dart';
import 'package:chia_tien/domain/entities/view_session.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Cache snapshot read-only — không ghi vào Hive nhóm chính.
class ShareViewStore {
  ShareViewStore._();

  static const _uuid = Uuid();
  static const _indexFileName = 'index.json';

  static Future<Directory> _rootDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'share_views'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static Future<List<ViewSession>> listSessions() async {
    final index = await _readIndex();
    return index.map(ViewSession.fromIndexJson).toList()
      ..sort((a, b) => b.exportedAt.compareTo(a.exportedAt));
  }

  static Future<ViewSession?> getSession(String snapshotId) async {
    final all = await listSessions();
    for (final s in all) {
      if (s.snapshotId == snapshotId) return s;
    }
    return null;
  }

  static Future<ViewSession> saveBundle(ShareBundle bundle) async {
    final root = await _rootDir();
    final snapshotId = _uuid.v4();
    final file = File(p.join(root.path, '$snapshotId.json'));
    await file.writeAsString(jsonEncode(bundle.toJson()));

    final session = ViewSession(
      snapshotId: snapshotId,
      groupId: bundle.groupId,
      groupTitle: bundle.groupTitle,
      exportedAt: bundle.exportedAt,
      hostDisplayName: bundle.exportedBy['displayName'] as String? ?? '',
      groupVersion: bundle.groupVersion,
      bundleFilePath: file.path,
    );

    final index = await _readIndex();
    index.insert(0, session.toIndexJson());
    await _writeIndex(index);
    return session;
  }

  static Future<void> updateSession(ViewSession session) async {
    final index = await _readIndex();
    final i = index.indexWhere((e) => e['snapshotId'] == session.snapshotId);
    if (i < 0) return;
    index[i] = session.toIndexJson();
    await _writeIndex(index);
  }

  static Future<ShareBundle?> loadBundle(ViewSession session) async {
    final file = File(session.bundleFilePath);
    if (!await file.exists()) return null;
    return ShareBundle.fromJson(
      jsonDecode(await file.readAsString()) as Map<String, dynamic>,
    );
  }

  static Future<void> removeSession(String snapshotId) async {
    final index = await _readIndex();
    final entry = index.cast<Map<String, dynamic>?>().firstWhere(
          (e) => e!['snapshotId'] == snapshotId,
          orElse: () => null,
        );
    if (entry != null) {
      final path = entry['bundleFilePath'] as String?;
      if (path != null) {
        final file = File(path);
        if (await file.exists()) await file.delete();
      }
      index.removeWhere((e) => e['snapshotId'] == snapshotId);
      await _writeIndex(index);
    }
  }

  static Future<List<Map<String, dynamic>>> _readIndex() async {
    final root = await _rootDir();
    final file = File(p.join(root.path, _indexFileName));
    if (!await file.exists()) return <Map<String, dynamic>>[];
    final raw = await file.readAsString();
    if (raw.trim().isEmpty) return <Map<String, dynamic>>[];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return <Map<String, dynamic>>[];
    return decoded
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static Future<void> _writeIndex(List<Map<String, dynamic>> rows) async {
    final root = await _rootDir();
    final file = File(p.join(root.path, _indexFileName));
    await file.writeAsString(jsonEncode(rows));
  }
}
