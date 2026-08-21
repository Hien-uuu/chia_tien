import 'dart:async';
import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

/// Hive boxes — mỗi record JSON string keyed by id (Repository pattern datasource).
class HiveLocalStorage {
  HiveLocalStorage._();

  static final HiveLocalStorage instance = HiveLocalStorage._();

  static const _boxMetadata = 'metadata';
  static const _boxProfile = 'local_profile';
  static const _boxGroups = 'groups';
  static const _boxMembers = 'group_members';
  static const _boxGroupInvites = 'group_invites';
  static const _boxExpenses = 'expense_items';
  static const _boxParticipants = 'expense_participants';
  static const _boxPayers = 'expense_payers';
  static const _boxPayments = 'payments_to_leader';
  static const _boxReimbursements = 'treasurer_reimbursements';
  static const _boxFriends = 'friends';
  static const _boxFriendInvites = 'friend_invites';

  bool _ready = false;

  late Box<String> _metadata;
  late Box<String> _profile;
  late Box<String> _groups;
  late Box<String> _members;
  late Box<String> _groupInvites;
  late Box<String> _expenses;
  late Box<String> _participants;
  late Box<String> _payers;
  late Box<String> _payments;
  late Box<String> _reimbursements;
  late Box<String> _friends;
  late Box<String> _friendInvites;

  Future<void> init() async {
    if (_ready) return;
    await Hive.initFlutter();
    _metadata = await Hive.openBox<String>(_boxMetadata);
    _profile = await Hive.openBox<String>(_boxProfile);
    _groups = await Hive.openBox<String>(_boxGroups);
    _members = await Hive.openBox<String>(_boxMembers);
    _groupInvites = await Hive.openBox<String>(_boxGroupInvites);
    _expenses = await Hive.openBox<String>(_boxExpenses);
    _participants = await Hive.openBox<String>(_boxParticipants);
    _payers = await Hive.openBox<String>(_boxPayers);
    _payments = await Hive.openBox<String>(_boxPayments);
    _reimbursements = await Hive.openBox<String>(_boxReimbursements);
    _friends = await Hive.openBox<String>(_boxFriends);
    _friendInvites = await Hive.openBox<String>(_boxFriendInvites);
    _ready = true;
  }

  // --- Metadata ---

  String? getMetadata(String key) => _metadata.get(key);

  Future<void> setMetadata(String key, String value) => _metadata.put(key, value);

  // --- Profile (single row) ---

  Map<String, dynamic>? getProfile() {
    final raw = _profile.get('row');
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> saveProfile(Map<String, dynamic> map) =>
      _profile.put('row', jsonEncode(map));

  // --- Generic helpers ---

  List<Map<String, dynamic>> _allMaps(Box<String> box) {
    return box.values
        .map((raw) => Map<String, dynamic>.from(jsonDecode(raw) as Map))
        .toList();
  }

  Map<String, dynamic>? _getMap(Box<String> box, String id) {
    final raw = box.get(id);
    if (raw == null) return null;
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  Future<void> _putMap(Box<String> box, String id, Map<String, dynamic> map) =>
      box.put(id, jsonEncode(map));

  Future<void> _delete(Box<String> box, String id) => box.delete(id);

  Stream<void> _watchBox(Box<String> box) {
    final c = StreamController<void>.broadcast();
    void emit() {
      if (!c.isClosed) c.add(null);
    }

    c.onListen = () => emit();
    final sub = box.watch().listen((_) => emit());
    c.onCancel = () => sub.cancel();
    return c.stream;
  }

  // --- Groups ---

  List<Map<String, dynamic>> getAllGroups() => _allMaps(_groups);

  Map<String, dynamic>? getGroup(String id) => _getMap(_groups, id);

  Future<void> putGroup(Map<String, dynamic> map) => _putMap(_groups, map['id'] as String, map);

  Stream<List<Map<String, dynamic>>> watchGroups() =>
      _watchBox(_groups).map((_) => getAllGroups());

  // --- Members ---

  List<Map<String, dynamic>> getMembersForGroup(String groupId) =>
      _allMaps(_members).where((m) => m['groupId'] == groupId).toList();

  Future<void> putMember(Map<String, dynamic> map) =>
      _putMap(_members, map['id'] as String, map);

  Stream<List<Map<String, dynamic>>> watchMembersForGroup(String groupId) =>
      _watchBox(_members).map((_) => getMembersForGroup(groupId));

  // --- Group invites ---

  List<Map<String, dynamic>> getGroupInvitesForGroup(String groupId) =>
      _allMaps(_groupInvites).where((m) => m['groupId'] == groupId).toList();

  Map<String, dynamic>? getGroupInvite(String id) => _getMap(_groupInvites, id);

  Future<void> putGroupInvite(Map<String, dynamic> map) =>
      _putMap(_groupInvites, map['id'] as String, map);

  Stream<List<Map<String, dynamic>>> watchGroupInvitesForGroup(String groupId) =>
      _watchBox(_groupInvites).map((_) => getGroupInvitesForGroup(groupId));

  // --- Expenses ---

  List<Map<String, dynamic>> getExpensesForGroup(String groupId) =>
      _allMaps(_expenses).where((e) => e['groupId'] == groupId).toList();

  Map<String, dynamic>? getExpense(String id) => _getMap(_expenses, id);

  Future<void> putExpense(Map<String, dynamic> map) =>
      _putMap(_expenses, map['id'] as String, map);

  // --- Participants ---

  List<Map<String, dynamic>> getParticipantsForExpense(String expenseId) =>
      _allMaps(_participants).where((p) => p['expenseId'] == expenseId).toList();

  List<Map<String, dynamic>> getParticipantsForMember(String memberId) =>
      _allMaps(_participants).where((p) => p['memberId'] == memberId).toList();

  Future<void> putParticipant(Map<String, dynamic> map) =>
      _putMap(_participants, map['id'] as String, map);

  // --- Payers ---

  List<Map<String, dynamic>> getPayersForExpense(String expenseId) =>
      _allMaps(_payers).where((p) => p['expenseId'] == expenseId).toList();

  List<Map<String, dynamic>> getPayersForMember(String memberId) =>
      _allMaps(_payers).where((p) => p['memberId'] == memberId).toList();

  Future<void> putPayer(Map<String, dynamic> map) =>
      _putMap(_payers, map['id'] as String, map);

  // --- Payments ---

  List<Map<String, dynamic>> getPaymentsForGroup(String groupId) =>
      _allMaps(_payments).where((p) => p['groupId'] == groupId).toList();

  // --- Reimbursements ---

  List<Map<String, dynamic>> getReimbursementsForGroup(String groupId) =>
      _allMaps(_reimbursements).where((r) => r['groupId'] == groupId).toList();

  // --- Friends ---

  List<Map<String, dynamic>> getAllFriends() => _allMaps(_friends);

  Map<String, dynamic>? getFriend(String id) => _getMap(_friends, id);

  Future<void> putFriend(Map<String, dynamic> map) =>
      _putMap(_friends, map['id'] as String, map);

  Future<void> deleteFriend(String id) => _delete(_friends, id);

  Stream<List<Map<String, dynamic>>> watchFriends() =>
      _watchBox(_friends).map((_) => getAllFriends());

  // --- Friend invites ---

  List<Map<String, dynamic>> getAllFriendInvites() => _allMaps(_friendInvites);

  Map<String, dynamic>? getFriendInvite(String id) => _getMap(_friendInvites, id);

  Future<void> putFriendInvite(Map<String, dynamic> map) =>
      _putMap(_friendInvites, map['id'] as String, map);

  Future<void> updateFriendInvite(String id, Map<String, dynamic> map) =>
      _putMap(_friendInvites, id, map);

  Stream<List<Map<String, dynamic>>> watchFriendInvites() =>
      _watchBox(_friendInvites).map((_) => getAllFriendInvites());
}
