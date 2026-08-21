import 'package:chia_tien/core/constants/app_constants.dart';
import 'package:chia_tien/data/datasources/local/hive_local_storage.dart';
import 'package:chia_tien/domain/entities/expense_entity.dart';
import 'package:chia_tien/domain/repositories/expense_repository.dart';
import 'package:chia_tien/domain/repositories/group_repository.dart';
import 'package:chia_tien/domain/repositories/ledger_repository.dart';
import 'package:uuid/uuid.dart';

class HiveExpenseRepository implements ExpenseRepository {
  HiveExpenseRepository(
    this._storage,
    this._ledger,
    this._groups,
  );

  final HiveLocalStorage _storage;
  final LedgerRepository _ledger;
  final GroupRepository _groups;
  static const _uuid = Uuid();

  @override
  Future<void> createEqualSplitExpense({
    required String groupId,
    required String title,
    required int amountTotal,
    required List<ExpensePayerLineInput> payers,
    required List<String> participantMemberIds,
    String? category,
    String? note,
  }) async {
    if (amountTotal <= 0) {
      throw ArgumentError('Số tiền phải lớn hơn 0.');
    }
    if (payers.isEmpty) {
      throw ArgumentError('Cần ít nhất một người trả.');
    }
    final t = title.trim().isEmpty ? 'Chi tiêu' : title.trim();
    final creator = await _ledger.resolveViewerMemberId(groupId);
    if (creator == null) {
      throw StateError('Không xác định được thành viên thao tác.');
    }

    final members = _storage.getMembersForGroup(groupId);
    final active = members.where((m) => m['leftAt'] == null).toList();
    if (active.isEmpty) {
      throw StateError('Nhóm không có thành viên hoạt động.');
    }
    final activeIds = active.map((m) => m['id'] as String).toSet();

    var sum = 0;
    final seen = <String>{};
    for (final p in payers) {
      if (p.amount <= 0) {
        throw ArgumentError('Mỗi người trả phải có số tiền lớn hơn 0.');
      }
      if (!activeIds.contains(p.memberId)) {
        throw StateError('Người trả không thuộc nhóm hoặc đã rời nhóm.');
      }
      if (seen.contains(p.memberId)) {
        throw ArgumentError('Cùng một thành viên không được lặp trong danh sách trả.');
      }
      seen.add(p.memberId);
      sum += p.amount;
    }
    if (sum != amountTotal) {
      throw ArgumentError(
        'Tổng tiền các người trả ($sum đ) phải bằng tổng mục chi ($amountTotal đ).',
      );
    }

    if (participantMemberIds.isEmpty) {
      throw ArgumentError('Cần ít nhất một thành viên tham gia chia đều.');
    }
    final participantSet = participantMemberIds.toSet();
    if (participantSet.length != participantMemberIds.length) {
      throw ArgumentError('Danh sách tham gia chia không được trùng id.');
    }
    for (final id in participantMemberIds) {
      if (!activeIds.contains(id)) {
        throw StateError('Thành viên tham gia chia không thuộc nhóm hoặc đã rời.');
      }
    }
    for (final p in payers) {
      if (!participantSet.contains(p.memberId)) {
        throw ArgumentError(
          'Mỗi người trả phải nằm trong danh sách tham gia chia đều.',
        );
      }
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    final eid = _uuid.v4();

    await _storage.putExpense(
      ExpenseItemEntity(
        id: eid,
        groupId: groupId,
        createdByMemberId: creator,
        title: t,
        amountTotal: amountTotal,
        category: category,
        note: note,
        status: 'open',
        splitMode: 'equal',
        conflictFlag: 0,
        createdAt: now,
        updatedAt: now,
      ).toMap(),
    );

    for (final id in participantMemberIds) {
      await _storage.putParticipant(
        ExpenseParticipantEntity(
          id: _uuid.v4(),
          expenseId: eid,
          memberId: id,
          invitedAt: now,
          acceptance: AppConstants.acceptanceAccepted,
          acceptedAt: now,
        ).toMap(),
      );
    }

    for (final p in payers) {
      await _storage.putPayer(
        ExpensePayerEntity(
          id: _uuid.v4(),
          expenseId: eid,
          memberId: p.memberId,
          amount: p.amount,
        ).toMap(),
      );
    }

    await _groups.touchGroupUpdatedAt(groupId, now);
  }
}
