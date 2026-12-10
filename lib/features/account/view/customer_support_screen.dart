import 'package:material_ui/material_ui.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/support/support_components.dart';

class CustomerSupportScreen extends StatefulWidget {
  const CustomerSupportScreen({super.key});

  @override
  State<CustomerSupportScreen> createState() => _CustomerSupportScreenState();
}

class _CustomerSupportScreenState extends State<CustomerSupportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _searchController = TextEditingController();
  final _bookingController = TextEditingController();
  final _issueController = TextEditingController();
  String _category = 'Cancellation & Refund';
  String _searchQuery = '';

  static const _faqs = <({String question, String answer})>[
    (
      question: 'How fast are flight & bus refunds?',
      answer: 'Instant wallet credits process within 5 minutes. Bank & UPI refunds reflect within 24–48 hours with zero hidden deductions.',
    ),
    (
      question: 'Where do I track my Volvo 9600 coach?',
      answer: 'Open My Trips and tap Live GPS 60 minutes before departure to view boarding point pins and driver contact details.',
    ),
    (
      question: 'How does Safe Drive Cover protect me?',
      answer: 'Covers missed connections, coach delays over 2 hours, and 24h free hotel cancellation with instant rebooking.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_updateSearch);
  }

  @override
  void dispose() {
    _searchController.removeListener(_updateSearch);
    _searchController.dispose();
    _bookingController.dispose();
    _issueController.dispose();
    super.dispose();
  }

  void _updateSearch() {
    setState(() => _searchQuery = _searchController.text.trim().toLowerCase());
  }

  List<({String question, String answer})> get _filteredFaqs {
    if (_searchQuery.isEmpty) return _faqs;
    return _faqs
        .where(
          (faq) =>
              faq.question.toLowerCase().contains(_searchQuery) ||
              faq.answer.toLowerCase().contains(_searchQuery),
        )
        .toList();
  }

  void _showAction(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _submitTicket() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final pnr = _bookingController.text.trim();
    _showAction('Ticket for $pnr submitted. We will reply within 15 minutes.');
    _bookingController.clear();
    _issueController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SupportHeader(
              onBack: () => Navigator.of(context).maybePop(),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.base,
              AppSpacing.md,
              AppSpacing.base,
              AppSpacing.lg,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Transform.translate(
                  offset: const Offset(0, -20),
                  child: SupportSearchField(controller: _searchController),
                ),
                Transform.translate(
                  offset: const Offset(0, -8),
                  child: ActiveTripSupportCard(
                    onReschedule: () => _showAction(
                      'Reschedule and cancellation options opened.',
                    ),
                    onTrackRefund: () =>
                        _showAction('Refund status: Processing, PNR SD84920.'),
                  ),
                ),
                Text(
                  'Talk to Us Instantly',
                  style: AppTypography.sectionHeading,
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: InstantSupportCard(
                        title: 'WhatsApp Desk',
                        subtitle: 'Avg. reply in 1 min',
                        actionLabel: 'Chat Now',
                        icon: Icons.chat_rounded,
                        color: AppColors.success,
                        onTap: () =>
                            _showAction('WhatsApp Desk opened for live chat.'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: InstantSupportCard(
                        title: 'Call Concierge',
                        subtitle: '+91 98765 4321',
                        actionLabel: 'Call 24x7',
                        icon: Icons.call_rounded,
                        color: AppColors.skyPrimary,
                        onTap: () => _showAction('Calling +91 98765 4321...'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Help by Service', style: AppTypography.sectionHeading),
                const SizedBox(height: AppSpacing.sm),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: AppSpacing.sm,
                  crossAxisSpacing: AppSpacing.sm,
                  childAspectRatio: 1.75,
                  children: [
                    SupportServiceTile(
                      title: 'Flights',
                      subtitle: 'Baggage & PNR',
                      icon: Icons.flight_takeoff_rounded,
                      onTap: () => _showAction('Flight support selected.'),
                    ),
                    SupportServiceTile(
                      title: 'Hotels',
                      subtitle: 'Check-in & stays',
                      icon: Icons.hotel_rounded,
                      onTap: () => _showAction('Hotel support selected.'),
                    ),
                    SupportServiceTile(
                      title: 'Buses',
                      subtitle: 'GPS & 3D seats',
                      icon: Icons.directions_bus_rounded,
                      onTap: () => _showAction('Bus support selected.'),
                    ),
                    SupportServiceTile(
                      title: 'Packages',
                      subtitle: 'Tours & transfers',
                      icon: Icons.explore_rounded,
                      onTap: () => _showAction('Package support selected.'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Popular Questions', style: AppTypography.sectionHeading),
                const SizedBox(height: AppSpacing.sm),
                SupportFaqSection(items: _filteredFaqs),
                const SizedBox(height: AppSpacing.lg),
                _SupportTicketForm(
                  formKey: _formKey,
                  bookingController: _bookingController,
                  issueController: _issueController,
                  category: _category,
                  onCategoryChanged: (value) {
                    if (value != null) setState(() => _category = value);
                  },
                  onSubmit: _submitTicket,
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _SupportTicketForm extends StatelessWidget {
  const _SupportTicketForm({
    required this.formKey,
    required this.bookingController,
    required this.issueController,
    required this.category,
    required this.onCategoryChanged,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController bookingController;
  final TextEditingController issueController;
  final String category;
  final ValueChanged<String?> onCategoryChanged;
  final VoidCallback onSubmit;

  static const categories = <String>[
    'Cancellation & Refund',
    'Date / Seat Reschedule',
    'Payment & Promo Code',
    'Hotel Check-in Assistance',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.xlBorder,
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Raise a Support Ticket', style: AppTypography.sectionHeading),
            const SizedBox(height: 2),
            Text(
              'Our Navrangpura travel desk responds within 15 minutes.',
              style: AppTypography.bodySmall,
            ),
            const SizedBox(height: AppSpacing.base),
            TextFormField(
              controller: bookingController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'BOOKING ID / PNR',
                hintText: 'e.g. SD84920',
              ),
              validator: (value) => (value?.trim().length ?? 0) < 4
                  ? 'Enter a valid booking ID or PNR'
                  : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<String>(
              initialValue: category,
              decoration: const InputDecoration(labelText: 'ISSUE CATEGORY'),
              items: categories
                  .map(
                    (item) => DropdownMenuItem(value: item, child: Text(item)),
                  )
                  .toList(),
              onChanged: onCategoryChanged,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: issueController,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'HOW CAN WE HELP?',
                hintText: 'Describe your issue briefly...',
                alignLabelWithHint: true,
              ),
              validator: (value) => (value?.trim().length ?? 0) < 10
                  ? 'Describe the issue in at least 10 characters'
                  : null,
            ),
            const SizedBox(height: AppSpacing.base),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onSubmit,
                style: FilledButton.styleFrom(
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Submit Support Ticket'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
