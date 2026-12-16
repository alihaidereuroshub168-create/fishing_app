import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../core/l10n.dart';
import '../../data/api/api_client.dart';
import '../../data/models/delivery_slot.dart';
import '../../data/models/order.dart';
import '../../data/repositories/delivery_provider.dart';
import '../../widgets/primary_pill_button.dart';
import '../../widgets/quantity_stepper.dart';
import '../historial/orders_provider.dart';
import '../home/tab_provider.dart';
import 'cart_provider.dart';

/// Cart: product lines with steppers, delivery details and "Place order".
class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final TextEditingController _commentController = TextEditingController();

  int _dayOffset = 0; // 0 = today, 1 = tomorrow
  String _localId = '';
  String _slotId = '';
  bool _placing = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  DateTime _deliveryDate() {
    final DateTime now = DateTime.now();
    return DateTime(now.year, now.month, now.day + _dayOffset);
  }

  Local? _selectedLocal(List<Local> locals) {
    if (locals.isEmpty) return null;
    for (final Local l in locals) {
      if (l.id == _localId) return l;
    }
    return locals.first;
  }

  TimeSlot? _selectedSlot(List<TimeSlot> slots) {
    if (slots.isEmpty) return null;
    for (final TimeSlot s in slots) {
      if (s.id == _slotId) return s;
    }
    return slots.first;
  }

  Future<void> _placeOrder() async {
    final Map<String, CartLine> cart = ref.read(cartProvider);
    if (cart.isEmpty || _placing) return;
    final L10n l = L10n(ref.read(languageProvider));

    final List<Local> locals = ref.read(localsProvider).value ?? const [];
    final List<TimeSlot> slots = ref.read(timeSlotsProvider).value ?? const [];
    final Local? local = _selectedLocal(locals);
    final TimeSlot? slot = _selectedSlot(slots);
    if (local == null || slot == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.deliveryLoadError)));
      return;
    }
    final String comment = _commentController.text.trim();

    setState(() => _placing = true);
    try {
      await ref
          .read(ordersProvider.notifier)
          .placeOrder(
            deliveryDate: _deliveryDate(),
            timeSlot: slot.label,
            local: local.name,
            items: [
              for (final CartLine line in cart.values)
                OrderItem(
                  productId: line.productId,
                  name: line.name,
                  quantity: line.quantity,
                  unit: line.unit,
                  note: line.note,
                ),
            ],
            comment: comment.isEmpty ? null : comment,
          );

      if (!mounted) return;
      ref.read(cartProvider.notifier).clear();
      _commentController.clear();
      setState(() {
        _placing = false;
        _dayOffset = 0;
        _localId = '';
        _slotId = '';
      });
      ref.read(selectedTabProvider.notifier).select(1);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.orderPlaced)));
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _placing = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, CartLine> cart = ref.watch(cartProvider);
    final List<CartLine> lines = cart.values.toList();
    final L10n l = L10n(ref.watch(languageProvider));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildHeader(l),
              Expanded(
                child: lines.isEmpty
                    ? _buildEmpty(l)
                    : SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final CartLine line in lines)
                              _buildLine(line, l),
                            _buildDeliverySection(l),
                          ],
                        ),
                      ),
              ),
              if (lines.isNotEmpty) _buildBottomBar(l),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(L10n l) {
    return Container(
      width: double.infinity,
      color: AppColors.white,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            l.cartTitle,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: AppColors.headingInk,
            ),
          ),
          Positioned(
            left: 2,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => ref.read(selectedTabProvider.notifier).select(0),
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(
                  Icons.chevron_left,
                  size: 26,
                  color: AppColors.headingInk,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(L10n l) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.shopping_cart_outlined,
            size: 56,
            color: AppColors.grayLabel,
          ),
          const SizedBox(height: 14),
          Text(
            l.cartEmpty,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.bodyText,
            ),
          ),
          const SizedBox(height: 22),
          PrimaryPillButton(
            label: l.addProducts,
            onPressed: () => ref.read(selectedTabProvider.notifier).select(0),
          ),
        ],
      ),
    );
  }

  Widget _buildLine(CartLine line, L10n l) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    line.name,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.bodyText,
                    ),
                  ),
                  if (line.note != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        line.note!,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                          color: AppColors.grayLabel,
                        ),
                      ),
                    ),
                  const SizedBox(height: 4),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _editNote(line, l),
                    child: Text(
                      line.note == null ? l.addNote : l.editNote,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          QuantityStepper(
            quantity: line.quantity,
            unit: line.unit,
            onMinus: () => ref
                .read(cartProvider.notifier)
                .changeLineQty(line.productId, -1),
            onPlus: () => ref
                .read(cartProvider.notifier)
                .changeLineQty(line.productId, 1),
          ),
        ],
      ),
    );
  }

  Future<void> _editNote(CartLine line, L10n l) async {
    final String? result = await showDialog<String>(
      context: context,
      builder: (_) => _NoteDialog(initial: line.note ?? '', l: l),
    );
    if (result == null) return;
    ref.read(cartProvider.notifier).setNote(line.productId, result);
  }

  Widget _buildDeliverySection(L10n l) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.deliveryDetails,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 14),
          _Label(l.date),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            children: [
              _ChoiceChip(
                label: l.today,
                selected: _dayOffset == 0,
                onTap: () => setState(() => _dayOffset = 0),
              ),
              _ChoiceChip(
                label: l.tomorrow,
                selected: _dayOffset == 1,
                onTap: () => setState(() => _dayOffset = 1),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _Label(l.local),
          const SizedBox(height: 8),
          _buildLocals(l),
          const SizedBox(height: 16),
          _Label(l.timeSlot),
          const SizedBox(height: 8),
          _buildTimeSlots(l),
          const SizedBox(height: 16),
          _Label(l.comment),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: TextField(
              controller: _commentController,
              maxLines: 3,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 14.5,
                color: AppColors.bodyText,
              ),
              decoration: InputDecoration(
                hintText: l.commentHint,
                hintStyle: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14.5,
                  color: AppColors.grayLabel,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocals(L10n l) {
    final AsyncValue<List<Local>> localsAsync = ref.watch(localsProvider);
    return localsAsync.when(
      loading: () => const _OptionLoader(),
      error: (Object e, StackTrace _) => _OptionError(
        message: e.toString(),
        retryLabel: l.retry,
        onRetry: () => ref.invalidate(localsProvider),
      ),
      data: (List<Local> locals) {
        final String selected = _selectedLocal(locals)?.id ?? '';
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final Local local in locals)
              _ChoiceChip(
                label: local.name,
                selected: selected == local.id,
                onTap: () => setState(() => _localId = local.id),
              ),
          ],
        );
      },
    );
  }

  Widget _buildTimeSlots(L10n l) {
    final AsyncValue<List<TimeSlot>> slotsAsync = ref.watch(timeSlotsProvider);
    return slotsAsync.when(
      loading: () => const _OptionLoader(),
      error: (Object e, StackTrace _) => _OptionError(
        message: e.toString(),
        retryLabel: l.retry,
        onRetry: () => ref.invalidate(timeSlotsProvider),
      ),
      data: (List<TimeSlot> slots) {
        final String selected = _selectedSlot(slots)?.id ?? '';
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final TimeSlot slot in slots)
              _ChoiceChip(
                label: slot.label,
                selected: selected == slot.id,
                onTap: () => setState(() => _slotId = slot.id),
              ),
          ],
        );
      },
    );
  }

  Widget _buildBottomBar(L10n l) {
    final Map<String, CartLine> cart = ref.read(cartProvider);
    final int units = cart.values.fold<int>(
      0,
      (sum, line) => sum + line.quantity,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(0, 18, 0, 30),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: AppColors.bodyText.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l.summary(cart.length, units),
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.grayLabel,
              ),
            ),
            const SizedBox(height: 12),
            PrimaryPillButton(
              label: _placing ? l.placing : l.placeOrder,
              onPressed: _placing ? null : _placeOrder,
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        color: AppColors.bodyText,
      ),
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.white,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.white : AppColors.bodyText,
          ),
        ),
      ),
    );
  }
}

class _NoteDialog extends StatefulWidget {
  const _NoteDialog({required this.initial, required this.l});

  final String initial;
  final L10n l;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initial);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final L10n l = widget.l;
    return AlertDialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        l.noteDialogTitle,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: AppColors.headingInk,
        ),
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLines: 3,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 15,
          color: AppColors.bodyText,
        ),
        decoration: InputDecoration(
          hintText: l.noteHint,
          hintStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 15,
            color: AppColors.inputHint,
          ),
          filled: true,
          fillColor: AppColors.inputFill,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.2),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            l.cancel,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
              color: AppColors.grayLabel,
            ),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(
            l.save,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}

class _OptionLoader extends StatelessWidget {
  const _OptionLoader();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }
}

class _OptionError extends StatelessWidget {
  const _OptionError({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            message,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13.5,
              color: AppColors.grayLabel,
            ),
          ),
        ),
        TextButton(
          onPressed: onRetry,
          child: Text(
            retryLabel,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}
