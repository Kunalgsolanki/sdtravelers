import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../services/travel_document_pdf_file.dart';
import '../../../services/travel_document_pdf_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/travel_components.dart';
import '../controller/account_controller.dart';
import '../models/account_models.dart';
import 'travel_document_pdf_screen.dart';

class SavedTravellersScreen extends StatelessWidget {
  const SavedTravellersScreen({super.key});

  Future<void> _editTraveller(
    BuildContext context, [
    SavedTraveller? current,
  ]) async {
    final name = TextEditingController(text: current?.fullName ?? '');
    final phone = TextEditingController(text: current?.phone ?? '');
    final email = TextEditingController(text: current?.email ?? '');
    final relationship = TextEditingController(
      text: current?.relationship ?? '',
    );
    final formKey = GlobalKey<FormState>();
    final traveller = await showDialog<SavedTraveller>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          current == null ? 'Add traveller' : 'Edit traveller',
          style: AppTypography.cardHeading,
        ),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Full name'),
                  validator: (value) => (value?.trim().length ?? 0) < 2
                      ? 'Enter a full name'
                      : null,
                ),
                TextFormField(
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone'),
                ),
                TextFormField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                TextFormField(
                  controller: relationship,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Relationship (optional)',
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.of(dialogContext).pop(
                SavedTraveller(
                  id:
                      current?.id ??
                      DateTime.now().microsecondsSinceEpoch.toString(),
                  fullName: name.text.trim(),
                  phone: phone.text.trim(),
                  email: email.text.trim().toLowerCase(),
                  relationship: relationship.text.trim().isEmpty
                      ? 'Other'
                      : relationship.text.trim(),
                ),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    name.dispose();
    phone.dispose();
    email.dispose();
    relationship.dispose();
    if (traveller == null || !context.mounted) return;
    try {
      if (!Get.isRegistered<AccountController>()) {
        AccountBinding().dependencies();
      }
      await Get.find<AccountController>().saveTraveller(traveller);
    } on Object catch (error) {
      if (!context.mounted) return;
      _showError(context, 'Could not save traveller: $error');
    }
  }

  Future<void> _removeTraveller(
    BuildContext context,
    SavedTraveller traveller,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Remove traveller?', style: AppTypography.cardHeading),
        content: Text(
          'Remove ${traveller.fullName} from your saved travellers?',
          style: AppTypography.bodySmall,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      if (!Get.isRegistered<AccountController>()) {
        AccountBinding().dependencies();
      }
      await Get.find<AccountController>().removeTraveller(traveller.id);
    } on Object catch (error) {
      if (!context.mounted) return;
      _showError(context, 'Could not remove traveller: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<AccountController>()) {
      AccountBinding().dependencies();
    }
    final account = Get.find<AccountController>();
    return Obx(() => Scaffold(
      appBar: AppBar(
        title: Text('Saved travellers', style: AppTypography.cardHeading),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: account.isLoading.value ? null : () => _editTraveller(context),
        icon: Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add traveller'),
      ),
      body: _AccountListBody(
        isLoading: account.isLoading.value,
        error: account.error.value,
        onRetry: account.load,
        isEmpty: account.travellers.isEmpty,
        emptyTitle: 'No saved travellers yet',
        emptyMessage: 'Add companions to make future bookings faster.',
        children: account.travellers
            .map(
              (traveller) => Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Icon(Icons.person_outline_rounded),
                  ),
                  title: Text(
                    traveller.fullName,
                    style: AppTypography.cardHeading,
                  ),
                  subtitle: Text(
                    [
                      traveller.relationship,
                      if (traveller.phone.isNotEmpty) traveller.phone,
                      if (traveller.email.isNotEmpty) traveller.email,
                    ].join(' · '),
                    style: AppTypography.caption,
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (action) {
                      if (action == 'edit') _editTraveller(context, traveller);
                      if (action == 'remove') {
                        _removeTraveller(context, traveller);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'remove', child: Text('Remove')),
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      ),
    ));
  }
}

class TravelDocumentsScreen extends StatelessWidget {
  const TravelDocumentsScreen({super.key});

  static const _documentTypes = ['Passport', 'PAN', 'Visa', 'Other'];
  static final _pdfService = TravelDocumentPdfService();

  Future<void> _editDocument(
    BuildContext context, [
    TravelDocument? current,
  ]) async {
    final id = current?.id ?? DateTime.now().microsecondsSinceEpoch.toString();
    final result = await showDialog<_TravelDocumentFormResult>(
      context: context,
      builder: (_) => _TravelDocumentFormDialog(id: id, current: current),
    );
    if (result == null || !context.mounted) return;

    StoredTravelDocumentPdf? pickedPdf;
    final selectedFile = result.selectedFile;
    if (selectedFile != null) {
      try {
        pickedPdf = await _pdfService.storePickedPdf(selectedFile, id);
      } on Object catch (error) {
        if (!context.mounted) return;
        _showError(context, 'Could not store the selected PDF: $error');
        return;
      }
    }

    if (!context.mounted) {
      if (pickedPdf != null) await _pdfService.delete(pickedPdf.path);
      return;
    }
    final document = TravelDocument(
      id: id,
      type: result.type,
      holderName: result.holderName,
      expiryDate: result.expiryDate,
      filePath: pickedPdf?.path ?? current?.filePath,
      fileName: pickedPdf?.fileName ?? current?.fileName,
    );
    try {
      if (!Get.isRegistered<AccountController>()) {
        AccountBinding().dependencies();
      }
      await Get.find<AccountController>().saveDocument(document);
    } on Object catch (error) {
      if (pickedPdf != null) await _discardPickedPdf(context, pickedPdf);
      if (!context.mounted) return;
      _showError(context, 'Could not save document: $error');
      return;
    }
    final previousFilePath = current?.filePath;
    if (pickedPdf != null && previousFilePath != null) {
      try {
        await _pdfService.delete(previousFilePath);
      } on Object catch (error) {
        if (!context.mounted) return;
        _showError(
          context,
          'Document updated, but its previous PDF could not be removed: $error',
        );
      }
    }
  }

  Future<void> _discardPickedPdf(
    BuildContext context,
    StoredTravelDocumentPdf pdf,
  ) async {
    try {
      await _pdfService.delete(pdf.path);
    } on Object catch (error) {
      if (!context.mounted) return;
      _showError(context, 'Could not remove the unlinked PDF copy: $error');
    }
  }

  void _openPdf(BuildContext context, TravelDocument document) {
    Navigator.of(context)
        .pushNamed(AppRoutes.accountDocumentPreview, arguments: document);
  }

  Future<void> _removeDocument(
    BuildContext context,
    TravelDocument document,
  ) async {
    try {
      if (!Get.isRegistered<AccountController>()) {
        AccountBinding().dependencies();
      }
      await Get.find<AccountController>().removeDocument(document.id);
    } on Object catch (error) {
      if (!context.mounted) return;
      _showError(context, 'Could not remove document details: $error');
      return;
    }
    if (document.filePath != null) {
      try {
        await _pdfService.delete(document.filePath!);
      } on Object catch (error) {
        if (!context.mounted) return;
        _showError(
          context,
          'Document removed, but its PDF could not be deleted: $error',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<AccountController>()) {
      AccountBinding().dependencies();
    }
    final account = Get.find<AccountController>();
    return Obx(() => Scaffold(
      appBar: AppBar(
        title: Text('Travel documents', style: AppTypography.cardHeading),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: account.isLoading.value ? null : () => _editDocument(context),
        icon: Icon(Icons.add_rounded),
        label: const Text('Add document'),
      ),
      body: _AccountListBody(
        isLoading: account.isLoading.value,
        error: account.error.value,
        onRetry: account.load,
        isEmpty: account.documents.isEmpty,
        emptyTitle: 'No documents saved',
        emptyMessage: 'Keep travel documents together and preview their PDFs.',
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.figmaSkyTint,
              borderRadius: AppRadius.largeBorder,
            ),
            child: Text(
              'PDFs are stored in this app on your device and are not uploaded to a server.',
              style: AppTypography.bodySmall,
            ),
          ),
          ...account.documents.map(
            (document) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: TravelSurfaceCard(
                padding: EdgeInsets.zero,
                onTap: document.filePath == null
                    ? () => _editDocument(context, document)
                    : () => _openPdf(context, document),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.figmaSkyTint,
                    child: Icon(
                      Icons.picture_as_pdf_outlined,
                      color: AppColors.skyPrimary,
                    ),
                  ),
                  title: Text(document.type, style: AppTypography.cardHeading),
                  subtitle: Text(
                    '${document.holderName}'
                    '${document.expiryDate == null ? '' : ' · Expires ${document.expiryDate}'}'
                    '\n${document.fileName ?? 'No PDF attached · Tap to add one'}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption,
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (action) {
                      if (action == 'edit') _editDocument(context, document);
                      if (action == 'view' && document.filePath != null) {
                        _openPdf(context, document);
                      }
                      if (action == 'remove') {
                        _removeDocument(context, document);
                      }
                    },
                    itemBuilder: (_) => [
                      if (document.filePath != null)
                        const PopupMenuItem(
                          value: 'view',
                          child: Text('View PDF'),
                        ),
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit / attach PDF'),
                      ),
                      const PopupMenuItem(
                        value: 'remove',
                        child: Text('Remove'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ));
  }
}

class _TravelDocumentFormResult {
  const _TravelDocumentFormResult({
    required this.type,
    required this.holderName,
    required this.expiryDate,
    required this.selectedFile,
  });

  final String type;
  final String holderName;
  final String? expiryDate;
  final PlatformFile? selectedFile;
}

class _TravelDocumentFormDialog extends StatefulWidget {
  const _TravelDocumentFormDialog({required this.id, this.current});

  final String id;
  final TravelDocument? current;

  @override
  State<_TravelDocumentFormDialog> createState() =>
      _TravelDocumentFormDialogState();
}

class _TravelDocumentFormDialogState extends State<_TravelDocumentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _holderController;
  late final TextEditingController _expiryController;
  late String _type;
  PlatformFile? _selectedFile;

  @override
  void initState() {
    super.initState();
    _holderController = TextEditingController(
      text: widget.current?.holderName ?? '',
    );
    _expiryController = TextEditingController(
      text: widget.current?.expiryDate ?? '',
    );
    _type = TravelDocumentsScreen._documentTypes.contains(widget.current?.type)
        ? widget.current!.type
        : 'Passport';
  }

  @override
  void dispose() {
    _holderController.dispose();
    _expiryController.dispose();
    super.dispose();
  }

  Future<void> _selectPdf(FormFieldState<PlatformFile> field) async {
    try {
      final selected = await TravelDocumentsScreen._pdfService.pickPdf();
      if (selected == null || !mounted) return;
      setState(() => _selectedFile = selected);
      field.didChange(selected);
      field.validate();
    } on Object catch (error) {
      if (!mounted) return;
      _showError(context, 'Could not attach the PDF: $error');
    }
  }

  Future<void> _viewPdf() async {
    final selected = _selectedFile;
    final current = widget.current;
    if (selected == null && current?.filePath == null) return;

    try {
      final bytes = selected != null
          ? await selected.readAsBytes()
          : await TravelDocumentsScreen._pdfService.read(current!.filePath!);
      if (!mounted) return;
      final previewDocument = TravelDocument(
        id: widget.id,
        type: _type,
        holderName: _holderController.text.trim().isEmpty
            ? 'Document preview'
            : _holderController.text.trim(),
        fileName: selected?.name ?? current?.fileName,
      );
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => TravelDocumentPdfScreen(
            document: previewDocument,
            previewBytes: bytes,
          ),
        ),
      );
    } on Object catch (error) {
      if (!mounted) return;
      _showError(context, 'Could not open this PDF: $error');
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      _TravelDocumentFormResult(
        type: _type,
        holderName: _holderController.text.trim(),
        expiryDate: _expiryController.text.trim().isEmpty
            ? null
            : _expiryController.text.trim(),
        selectedFile: _selectedFile,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.current;
    return AlertDialog(
      title: Text(
        current == null ? 'Add travel document' : 'Edit travel document',
        style: AppTypography.cardHeading,
      ),
      content: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _type,
                decoration: const InputDecoration(labelText: 'Document'),
                items: TravelDocumentsScreen._documentTypes
                    .map(
                      (item) =>
                          DropdownMenuItem(value: item, child: Text(item)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _type = value);
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _holderController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Document holder'),
                validator: (value) => (value?.trim().length ?? 0) < 2
                    ? 'Enter the document holder name'
                    : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _expiryController,
                decoration: const InputDecoration(
                  labelText: 'Expiry date (optional)',
                  hintText: 'YYYY-MM-DD',
                ),
                validator: (value) {
                  final date = value?.trim() ?? '';
                  if (date.isEmpty || DateTime.tryParse(date) != null) {
                    return null;
                  }
                  return 'Use YYYY-MM-DD';
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              FormField<PlatformFile>(
                validator: (_) =>
                    _selectedFile == null && current?.filePath == null
                    ? 'Attach a PDF to continue'
                    : null,
                builder: (field) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TravelSurfaceCard(
                      color: AppColors.figmaSkyTint,
                      onTap: () => _selectPdf(field),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        leading: Icon(
                          Icons.picture_as_pdf_outlined,
                          color: AppColors.skyPrimary,
                        ),
                        title: Text(
                          _selectedFile?.name ??
                              current?.fileName ??
                              'Attach a PDF',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.cardHeading,
                        ),
                        subtitle: Text(
                          'PDF required · Stored on this device',
                          style: AppTypography.caption,
                        ),
                        trailing: Icon(
                          _selectedFile != null || current?.filePath != null
                              ? Icons.check_circle_outline_rounded
                              : Icons.upload_file_rounded,
                          color: AppColors.skyPrimary,
                        ),
                      ),
                    ),
                    if (_selectedFile != null || current?.filePath != null)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: _viewPdf,
                          icon: Icon(Icons.visibility_outlined),
                          label: const Text('View PDF'),
                        ),
                      ),
                    if (field.errorText != null)
                      Padding(
                        padding: const EdgeInsets.only(
                          left: AppSpacing.sm,
                          top: AppSpacing.xs,
                        ),
                        child: Text(
                          field.errorText!,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}

class PriceAlertsScreen extends StatelessWidget {
  const PriceAlertsScreen({super.key});

  Future<void> _addAlert(BuildContext context) async {
    final origin = TextEditingController();
    final destination = TextEditingController();
    final target = TextEditingController();
    if (!Get.isRegistered<AccountController>()) {
      AccountBinding().dependencies();
    }
    final currency =
        Get.find<AccountController>().preferences.value.currencyCode;
    final formKey = GlobalKey<FormState>();
    final alert = await showDialog<PriceAlert>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Save a fare target', style: AppTypography.cardHeading),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: origin,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'From'),
                validator: _required,
              ),
              TextFormField(
                controller: destination,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'To'),
                validator: _required,
              ),
              TextFormField(
                controller: target,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Target price'),
                validator: (value) {
                  final amount = int.tryParse(value ?? '');
                  return amount == null || amount < 1
                      ? 'Enter a valid target price'
                      : null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.of(dialogContext).pop(
                PriceAlert(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  origin: origin.text.trim(),
                  destination: destination.text.trim(),
                  targetPrice: int.parse(target.text),
                  currencyCode: currency,
                ),
              );
            },
            child: const Text('Save target'),
          ),
        ],
      ),
    );
    origin.dispose();
    destination.dispose();
    target.dispose();
    if (alert == null || !context.mounted) return;
    try {
      await Get.find<AccountController>().savePriceAlert(alert);
    } on Object catch (error) {
      if (!context.mounted) return;
      _showError(context, 'Could not save fare target: $error');
    }
  }

  Future<void> _removeAlert(BuildContext context, PriceAlert alert) async {
    try {
      if (!Get.isRegistered<AccountController>()) {
        AccountBinding().dependencies();
      }
      await Get.find<AccountController>().removePriceAlert(alert.id);
    } on Object catch (error) {
      if (!context.mounted) return;
      _showError(context, 'Could not remove fare target: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<AccountController>()) {
      AccountBinding().dependencies();
    }
    final account = Get.find<AccountController>();
    return Obx(() => Scaffold(
      appBar: AppBar(
        title: Text('Price alerts', style: AppTypography.cardHeading),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: account.isLoading.value ? null : () => _addAlert(context),
        icon: Icon(Icons.add_alert_rounded),
        label: const Text('Save target'),
      ),
      body: _AccountListBody(
        isLoading: account.isLoading.value,
        error: account.error.value,
        onRetry: account.load,
        isEmpty: account.priceAlerts.isEmpty,
        emptyTitle: 'No fare targets saved',
        emptyMessage: 'Save a route and target price to keep it handy.',
        children: [
          const _MonitoringNotice(),
          ...account.priceAlerts.map(
            (alert) => Card(
              child: ListTile(
                leading: Icon(
                  Icons.notifications_none_rounded,
                  color: AppColors.skyPrimary,
                ),
                title: Text(
                  '${alert.origin} → ${alert.destination}',
                  style: AppTypography.cardHeading,
                ),
                subtitle: Text(
                  'Target: ${NumberFormat.simpleCurrency(name: alert.currencyCode, decimalDigits: 0).format(alert.targetPrice)} · Saved locally',
                  style: AppTypography.caption,
                ),
                trailing: IconButton(
                  tooltip: 'Remove target',
                  onPressed: () => _removeAlert(context, alert),
                  icon: Icon(Icons.delete_outline_rounded),
                ),
              ),
            ),
          ),
        ],
      ),
    ));
  }
}

class _MonitoringNotice extends StatelessWidget {
  const _MonitoringNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.figmaSkyTint,
        borderRadius: AppRadius.largeBorder,
      ),
      child: Text(
        'These are saved targets only. Automatic fare monitoring and notifications are not connected yet.',
        style: AppTypography.bodySmall,
      ),
    );
  }
}

class _AccountListBody extends StatelessWidget {
  const _AccountListBody({
    required this.isLoading,
    required this.error,
    required this.onRetry,
    required this.isEmpty,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.children,
  });

  final bool isLoading;
  final String? error;
  final VoidCallback onRetry;
  final bool isEmpty;
  final String emptyTitle;
  final String emptyMessage;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Could not load saved account data.',
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }
    if (isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ...children,
              Icon(Icons.inbox_outlined, color: AppColors.skyPrimary, size: 36),
              const SizedBox(height: AppSpacing.sm),
              Text(emptyTitle, style: AppTypography.cardHeading),
              const SizedBox(height: AppSpacing.xs),
              Text(
                emptyMessage,
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall,
              ),
            ],
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: children,
    );
  }
}

String? _required(String? value) =>
    value?.trim().isNotEmpty == true ? null : 'This field is required';

void _showError(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
