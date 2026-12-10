import 'package:material_ui/material_ui.dart';

import '../../models/travel_story_models.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../travel_components.dart';

class TravelStoriesSection extends StatelessWidget {
  const TravelStoriesSection({
    super.key,
    required this.stories,
    required this.onOpenStory,
    required this.onViewAll,
  });

  final List<TravelStoryModel> stories;
  final ValueChanged<TravelStoryModel> onOpenStory;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TravelSectionHeader(
        title: 'Travel stories',
        actionLabel: 'Explore tours',
        onAction: onViewAll,
      ),
      const SizedBox(height: AppSpacing.sm),
      SizedBox(
        height: 244,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: stories.length,
          separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
          itemBuilder: (context, index) {
            final story = stories[index];
            return TravelStoryCard(
              story: story,
              onTap: () => onOpenStory(story),
            );
          },
        ),
      ),
    ],
  );
}

class TravelStoryCard extends StatelessWidget {
  const TravelStoryCard({super.key, required this.story, required this.onTap});

  final TravelStoryModel story;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 258,
      height: 244,
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: AppRadius.xlBorder,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                story.imageAsset,
                fit: BoxFit.cover,
                semanticLabel: story.title,
                errorBuilder: (_, _, _) => ColoredBox(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: const Icon(Icons.landscape_rounded, size: 44),
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x00000000),
                      Color(0x4D000000),
                      Color(0xD9000000),
                    ],
                    stops: [0.1, 0.52, 1],
                  ),
                ),
              ),
              Positioned(
                top: AppSpacing.sm,
                left: AppSpacing.sm,
                child: _StoryPill(
                  icon: Icons.location_on_rounded,
                  label: story.location,
                ),
              ),
              Positioned(
                top: AppSpacing.sm,
                right: AppSpacing.sm,
                child: _StoryPill(
                  icon: Icons.schedule_rounded,
                  label: story.durationLabel,
                ),
              ),
              Positioned(
                right: AppSpacing.md,
                bottom: 78,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.94),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    story.videoUrl == null
                        ? Icons.photo_library_outlined
                        : Icons.play_arrow_rounded,
                    color: Theme.of(context).colorScheme.primary,
                    size: 25,
                  ),
                ),
              ),
              Positioned(
                left: AppSpacing.md,
                right: 68,
                bottom: AppSpacing.md,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      story.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.cardHeading.copyWith(
                        color: Colors.white,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      story.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption.copyWith(
                        color: Colors.white.withValues(alpha: 0.84),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoryPill extends StatelessWidget {
  const _StoryPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 160),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.42),
        borderRadius: AppRadius.pillBorder,
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption.copyWith(
                color: Colors.white,
                fontSize: 9,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
