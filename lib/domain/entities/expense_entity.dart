class ExpenseItemEntity {
  const ExpenseItemEntity({
    required this.id,
    required this.groupId,
    required this.createdByMemberId,
    required this.title,
    required this.amountTotal,
    this.category,
    this.note,
    this.externalPayerNote,
    required this.status,
    required this.splitMode,
    this.tombstoneAt,
    this.deleteProposedAt,
    required this.conflictFlag,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String groupId;
  final String createdByMemberId;
  final String title;
  final int amountTotal;
  final String? category;
  final String? note;
  final String? externalPayerNote;
  final String status;
  final String splitMode;
  final int? tombstoneAt;
  final int? deleteProposedAt;
  final int conflictFlag;
  final int createdAt;
  final int updatedAt;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'groupId': groupId,
        'createdByMemberId': createdByMemberId,
        'title': title,
        'amountTotal': amountTotal,
        'category': category,
        'note': note,
        'externalPayerNote': externalPayerNote,
        'status': status,
        'splitMode': splitMode,
        'tombstoneAt': tombstoneAt,
        'deleteProposedAt': deleteProposedAt,
        'conflictFlag': conflictFlag,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  factory ExpenseItemEntity.fromMap(Map<String, dynamic> m) => ExpenseItemEntity(
        id: m['id'] as String,
        groupId: m['groupId'] as String,
        createdByMemberId: m['createdByMemberId'] as String,
        title: m['title'] as String,
        amountTotal: m['amountTotal'] as int,
        category: m['category'] as String?,
        note: m['note'] as String?,
        externalPayerNote: m['externalPayerNote'] as String?,
        status: m['status'] as String? ?? 'open',
        splitMode: m['splitMode'] as String? ?? 'equal',
        tombstoneAt: m['tombstoneAt'] as int?,
        deleteProposedAt: m['deleteProposedAt'] as int?,
        conflictFlag: m['conflictFlag'] as int? ?? 0,
        createdAt: m['createdAt'] as int,
        updatedAt: m['updatedAt'] as int,
      );
}

class ExpenseParticipantEntity {
  const ExpenseParticipantEntity({
    required this.id,
    required this.expenseId,
    required this.memberId,
    required this.invitedAt,
    required this.acceptance,
    this.acceptedAt,
    this.shareAmount,
    this.sharePercent,
  });

  final String id;
  final String expenseId;
  final String memberId;
  final int invitedAt;
  final String acceptance;
  final int? acceptedAt;
  final int? shareAmount;
  final int? sharePercent;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'expenseId': expenseId,
        'memberId': memberId,
        'invitedAt': invitedAt,
        'acceptance': acceptance,
        'acceptedAt': acceptedAt,
        'shareAmount': shareAmount,
        'sharePercent': sharePercent,
      };

  factory ExpenseParticipantEntity.fromMap(Map<String, dynamic> m) =>
      ExpenseParticipantEntity(
        id: m['id'] as String,
        expenseId: m['expenseId'] as String,
        memberId: m['memberId'] as String,
        invitedAt: m['invitedAt'] as int,
        acceptance: m['acceptance'] as String,
        acceptedAt: m['acceptedAt'] as int?,
        shareAmount: m['shareAmount'] as int?,
        sharePercent: m['sharePercent'] as int?,
      );
}

class ExpensePayerEntity {
  const ExpensePayerEntity({
    required this.id,
    required this.expenseId,
    required this.memberId,
    required this.amount,
  });

  final String id;
  final String expenseId;
  final String memberId;
  final int amount;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'expenseId': expenseId,
        'memberId': memberId,
        'amount': amount,
      };

  factory ExpensePayerEntity.fromMap(Map<String, dynamic> m) => ExpensePayerEntity(
        id: m['id'] as String,
        expenseId: m['expenseId'] as String,
        memberId: m['memberId'] as String,
        amount: m['amount'] as int,
      );
}

class PaymentToLeaderEntity {
  const PaymentToLeaderEntity({
    required this.id,
    required this.groupId,
    required this.payerMemberId,
    required this.leaderMemberId,
    required this.amount,
    this.expenseId,
    required this.status,
    required this.reportedAt,
    this.resolvedAt,
    this.rejectReason,
  });

  final String id;
  final String groupId;
  final String payerMemberId;
  final String leaderMemberId;
  final int amount;
  final String? expenseId;
  final String status;
  final int reportedAt;
  final int? resolvedAt;
  final String? rejectReason;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'groupId': groupId,
        'payerMemberId': payerMemberId,
        'leaderMemberId': leaderMemberId,
        'amount': amount,
        'expenseId': expenseId,
        'status': status,
        'reportedAt': reportedAt,
        'resolvedAt': resolvedAt,
        'rejectReason': rejectReason,
      };

  factory PaymentToLeaderEntity.fromMap(Map<String, dynamic> m) =>
      PaymentToLeaderEntity(
        id: m['id'] as String,
        groupId: m['groupId'] as String,
        payerMemberId: m['payerMemberId'] as String,
        leaderMemberId: m['leaderMemberId'] as String,
        amount: m['amount'] as int,
        expenseId: m['expenseId'] as String?,
        status: m['status'] as String,
        reportedAt: m['reportedAt'] as int,
        resolvedAt: m['resolvedAt'] as int?,
        rejectReason: m['rejectReason'] as String?,
      );
}

class TreasurerReimbursementEntity {
  const TreasurerReimbursementEntity({
    required this.id,
    required this.groupId,
    required this.payerMemberId,
    required this.amount,
    required this.status,
    required this.createdAt,
    this.confirmedAt,
  });

  final String id;
  final String groupId;
  final String payerMemberId;
  final int amount;
  final String status;
  final int createdAt;
  final int? confirmedAt;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'groupId': groupId,
        'payerMemberId': payerMemberId,
        'amount': amount,
        'status': status,
        'createdAt': createdAt,
        'confirmedAt': confirmedAt,
      };

  factory TreasurerReimbursementEntity.fromMap(Map<String, dynamic> m) =>
      TreasurerReimbursementEntity(
        id: m['id'] as String,
        groupId: m['groupId'] as String,
        payerMemberId: m['payerMemberId'] as String,
        amount: m['amount'] as int,
        status: m['status'] as String,
        createdAt: m['createdAt'] as int,
        confirmedAt: m['confirmedAt'] as int?,
      );
}
