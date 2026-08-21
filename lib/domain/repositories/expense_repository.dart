class ExpensePayerLineInput {
  const ExpensePayerLineInput({
    required this.memberId,
    required this.amount,
  });

  final String memberId;
  final int amount;
}

abstract class ExpenseRepository {
  Future<void> createEqualSplitExpense({
    required String groupId,
    required String title,
    required int amountTotal,
    required List<ExpensePayerLineInput> payers,
    required List<String> participantMemberIds,
    String? category,
    String? note,
  });
}
