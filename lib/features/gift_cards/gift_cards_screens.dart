import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import 'gift_cards_controller.dart';
import 'gift_cards_model.dart';

class GiftCardsHomeScreen extends StatelessWidget {
  const GiftCardsHomeScreen({super.key});

  GiftCardsController _controller() {
    if (!Get.isRegistered<GiftCardsController>()) {
      GiftCardsBinding().dependencies();
    }
    return Get.find<GiftCardsController>();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller();
    return Obx(() {
      final cards = controller.cards;
      return Scaffold(
      appBar: AppBar(title: const Text('SD Travelers gift cards')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const GiftCardPurchaseScreen(),
          ),
        ),
        icon: const Icon(Icons.card_giftcard_rounded),
        label: const Text('Create a card'),
      ),
      body: cards.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.card_giftcard_outlined,
                      color: AppColors.skyPrimary,
                      size: 48,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Give someone a trip to remember',
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    const Text(
                      'Choose a design and amount to create a demo gift card.',
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                100,
              ),
              children: [
                for (final card in cards)
                  _GiftCardTile(
                    card: card,
                    onRedeem: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => GiftCardRedeemScreen(card: card),
                      ),
                    ),
                  ),
              ],
            ),
    );
    });
  }
}

class _GiftCardTile extends StatelessWidget {
  const _GiftCardTile({required this.card, required this.onRedeem});
  final TravelGiftCard card;
  final VoidCallback onRedeem;

  @override
  Widget build(BuildContext context) {
    final color = switch (card.design) {
      'Mountain trail' => const Color(0xFF155E63),
      'City lights' => const Color(0xFF43317E),
      _ => const Color(0xFF087E8B),
    };
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color, color.withValues(alpha: .72)]),
        borderRadius: AppRadius.xlBorder,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.flight_takeoff_rounded, color: Colors.white),
              const Spacer(),
              Text(card.design, style: const TextStyle(color: Colors.white70)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '₹${card.balance}',
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
          ),
          Text(
            'of ₹${card.amount} · ${card.balance == 0 ? 'Redeemed' : 'Available'}',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            card.code,
            style: const TextStyle(
              color: Colors.white,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: Text(
                  'For ${card.recipient}',
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
              TextButton(
                onPressed: card.balance == 0 ? null : onRedeem,
                child: const Text('Redeem'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class GiftCardPurchaseScreen extends StatefulWidget {
  const GiftCardPurchaseScreen({super.key});

  @override
  State<GiftCardPurchaseScreen> createState() => _GiftCardPurchaseScreenState();
}

class _GiftCardPurchaseScreenState extends State<GiftCardPurchaseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _recipient = TextEditingController();
  final _email = TextEditingController();
  final _message = TextEditingController();
  final _customAmount = TextEditingController();
  int? _amount = 1000;
  String _design = 'Coastal escape';
  bool _schedule = false;
  DateTime? _deliveryDate;

  @override
  void dispose() {
    _recipient.dispose();
    _email.dispose();
    _message.dispose();
    _customAmount.dispose();
    super.dispose();
  }

  int get _selectedAmount => _amount ?? int.tryParse(_customAmount.text) ?? 0;

  Future<void> _chooseDate() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (date != null) setState(() => _deliveryDate = date);
  }

  Future<void> _createCard() async {
    if (!_formKey.currentState!.validate()) return;
    if (_schedule && _deliveryDate == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Choose a delivery date.')));
      return;
    }
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Gift card preview'),
        content: Text(
          '$_design · ₹$_selectedAmount\nFor ${_recipient.text.trim()}\n\nThis demo creates a local preview card only. No payment or email will be sent.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Edit'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Create demo card'),
          ),
        ],
      ),
    );
    if (accepted != true || !mounted) return;
    try {
      if (!Get.isRegistered<GiftCardsController>()) {
        GiftCardsBinding().dependencies();
      }
      final card = await Get.find<GiftCardsController>().create(
        amount: _selectedAmount,
        recipient: _recipient.text.trim(),
        email: _email.text.trim(),
        message: _message.text.trim(),
        design: _design,
        deliveryDate: _schedule ? _deliveryDate : null,
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Demo card created'),
          content: SelectableText(
            'Code: ${card.code}\nValue: ₹${card.amount}\n\nThis is a local demo card. No payment was processed.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Done'),
            ),
          ],
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not create gift card: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Create gift card')),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          DropdownButtonFormField<String>(
            initialValue: _design,
            decoration: const InputDecoration(labelText: 'Design'),
            items: const [
              'Coastal escape',
              'Mountain trail',
              'City lights',
            ].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
            onChanged: (value) => setState(() => _design = value ?? _design),
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<int?>(
            initialValue: _amount,
            decoration: const InputDecoration(labelText: 'Amount'),
            items:
                const [500, 1000, 2000, 5000]
                    .map(
                      (v) =>
                          DropdownMenuItem<int?>(value: v, child: Text('₹$v')),
                    )
                    .toList()
                  ..add(
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Custom amount'),
                    ),
                  ),
            onChanged: (value) => setState(() => _amount = value),
          ),
          if (_amount == null) ...[
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: _customAmount,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Custom amount (₹)'),
              validator: (value) {
                if (_amount != null) return null;
                final parsed = int.tryParse(value ?? '');
                return parsed == null || parsed < 100 || parsed > 100000
                    ? 'Enter an amount from ₹100 to ₹100,000'
                    : null;
              },
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: _recipient,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Recipient name'),
            validator: (value) => (value?.trim().length ?? 0) < 2
                ? 'Enter a recipient name'
                : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Recipient email'),
            validator: (value) =>
                (value?.contains('@') ?? false) ? null : 'Enter a valid email',
          ),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: _message,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Personal message (optional)',
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Schedule delivery'),
            subtitle: Text(
              _schedule && _deliveryDate != null
                  ? 'Delivery: ${MaterialLocalizations.of(context).formatMediumDate(_deliveryDate!)}'
                  : 'Send now or choose a date',
            ),
            value: _schedule,
            onChanged: (value) => setState(() => _schedule = value),
          ),
          if (_schedule)
            OutlinedButton.icon(
              onPressed: _chooseDate,
              icon: const Icon(Icons.calendar_month_outlined),
              label: Text(
                _deliveryDate == null
                    ? 'Choose delivery date'
                    : MaterialLocalizations.of(context)
                          .formatMediumDate(_deliveryDate!),
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: _createCard,
            icon: const Icon(Icons.visibility_outlined),
            label: const Text('Preview gift card'),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Demo mode: creating a card is local only. It will not charge a payment method or email the recipient.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    ),
  );
}

class GiftCardRedeemScreen extends StatefulWidget {
  const GiftCardRedeemScreen({super.key, required this.card});
  final TravelGiftCard card;

  @override
  State<GiftCardRedeemScreen> createState() => _GiftCardRedeemScreenState();
}

class _GiftCardRedeemScreenState extends State<GiftCardRedeemScreen> {
  final _amount = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _redeem() async {
    final amount = int.tryParse(_amount.text.trim());
    if (amount == null || amount <= 0 || amount > widget.card.balance) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter an amount up to the available balance.'),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      if (!Get.isRegistered<GiftCardsController>()) {
        GiftCardsBinding().dependencies();
      }
      await Get.find<GiftCardsController>().redeem(widget.card.code, amount);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('₹$amount demo balance redeemed.')),
      );
      Navigator.of(context).pop();
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not redeem card: $error')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Redeem gift card')),
    body: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.card.design,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.xs),
          SelectableText(widget.card.code),
          const SizedBox(height: AppSpacing.md),
          Text('Available demo balance: ₹${widget.card.balance}'),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _amount,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Amount to redeem (₹)',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton(
            onPressed: _saving ? null : _redeem,
            child: Text(_saving ? 'Saving…' : 'Redeem demo balance'),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'This records a local demo redemption only; it is not connected to booking checkout.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    ),
  );
}
