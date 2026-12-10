import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/flight_booking_models.dart';
import '../../models/travel_booking_draft.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../utils/constants.dart';
import '../flights/controller/flight_booking_controller.dart';
import '../travel_booking/controller/travel_booking_controller.dart';
import 'reviews_controller.dart';
import 'reviews_model.dart';

class MyReviewsScreen extends StatelessWidget {
  const MyReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ReviewsController>()) {
      ReviewsBinding().dependencies();
    }
    final travelController = Get.find<TravelBookingController>();
    final flightController = Get.find<FlightBookingController>();
    final reviews = Get.find<ReviewsController>();

    return Obx(() {
      final bookings = travelController.confirmedBookings
          .where(
            (booking) =>
                booking.status == TravelBookingStatus.confirmed &&
                booking.paymentStatus == 'Paid' &&
                booking.travelDate.isBefore(DateTime.now()),
          )
          .toList();
      final flights = flightController.savedBookings
          .where((booking) {
            if (booking.status != BookingLifecycleStatus.confirmed) {
              return false;
            }
            final date = DateFormat('d MMM yyyy').tryParse(booking.travelDate);
            return date != null &&
                date.isBefore(DateUtils.dateOnly(DateTime.now()));
          })
          .map(
            (booking) => TravelBookingDraft(
              kind: TravelBookingKind.flight,
              title: '${booking.flight.departure} → ${booking.flight.arrival}',
              subtitle:
                  '${booking.flight.airline} ${booking.flight.flightNumber}',
              imageAsset: AppConstants.photoFlightWing,
              totalAmount: booking.fareBreakdown.total,
              summaryLines: const [],
              travelDate: DateFormat('d MMM yyyy').parse(booking.travelDate),
              bookingId: booking.bookingId,
              paymentStatus: 'Paid',
            ),
          );
      bookings.addAll(flights);
      // Subscribe to reviews changes inside Obx.
      reviews.reviews.length;

      return Scaffold(
      appBar: AppBar(title: const Text('My reviews')),
      body: bookings.isEmpty
          ? const _ReviewEmptyState()
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                Text(
                  'Trips eligible for a review',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final booking in bookings)
                  _BookingReviewCard(
                    booking: booking,
                    review: reviews.forBooking(booking.bookingId),
                  ),
              ],
            ),
    );
    });
  }
}

class _BookingReviewCard extends StatelessWidget {
  const _BookingReviewCard({required this.booking, required this.review});
  final TravelBookingDraft booking;
  final TravelReview? review;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (booking.imageAsset.isNotEmpty)
          Image.asset(
            booking.imageAsset,
            height: 128,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox(height: 16),
          ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                booking.title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Booking ${booking.bookingId} · ${DateFormat.yMMMd().format(booking.travelDate)}',
              ),
              const SizedBox(height: AppSpacing.sm),
              if (review == null)
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AddReviewScreen(booking: booking),
                    ),
                  ),
                  icon: const Icon(Icons.rate_review_outlined),
                  label: const Text('Write a review'),
                )
              else ...[
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: Color(0xFFFFB020),
                      size: 19,
                    ),
                    const SizedBox(width: 4),
                    Text('${review!.rating}/5 · ${review!.status}'),
                    const Spacer(),
                    PopupMenuButton<String>(
                      onSelected: (action) async {
                        if (action == 'edit') {
                          await Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => AddReviewScreen(
                                booking: booking,
                                existing: review,
                              ),
                            ),
                          );
                        } else {
                          await Get.find<ReviewsController>().remove(
                            booking.bookingId,
                          );
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Edit')),
                        PopupMenuItem(value: 'delete', child: Text('Delete')),
                      ],
                    ),
                  ],
                ),
                Text(
                  review!.title,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(
                  review!.body,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

class AddReviewScreen extends StatefulWidget {
  const AddReviewScreen({super.key, required this.booking, this.existing});
  final TravelBookingDraft booking;
  final TravelReview? existing;

  @override
  State<AddReviewScreen> createState() => _AddReviewScreenState();
}

class _AddReviewScreenState extends State<AddReviewScreen> {
  static const _categories = [
    'Travel experience',
    'Hotel / accommodation',
    'Driver / transport',
    'Service quality',
    'Value for money',
  ];
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _body;
  late final TextEditingController _tips;
  late int _rating;
  late Map<String, int> _ratings;
  late List<String> _photos;

  @override
  void initState() {
    super.initState();
    final review = widget.existing;
    _title = TextEditingController(text: review?.title ?? '');
    _body = TextEditingController(text: review?.body ?? '');
    _tips = TextEditingController(text: review?.tips ?? '');
    _rating = review?.rating ?? 0;
    _ratings = {
      for (final category in _categories)
        category: review?.categoryRatings[category] ?? 0,
    };
    _photos = [...?review?.photoPaths];
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _tips.dispose();
    super.dispose();
  }

  Future<void> _pickPhotos() async {
    final files = await FilePicker.pickFiles(type: FileType.image);
    if (!mounted || files.isEmpty) return;
    setState(
      () => _photos = [
        ..._photos,
        ...files.map((file) => file.path).whereType<String>(),
      ],
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _rating == 0) {
      if (_rating == 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Choose an overall star rating.')),
        );
      }
      return;
    }
    final booking = widget.booking;
    if (!Get.isRegistered<ReviewsController>()) {
      ReviewsBinding().dependencies();
    }
    await Get.find<ReviewsController>().save(
      TravelReview(
        bookingId: booking.bookingId,
        destination: booking.title,
        travelDate: booking.travelDate,
        rating: _rating,
        categoryRatings: _ratings,
        title: _title.text.trim(),
        body: _body.text.trim(),
        tips: _tips.text.trim(),
        photoPaths: _photos,
        status: 'Pending',
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Review saved for moderation.')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.existing == null ? 'Write a review' : 'Edit review'),
    ),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(
            widget.booking.title,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Text('Booking ${widget.booking.bookingId}'),
          const SizedBox(height: AppSpacing.md),
          _StarRating(
            value: _rating,
            onChanged: (value) => setState(() => _rating = value),
            large: true,
          ),
          for (final category in _categories)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(category),
              trailing: _StarRating(
                value: _ratings[category]!,
                onChanged: (value) =>
                    setState(() => _ratings[category] = value),
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: _title,
            decoration: const InputDecoration(labelText: 'Review title'),
            validator: (value) =>
                (value?.trim().length ?? 0) < 3 ? 'Add a short title' : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: _body,
            minLines: 3,
            maxLines: 6,
            decoration: const InputDecoration(
              labelText: 'Tell us about your trip',
            ),
            validator: (value) => (value?.trim().length ?? 0) < 10
                ? 'Write at least 10 characters'
                : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: _tips,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Travel tips (optional)',
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: _pickPhotos,
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: Text(
              _photos.isEmpty
                  ? 'Add travel photos'
                  : '${_photos.length} photo(s) selected',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton(onPressed: _submit, child: const Text('Submit review')),
        ],
      ),
    ),
  );
}

class _StarRating extends StatelessWidget {
  const _StarRating({
    required this.value,
    required this.onChanged,
    this.large = false,
  });
  final int value;
  final ValueChanged<int> onChanged;
  final bool large;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var star = 1; star <= 5; star++)
        IconButton(
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: BoxConstraints.tightFor(
            width: large ? 42 : 30,
            height: 38,
          ),
          onPressed: () => onChanged(star),
          icon: Icon(
            star <= value ? Icons.star_rounded : Icons.star_outline_rounded,
            color: const Color(0xFFFFB020),
            size: large ? 32 : 23,
          ),
        ),
    ],
  );
}

class _ReviewEmptyState extends StatelessWidget {
  const _ReviewEmptyState();

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.rate_review_outlined,
            color: AppColors.skyPrimary,
            size: 48,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Your finished trips will appear here',
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Once a paid trip is in the past, you can share a review.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
