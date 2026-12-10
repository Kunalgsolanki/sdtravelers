import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import 'wallet_controller.dart';
import 'wallet_model.dart';

class WalletHomeScreen extends StatelessWidget {
  const WalletHomeScreen({super.key});

  WalletController _walletController() {
    if (!Get.isRegistered<WalletController>()) {
      WalletBinding().dependencies();
    }
    return Get.find<WalletController>();
  }

  @override
  Widget build(BuildContext context) {
    final wallet = _walletController();
    return Obx(() => Scaffold(
      appBar: AppBar(title: const Text('My wallet')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.heroNavy,
              borderRadius: AppRadius.xlBorder,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Available balance',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '₹${wallet.balance}',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton.icon(
                  onPressed: () => _addMoney(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add money'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Cashback earned',
                  value: '₹${wallet.cashbackEarned}',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _StatCard(
                  title: 'Total spent',
                  value: '₹${wallet.totalSpent}',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Transaction history',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (wallet.transactions.isEmpty)
            const _TransactionTile(
              title: 'Welcome wallet balance',
              subtitle: 'Demo balance · not a payment',
              amount: '+₹2,450',
              icon: Icons.card_giftcard_outlined,
            )
          else
            ...wallet.transactions.map((item) {
              final debit = item.kind == WalletTransactionKind.debit;
              return _TransactionTile(
                title: item.title,
                subtitle:
                    '${item.kind.name} · ${MaterialLocalizations.of(context).formatShortDate(item.date)}',
                amount: '${debit ? '−' : '+'}₹${item.amount}',
                icon: debit
                    ? Icons.shopping_bag_outlined
                    : Icons.add_card_outlined,
              );
            }),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Demo wallet only. Adding money here does not process a real payment.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    ));
  }

  Future<void> _addMoney(BuildContext context) async {
    final amount = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Add demo funds',
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final value in [500, 1000, 2000])
                ListTile(
                  leading: const Icon(Icons.add_circle_outline_rounded),
                  title: Text('₹$value'),
                  onTap: () => Navigator.pop(sheetContext, value),
                ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'This is a local demo; no payment will be made.',
                style: Theme.of(sheetContext).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
    if (amount == null || !context.mounted) return;
    try {
      await _walletController().addMockFunds(amount);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('₹$amount demo funds added to your wallet.')),
      );
    } on Object catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update wallet: $error')),
      );
    }
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.title, required this.value});
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.surface,
      border: Border.all(color: AppColors.borderSubtle),
      borderRadius: AppRadius.largeBorder,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: AppSpacing.xs),
        Text(value, style: Theme.of(context).textTheme.titleMedium),
      ],
    ),
  );
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.icon,
  });
  final String title;
  final String subtitle;
  final String amount;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: AppSpacing.xs),
    child: ListTile(
      leading: Icon(icon, color: AppColors.skyPrimary),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Text(amount, style: Theme.of(context).textTheme.titleSmall),
    ),
  );
}
