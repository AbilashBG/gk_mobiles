import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/money.dart';
import '../../app/localization/app_strings.dart';
import '../../ledger/application/shop_controller.dart';
import '../../ledger/domain/ledger_entry.dart';

class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({required this.strings, super.key});

  final AppStrings strings;

  static Future<void> openForm(
    BuildContext context,
    AppStrings strings, {
    required TransactionType type,
    LedgerEntry? entry,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) =>
        _EntryForm(strings: strings, type: type, entry: entry),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(shopControllerProvider);
    return state.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('${strings.loadError}: $error')),
      data: (shop) {
        if (shop.entries.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(strings.noTransactions, textAlign: TextAlign.center),
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          itemCount: shop.entries.length,
          separatorBuilder: (context, index) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final entry = shop.entries[index];
            final isIncome = entry.type == TransactionType.income;
            return Card(
              child: ListTile(
                contentPadding: const EdgeInsets.only(left: 14, right: 4),
                leading: CircleAvatar(
                  backgroundColor: isIncome
                      ? const Color(0xFFE6F4EC)
                      : const Color(0xFFFFF0E0),
                  child: Icon(
                    isIncome ? Icons.south_west : Icons.north_east,
                    color: isIncome
                        ? const Color(0xFF168354)
                        : const Color(0xFFE18422),
                  ),
                ),
                title: Text(entry.itemName),
                subtitle: Text(
                  '${entry.category} · ${DateFormat.yMMMd().format(entry.occurredAt)} · ${entry.paymentMethod}',
                ),
                trailing: PopupMenuButton<String>(
                  onSelected: (action) async {
                    if (action == 'edit') {
                      await openForm(
                        context,
                        strings,
                        type: entry.type,
                        entry: entry,
                      );
                    } else {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          content: Text(strings.deleteConfirmation),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: Text(strings.cancel),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: Text(strings.delete),
                            ),
                          ],
                        ),
                      );
                      if (confirmed == true &&
                          entry.id != null &&
                          context.mounted) {
                        try {
                          await ref
                              .read(shopControllerProvider.notifier)
                              .delete(entry.id!);
                        } catch (error) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${strings.deleteError}: $error'),
                              ),
                            );
                          }
                        }
                      }
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(value: 'edit', child: Text(strings.edit)),
                    PopupMenuItem(value: 'delete', child: Text(strings.delete)),
                  ],
                ),
                onTap: () =>
                    openForm(context, strings, type: entry.type, entry: entry),
              ),
            );
          },
        );
      },
    );
  }
}

class _EntryForm extends ConsumerStatefulWidget {
  const _EntryForm({required this.strings, required this.type, this.entry});

  final AppStrings strings;
  final TransactionType type;
  final LedgerEntry? entry;

  @override
  ConsumerState<_EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends ConsumerState<_EntryForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _category;
  late final TextEditingController _description;
  late final TextEditingController _quantity;
  late final TextEditingController _cost;
  late final TextEditingController _price;
  late final TextEditingController _amount;
  late final TextEditingController _paid;
  late final TextEditingController _notes;
  late IncomeKind _incomeKind;
  late String _paymentMethod;
  late DateTime _date;
  bool _saving = false;

  AppStrings get s => widget.strings;
  bool get isIncome => widget.type == TransactionType.income;
  bool get isEditing => widget.entry != null;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    _name = TextEditingController(text: entry?.itemName ?? '');
    _category = TextEditingController(text: entry?.category ?? '');
    _description = TextEditingController(text: entry?.description ?? '');
    _quantity = TextEditingController(text: '${entry?.quantity ?? 1}');
    _cost = TextEditingController(
      text: entry == null ? '' : _decimal(entry.unitCostCents),
    );
    _price = TextEditingController(
      text: entry == null ? '' : _decimal(entry.unitPriceCents),
    );
    _amount = TextEditingController(
      text: entry == null || isIncome ? '' : _decimal(entry.amountCents),
    );
    _paid = TextEditingController(
      text: entry == null ? '' : _decimal(entry.paidCents),
    );
    _notes = TextEditingController(text: entry?.notes ?? '');
    _incomeKind = entry?.incomeKind ?? IncomeKind.product;
    _paymentMethod = entry?.paymentMethod ?? 'Cash';
    _date = entry?.occurredAt ?? DateTime.now();
  }

  String _decimal(int cents) =>
      '${cents ~/ 100}.${(cents % 100).toString().padLeft(2, '0')}';

  @override
  void dispose() {
    _name.dispose();
    _category.dispose();
    _description.dispose();
    _quantity.dispose();
    _cost.dispose();
    _price.dispose();
    _amount.dispose();
    _paid.dispose();
    _notes.dispose();
    super.dispose();
  }

  int? _tryCents(String value) {
    try {
      return Money.parseCents(value);
    } on FormatException {
      return null;
    }
  }

  int get _computedAmount {
    if (!isIncome) return _tryCents(_amount.text) ?? 0;
    final price = _tryCents(_price.text) ?? 0;
    final quantity = int.tryParse(_quantity.text) ?? 0;
    return price * quantity;
  }

  String? _requiredText(String? value) =>
      value == null || value.trim().isEmpty ? s.requiredField : null;

  String? _moneyValidator(String? value, {required bool allowZero}) {
    final cents = value == null ? null : _tryCents(value);
    if (cents == null || (!allowZero && cents <= 0)) {
      return s.invalidAmount;
    }
    return null;
  }

  Future<void> _chooseDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (selected != null) {
      setState(
        () => _date = DateTime(
          selected.year,
          selected.month,
          selected.day,
          _date.hour,
          _date.minute,
        ),
      );
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = _computedAmount;
    final paid = _paid.text.trim().isEmpty
        ? amount
        : Money.parseCents(_paid.text);
    if (paid > amount) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(s.amountExceedsTotal)));
      return;
    }
    final quantity = isIncome ? int.parse(_quantity.text) : 1;
    final entry = LedgerEntry(
      id: widget.entry?.id,
      type: widget.type,
      incomeKind: _incomeKind,
      itemName: _name.text.trim(),
      category: _category.text.trim(),
      description: _description.text.trim(),
      quantity: quantity,
      unitCostCents: isIncome ? Money.parseCents(_cost.text) : 0,
      unitPriceCents: isIncome ? Money.parseCents(_price.text) : amount,
      amountCents: amount,
      paidCents: paid,
      paymentMethod: _paymentMethod,
      notes: _notes.text.trim(),
      occurredAt: _date,
    );
    setState(() => _saving = true);
    try {
      await ref.read(shopControllerProvider.notifier).save(entry);
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('${s.saveError}: $error')));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      8,
      20,
      MediaQuery.viewInsetsOf(context).bottom + 20,
    ),
    child: Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isEditing ? s.edit : (isIncome ? s.addSale : s.addExpense),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            if (isIncome)
              SegmentedButton<IncomeKind>(
                segments: [
                  ButtonSegment(
                    value: IncomeKind.product,
                    label: Text(s.product),
                    icon: const Icon(Icons.inventory_2_outlined),
                  ),
                  ButtonSegment(
                    value: IncomeKind.service,
                    label: Text(s.service),
                    icon: const Icon(Icons.build_outlined),
                  ),
                ],
                selected: {_incomeKind},
                onSelectionChanged: (selection) =>
                    setState(() => _incomeKind = selection.first),
              ),
            if (isIncome) const SizedBox(height: 12),
            _field(_name, s.name, validator: _requiredText),
            const SizedBox(height: 10),
            _field(_category, s.category, validator: _requiredText),
            if (isIncome) ...[
              const SizedBox(height: 10),
              _field(_description, s.description),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _field(
                      _quantity,
                      s.quantity,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        final quantity = int.tryParse(value ?? '');
                        return quantity == null || quantity < 1
                            ? s.invalidQuantity
                            : null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _field(
                      _cost,
                      s.costPrice,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (value) =>
                          _moneyValidator(value, allowZero: true),
                      currency: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _field(
                _price,
                s.sellingPrice,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) => _moneyValidator(value, allowZero: false),
                currency: true,
              ),
            ] else ...[
              const SizedBox(height: 10),
              _field(
                _amount,
                s.amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) => _moneyValidator(value, allowZero: false),
                currency: true,
              ),
            ],
            const SizedBox(height: 10),
            TextFormField(
              controller: _paid,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: s.paid, prefixText: '₹ '),
              validator: (value) {
                if (value == null || value.trim().isEmpty) return null;
                final paid = _tryCents(value);
                if (paid == null || paid > _computedAmount) {
                  return s.amountExceedsTotal;
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _paymentMethod,
              decoration: InputDecoration(labelText: s.paymentMethod),
              items: [
                DropdownMenuItem(value: 'Cash', child: Text(s.cash)),
                DropdownMenuItem(value: 'UPI', child: Text(s.upi)),
                DropdownMenuItem(value: 'Card', child: Text(s.card)),
                DropdownMenuItem(value: 'Other', child: Text(s.other)),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _paymentMethod = value);
              },
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _chooseDate,
              icon: const Icon(Icons.calendar_month_outlined),
              label: Text(
                '${s.date}: ${DateFormat.yMMMd(s.languageCode).format(_date)}',
              ),
            ),
            const SizedBox(height: 10),
            _field(_notes, s.notes, maxLines: 2),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(s.save),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    int maxLines = 1,
    bool currency = false,
  }) => TextFormField(
    controller: controller,
    keyboardType: keyboardType,
    validator: validator,
    maxLines: maxLines,
    decoration: InputDecoration(
      labelText: label,
      prefixText: currency ? '₹ ' : null,
    ),
  );
}
