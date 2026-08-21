import 'package:chia_tien/data/formatting.dart';
import 'package:chia_tien/domain/entities/group_entity.dart';
import 'package:chia_tien/domain/repositories/expense_repository.dart';
import 'package:chia_tien/domain/repositories/group_repository.dart';
import 'package:chia_tien/domain/repositories/ledger_repository.dart';
import 'package:chia_tien/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Màn thêm chi tiêu mới.
class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key, this.groupId});

  /// Nhóm đang thêm mục (bắt buộc để lưu DB).
  final String? groupId;

  static const double phoneWidth = 390;

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

const List<_CatItem> _kCategories = [
  _CatItem(Icons.restaurant_outlined, 'Ăn uống'),
  _CatItem(Icons.directions_car_outlined, 'Di chuyển'),
  _CatItem(Icons.shopping_bag_outlined, 'Mua sắm'),
  _CatItem(Icons.movie_outlined, 'Giải trí'),
  _CatItem(Icons.more_horiz, 'Khác'),
];

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  int _selectedCategory = 0;
  bool _saving = false;
  bool _loadingMembers = false;
  List<GroupMemberEntity> _activeMembers = [];
  final List<_PayerRowState> _payerRows = [];

  /// `true` = mọi thành viên đang trong nhóm đều tham gia chia đều.
  bool _splitUseAllMembers = true;

  /// Khi [_splitUseAllMembers] là `false`: tập id được chọn (chip).
  final Set<String> _splitPickMemberIds = <String>{};

  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _quickController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _amountController = TextEditingController();
    _quickController = TextEditingController();
    _amountController.addListener(_onTotalAmountChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadMembersIfNeeded());
  }

  void _onTotalAmountChanged() {
    if (_payerRows.length == 1) {
      final t = _amountController.text;
      if (_payerRows[0].amountController.text != t) {
        _payerRows[0].amountController.value = TextEditingValue(
          text: t,
          selection: TextSelection.collapsed(offset: t.length),
        );
      }
    }
    setState(() {});
  }

  @override
  void dispose() {
    _amountController.removeListener(_onTotalAmountChanged);
    for (final r in _payerRows) {
      r.dispose();
    }
    _payerRows.clear();
    _titleController.dispose();
    _amountController.dispose();
    _quickController.dispose();
    super.dispose();
  }

  Future<void> _loadMembersIfNeeded() async {
    final gid = widget.groupId;
    if (gid == null) return;
    setState(() => _loadingMembers = true);
    try {
      final members = context.read<GroupMemberRepository>();
      final ledger = context.read<LedgerRepository>();
      final all = await members.getMembersForGroup(gid);
      final active = all.where((m) => m.leftAt == null).toList();
      final viewer = await ledger.resolveViewerMemberId(gid);
      String? payer;
      if (viewer != null && active.any((m) => m.id == viewer)) {
        payer = viewer;
      } else if (active.isNotEmpty) {
        payer = active.first.id;
      }
      if (!mounted) return;
      for (final r in _payerRows) {
        r.dispose();
      }
      _payerRows.clear();
      if (payer != null) {
        _payerRows.add(_PayerRowState(memberId: payer));
      } else if (active.isNotEmpty) {
        _payerRows.add(_PayerRowState(memberId: active.first.id));
      }
      if (!mounted) return;
      setState(() {
        _activeMembers = active;
        _loadingMembers = false;
        _splitUseAllMembers = true;
        _splitPickMemberIds
          ..clear()
          ..addAll(active.map((m) => m.id));
        _prunePayersToMatchSplitUnsafe();
      });
      _onTotalAmountChanged();
    } catch (_) {
      if (mounted) setState(() => _loadingMembers = false);
    }
  }

  void _applyQuickInput() {
    final line = _quickController.text;
    final amt = parseQuickVndAmount(line);
    if (amt != null && amt > 0) {
      _amountController.text = amt.toString();
    }
    final tit = titleFromQuickInput(line);
    if (tit != null) {
      _titleController.text = tit;
    }
    setState(() {});
    FocusScope.of(context).unfocus();
  }

  Set<String> get _effectiveSplitParticipantIds {
    if (_splitUseAllMembers) {
      return _activeMembers.map((m) => m.id).toSet();
    }
    return Set<String>.from(_splitPickMemberIds);
  }

  List<String> _orderedParticipantMemberIds() {
    return _activeMembers
        .where((m) => _effectiveSplitParticipantIds.contains(m.id))
        .map((m) => m.id)
        .toList();
  }

  /// Chỉ gọi bên trong [setState].
  void _prunePayersToMatchSplitUnsafe() {
    final allowed = _effectiveSplitParticipantIds;
    for (var i = _payerRows.length - 1; i >= 0; i--) {
      if (!allowed.contains(_payerRows[i].memberId)) {
        _payerRows.removeAt(i).dispose();
      }
    }
    if (allowed.isNotEmpty && _payerRows.isEmpty) {
      GroupMemberEntity? pick;
      for (final m in _activeMembers) {
        if (allowed.contains(m.id)) {
          pick = m;
          break;
        }
      }
      if (pick != null) {
        _payerRows.add(_PayerRowState(memberId: pick.id));
      }
    }
  }

  Future<void> _save(BuildContext context) async {
    final gid = widget.groupId;
    if (gid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thiếu nhóm — mở từ màn chi tiết nhóm.')),
      );
      return;
    }
    if (_payerRows.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thêm ít nhất một người trả.')),
      );
      return;
    }
    final amount = parseVndInput(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nhập số tiền hợp lệ (VND).')),
      );
      return;
    }
    final payers = <ExpensePayerLineInput>[];
    for (final r in _payerRows) {
      final pa = parseVndInput(r.amountController.text);
      if (pa == null || pa <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mỗi người trả cần số tiền hợp lệ (> 0).'),
          ),
        );
        return;
      }
      payers.add(ExpensePayerLineInput(memberId: r.memberId, amount: pa));
    }
    final ids = payers.map((p) => p.memberId).toSet();
    if (ids.length != payers.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không chọn trùng một người ở hai dòng.')),
      );
      return;
    }
    final participantIds = _orderedParticipantMemberIds();
    if (participantIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Chọn ít nhất một người tham gia chia đều.'),
        ),
      );
      return;
    }
    final pSet = participantIds.toSet();
    for (final p in payers) {
      if (!pSet.contains(p.memberId)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Người trả phải nằm trong danh sách tham gia chia đều.',
            ),
          ),
        );
        return;
      }
    }
    setState(() => _saving = true);
    try {
      await context.read<ExpenseRepository>().createEqualSplitExpense(
            groupId: gid,
            title: _titleController.text,
            amountTotal: amount,
            payers: payers,
            participantMemberIds: participantIds,
            category: _kCategories[_selectedCategory].label,
          );
      if (context.mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: AddExpenseScreen.phoneWidth,
            child: Column(
              children: [
                _appBar(context),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _sectionLabel('NHẬP NHANH'),
                        const SizedBox(height: 8),
                        _quickInputField(),
                        const SizedBox(height: 12),
                        _smartChips(),
                        const SizedBox(height: 32),
                        _scanReceiptBox(),
                        const SizedBox(height: 32),
                        _labeledField(
                          label: 'MÔ TẢ',
                          child: _greyField(
                            child: TextField(
                              controller: _titleController,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                height: 1.5,
                              ),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        _labeledField(
                          label: 'SỐ TIỀN',
                          child: _amountField(),
                        ),
                        const SizedBox(height: 20),
                        _labeledField(
                          label: 'AI THAM GIA CHIA ĐỀU',
                          child: _splitParticipantSelector(context),
                        ),
                        const SizedBox(height: 20),
                        _labeledField(
                          label: 'NGƯỜI TRẢ (ỨNG TIỀN)',
                          child: _payerSelector(),
                        ),
                        const SizedBox(height: 20),
                        _labeledField(
                          label: 'HẠNG MỤC',
                          child: _categoryRow(),
                        ),
                        const SizedBox(height: 24),
                        _splitSummaryCard(),
                      ],
                    ),
                  ),
                ),
                _saveButtonBar(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _appBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      color: Colors.white.withOpacity(0.7),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.close, color: AppColors.textPrimary),
          ),
          const Expanded(
            child: Text(
              'Thêm chi tiêu',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                height: 1.4,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textMuted,
          fontSize: 10,
          fontWeight: FontWeight.w500,
          height: 1.5,
          letterSpacing: 0.25,
        ),
      ),
    );
  }

  Widget _quickInputField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x144D44E3),
            blurRadius: 24,
            offset: Offset(0, 8),
            spreadRadius: -6,
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _quickController,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _applyQuickInput(),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: 'vd: Ăn tối 50k · 1.5tr cà phê · 200000',
                hintStyle: TextStyle(
                  color: AppColors.textMuted.withValues(alpha: 0.55),
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Áp dụng',
            onPressed: _applyQuickInput,
            icon: const Icon(Icons.check_circle, color: AppColors.purple),
          ),
        ],
      ),
    );
  }

  Widget _smartChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _chip(
          bg: const Color(0xFFE2DFFF),
          textColor: const Color(0xFF3323CC),
          icon: Icons.restaurant_outlined,
          label: 'Ăn trưa',
          onTap: () => setState(() => _titleController.text = 'Ăn trưa'),
        ),
        _chip(
          bg: const Color(0xFFE2DFFF),
          textColor: const Color(0xFF3323CC),
          icon: Icons.dinner_dining_outlined,
          label: 'Ăn tối',
          onTap: () => setState(() => _titleController.text = 'Ăn tối'),
        ),
        _chip(
          bg: const Color(0xFFFFDDB8),
          textColor: const Color(0xFF653E00),
          icon: Icons.local_cafe_outlined,
          label: 'Cà phê',
          onTap: () => setState(() => _titleController.text = 'Cà phê'),
        ),
        _chip(
          bg: const Color(0xFF6BFF8F),
          textColor: const Color(0xFF005321),
          icon: Icons.payments_outlined,
          label: '20k',
          onTap: () => setState(() => _amountController.text = '20000'),
        ),
        _chip(
          bg: const Color(0xFF6BFF8F),
          textColor: const Color(0xFF005321),
          icon: Icons.payments_outlined,
          label: '50k',
          onTap: () => setState(() => _amountController.text = '50000'),
        ),
        _chip(
          bg: const Color(0xFF6BFF8F),
          textColor: const Color(0xFF005321),
          icon: Icons.payments_outlined,
          label: '100k',
          onTap: () => setState(() => _amountController.text = '100000'),
        ),
        _chip(
          bg: const Color(0xFF6BFF8F),
          textColor: const Color(0xFF005321),
          icon: Icons.payments_outlined,
          label: '200k',
          onTap: () => setState(() => _amountController.text = '200000'),
        ),
        _chip(
          bg: const Color(0xFF6BFF8F),
          textColor: const Color(0xFF005321),
          icon: Icons.payments_outlined,
          label: '500k',
          onTap: () => setState(() => _amountController.text = '500000'),
        ),
        _chip(
          bg: const Color(0xFF6BFF8F),
          textColor: const Color(0xFF005321),
          icon: Icons.payments_outlined,
          label: '1 triệu',
          onTap: () => setState(() => _amountController.text = '1000000'),
        ),
      ],
    );
  }

  Widget _chip({
    required Color bg,
    required Color textColor,
    required IconData icon,
    required String label,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9999),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(9999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: textColor),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: textColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  height: 1.43,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _scanReceiptBox() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFC7C4D8), width: 2),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.purple.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.photo_camera_outlined, color: AppColors.purple, size: 28),
          ),
          const SizedBox(height: 12),
          const Text(
            'Quét hóa đơn',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'AI sẽ tự động điền thông tin',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w400,
              height: 1.33,
            ),
          ),
        ],
      ),
    );
  }

  Widget _labeledField({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 10,
              fontWeight: FontWeight.w500,
              height: 1.5,
              letterSpacing: 0.25,
            ),
          ),
        ),
        child,
      ],
    );
  }

  Widget _greyField({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFE1E3E4),
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.centerLeft,
      child: child,
    );
  }

  Widget _amountField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.borderLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Text(
            'VND',
            style: TextStyle(
              color: AppColors.purple,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              height: 1.5,
            ),
          ),
          Container(
            width: 1,
            height: 24,
            margin: const EdgeInsets.symmetric(horizontal: 12),
            color: AppColors.border,
          ),
          Expanded(
            child: TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                height: 1.56,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
                hintText: '0',
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<GroupMemberEntity> _membersPickableForRow(int index) {
    final pool = _activeMembers
        .where((m) => _effectiveSplitParticipantIds.contains(m.id))
        .toList();
    if (pool.isEmpty) return [];
    final taken = <String>{};
    for (var i = 0; i < _payerRows.length; i++) {
      if (i != index) taken.add(_payerRows[i].memberId);
    }
    final cur = _payerRows[index].memberId;
    final out =
        pool.where((m) => !taken.contains(m.id) || m.id == cur).toList();
    return out.isEmpty ? pool : out;
  }

  void _addPayerRow() {
    final taken = _payerRows.map((r) => r.memberId).toSet();
    GroupMemberEntity? next;
    for (final m in _activeMembers) {
      if (_effectiveSplitParticipantIds.contains(m.id) &&
          !taken.contains(m.id)) {
        next = m;
        break;
      }
    }
    if (next == null) return;
    setState(() {
      _payerRows.add(_PayerRowState(memberId: next!.id));
    });
  }

  void _removePayerRow(int index) {
    if (_payerRows.length <= 1) return;
    setState(() {
      _payerRows.removeAt(index).dispose();
    });
    _onTotalAmountChanged();
  }

  void _splitPayersEvenly() {
    final total = parseVndInput(_amountController.text);
    if (total == null || total <= 0 || _payerRows.isEmpty) return;
    final parts = splitEqualInt(total, _payerRows.length);
    setState(() {
      for (var i = 0; i < _payerRows.length; i++) {
        _payerRows[i].amountController.text = parts[i].toString();
      }
    });
  }

  int _sumPayerInputs() {
    var s = 0;
    for (final r in _payerRows) {
      final v = parseVndInput(r.amountController.text);
      if (v != null && v > 0) s += v;
    }
    return s;
  }

  Widget _splitParticipantSelector(BuildContext context) {
    final gid = widget.groupId;
    if (gid == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F5),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Text(
          'Mở từ chi tiết nhóm để chọn người chia.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
      );
    }
    if (_loadingMembers) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F5),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppColors.purple,
            ),
          ),
        ),
      );
    }
    if (_activeMembers.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1F1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Text(
          'Nhóm không có thành viên hoạt động.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
      );
    }

    final nAll = _activeMembers.length;
    final nPick = _effectiveSplitParticipantIds.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Chia tiền chỉ tính cho người được chọn. Người trả (ứng tiền) phải nằm trong danh sách này.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          RadioListTile<bool>(
            contentPadding: EdgeInsets.zero,
            dense: true,
            value: true,
            groupValue: _splitUseAllMembers,
            activeColor: AppColors.purple,
            onChanged: (v) {
              if (v != true) return;
              setState(() {
                _splitUseAllMembers = true;
                _splitPickMemberIds
                  ..clear()
                  ..addAll(_activeMembers.map((m) => m.id));
                _prunePayersToMatchSplitUnsafe();
              });
            },
            title: Text(
              'Tất cả thành viên ($nAll người)',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            subtitle: const Text(
              'Cả nhóm cùng gánh phần chia của mục này',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ),
          RadioListTile<bool>(
            contentPadding: EdgeInsets.zero,
            dense: true,
            value: false,
            groupValue: _splitUseAllMembers,
            activeColor: AppColors.purple,
            onChanged: (v) {
              if (v != false) return;
              setState(() {
                _splitUseAllMembers = false;
                if (_splitPickMemberIds.isEmpty) {
                  _splitPickMemberIds.addAll(_activeMembers.map((m) => m.id));
                }
                _prunePayersToMatchSplitUnsafe();
              });
            },
            title: const Text(
              'Chọn từng người',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            subtitle: Text(
              _splitUseAllMembers
                  ? 'Bỏ bớt người không dùng chung mục chi này'
                  : 'Đang chọn $nPick người',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          if (!_splitUseAllMembers) ...[
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in _activeMembers)
                  FilterChip(
                    label: Text(
                      m.displayName.trim().isEmpty
                          ? 'Thành viên'
                          : m.displayName.trim(),
                      overflow: TextOverflow.ellipsis,
                    ),
                    selected: _splitPickMemberIds.contains(m.id),
                    showCheckmark: true,
                    selectedColor: const Color(0xFFE2DFFF),
                    checkmarkColor: AppColors.purple,
                    onSelected: (sel) {
                      if (!sel &&
                          _splitPickMemberIds.length == 1 &&
                          _splitPickMemberIds.contains(m.id)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Giữ ít nhất một người tham gia chia.',
                            ),
                          ),
                        );
                        return;
                      }
                      setState(() {
                        if (sel) {
                          _splitPickMemberIds.add(m.id);
                        } else {
                          _splitPickMemberIds.remove(m.id);
                        }
                        _prunePayersToMatchSplitUnsafe();
                      });
                    },
                  ),
              ],
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () {
                  setState(() {
                    _splitPickMemberIds
                      ..clear()
                      ..addAll(_activeMembers.map((x) => x.id));
                    _prunePayersToMatchSplitUnsafe();
                  });
                },
                child: const Text('Chọn tất cả'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _payerSelector() {
    final gid = widget.groupId;
    if (gid == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F5),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Text(
          'Mở từ chi tiết nhóm để chọn người trả.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
      );
    }
    if (_loadingMembers) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F5),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppColors.purple,
            ),
          ),
        ),
      );
    }
    if (_activeMembers.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1F1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Text(
          'Nhóm không có thành viên hoạt động.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
      );
    }
    final total = parseVndInput(_amountController.text) ?? 0;
    final sumPay = _sumPayerInputs();
    final match = total > 0 && sumPay == total;
    final splitN = _effectiveSplitParticipantIds.length;
    final canAdd = splitN > 0 && _payerRows.length < splitN;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ghi rõ ai đã ứng bao nhiêu; tổng các dòng phải bằng “Số tiền” phía trên. '
            'Chỉ chọn người đã tham gia chia ở mục trên. '
            'Một người: để một dòng (tự khớp khi bạn sửa tổng).',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < _payerRows.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            _payerRowEditor(i),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'Tổng đã nhập: ${formatVnd(sumPay)}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: match ? const Color(0xFF006E2F) : AppColors.textPrimary,
                ),
              ),
              if (total > 0) ...[
                Text(
                  ' / ${formatVnd(total)}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
          if (total > 0 && sumPay != total)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                sumPay < total
                    ? 'Thiếu ${formatVnd(total - sumPay)}'
                    : 'Thừa ${formatVnd(sumPay - total)}',
                style: const TextStyle(
                  color: Color(0xFFBA1A1A),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TextButton.icon(
                onPressed: canAdd ? _addPayerRow : null,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Thêm người trả'),
              ),
              TextButton(
                onPressed:
                    _payerRows.length > 1 ? _splitPayersEvenly : null,
                child: const Text('Chia đều tổng cho các dòng'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _payerRowEditor(int index) {
    final r = _payerRows[index];
    final options = _membersPickableForRow(index);
    final effectiveMemberId = options.any((m) => m.id == r.memberId)
        ? r.memberId
        : options.first.id;
    if (effectiveMemberId != r.memberId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || index >= _payerRows.length) return;
        if (_payerRows[index].memberId != effectiveMemberId) {
          setState(() => _payerRows[index].memberId = effectiveMemberId);
        }
      });
    }
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: 5,
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: effectiveMemberId,
                  isExpanded: true,
                  items: options
                      .map(
                        (m) => DropdownMenuItem(
                          value: m.id,
                          child: Text(
                            m.displayName,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() => r.memberId = v);
                  },
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 4,
              child: TextField(
                controller: r.amountController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
                decoration: const InputDecoration(
                  isDense: true,
                  hintText: '0',
                  suffixText: 'đ',
                  border: InputBorder.none,
                ),
              ),
            ),
            IconButton(
              onPressed:
                  _payerRows.length > 1 ? () => _removePayerRow(index) : null,
              icon: const Icon(Icons.close, size: 20),
              color: AppColors.textSecondary,
              tooltip: 'Xóa dòng',
            ),
          ],
        ),
      ),
    );
  }

  Widget _categoryRow() {
    final items = _kCategories;
    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final selected = i == _selectedCategory;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = i),
            child: Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: selected
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: AppColors.categoryGradient,
                          )
                        : null,
                    color: selected ? null : const Color(0xFFE1E3E4),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: selected
                        ? const [
                            BoxShadow(
                              color: Color(0x333525CD),
                              blurRadius: 8,
                              offset: Offset(0, 4),
                              spreadRadius: -2,
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(
                    items[i].icon,
                    color: selected ? Colors.white : AppColors.textSecondary,
                    size: 26,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  items[i].label,
                  style: TextStyle(
                    color: selected ? AppColors.textPrimary : AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    height: 1.33,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _splitSummaryCard() {
    final gid = widget.groupId;
    if (gid == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Text(
          'Mở từ chi tiết nhóm để lưu mục chi vào đúng nhóm.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
      );
    }

    final n = _effectiveSplitParticipantIds.length;
    final amount = parseVndInput(_amountController.text) ?? 0;
    final shares = n > 0 ? splitEqualInt(amount, n) : <int>[];
    final per = shares.isEmpty ? 0 : shares.first;
    String payerLine = 'Thêm dòng người trả ở trên';
    if (_payerRows.isNotEmpty) {
      final parts = <String>[];
      for (final row in _payerRows) {
        final pm = _activeMembers.where((m) => m.id == row.memberId).toList();
        final name = pm.isEmpty ? '?' : pm.first.displayName;
        final pa = parseVndInput(row.amountController.text) ?? 0;
        if (pa > 0) {
          parts.add('$name ${formatVnd(pa)}');
        } else {
          parts.add(name);
        }
      }
      payerLine = parts.join(' · ');
    }

    return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _loadingMembers
                              ? 'Đang tải thành viên…'
                              : (n > 0
                                  ? 'Chia cho $n người tham gia (đều)'
                                  : 'Chưa chọn ai tham gia chia'),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          payerLine,
                          style: const TextStyle(
                            color: AppColors.purple,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          n > 0 && amount > 0
                              ? 'Mỗi người (đã chấp nhận chia) gánh khoảng ${formatVnd(per)}'
                              : 'Nhập số tiền để xem chia đều',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            height: 1.43,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(9999),
                child: SizedBox(
                  height: 12,
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(color: AppColors.purple),
                      ),
                      Expanded(
                        child: Container(
                          color: AppColors.indigo.withOpacity(0.6),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          color: AppColors.indigo.withOpacity(0.4),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          color: AppColors.indigo.withOpacity(0.2),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
  }

  Widget _saveButtonBar(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.7),
        border: const Border(
          top: BorderSide(color: Color(0x19C7C4D8)),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _saving ? null : () => _save(context),
          child: Ink(
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: const Alignment(0.21, -1.18),
                end: const Alignment(0.79, 2.17),
                colors: AppColors.categoryGradient,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x4C4D44E3),
                  blurRadius: 24,
                  offset: Offset(0, 8),
                  spreadRadius: -4,
                ),
              ],
            ),
            child: Center(
              child: _saving
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Lưu chi tiêu',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        height: 1.56,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PayerRowState {
  _PayerRowState({required this.memberId});

  String memberId;
  final TextEditingController amountController = TextEditingController();

  void dispose() => amountController.dispose();
}

class _CatItem {
  const _CatItem(this.icon, this.label);
  final IconData icon;
  final String label;
}
