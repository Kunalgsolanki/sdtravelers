import '../utils/constants.dart';

/// Represents a single page in the SD Travelers onboarding flow.
class OnboardingStepModel {
  const OnboardingStepModel({
    required this.id,
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.imageAsset,
    required this.locationLabel,
    required this.heroTagline,
    required this.ctaLabel,
    required this.footerCaption,
  });

  final String id;
  final String eyebrow;
  final String title;
  final String description;
  final String imageAsset;
  final String locationLabel;
  final String heroTagline;
  final String ctaLabel;
  final String footerCaption;

  factory OnboardingStepModel.fromJson(Map<String, dynamic> json) {
    return OnboardingStepModel(
      id: (json['id'] as String?) ?? '',
      eyebrow: (json['eyebrow'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      imageAsset: (json['imageAsset'] as String?) ?? '',
      locationLabel: (json['locationLabel'] as String?) ?? '',
      heroTagline: (json['heroTagline'] as String?) ?? '',
      ctaLabel: (json['ctaLabel'] as String?) ?? 'Next',
      footerCaption: (json['footerCaption'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'eyebrow': eyebrow,
      'title': title,
      'description': description,
      'imageAsset': imageAsset,
      'locationLabel': locationLabel,
      'heroTagline': heroTagline,
      'ctaLabel': ctaLabel,
      'footerCaption': footerCaption,
    };
  }

  static const List<OnboardingStepModel> defaultSteps = [
    OnboardingStepModel(
      id: 'discover',
      eyebrow: 'FIND YOUR SOMEWHERE',
      title: 'Big dreams.\nBeautiful places.',
      description: "From hidden beaches to a city you've never met.\nFind the escape that feels like you.",
      imageAsset: AppConstants.onboardingHero1,
      locationLabel: 'Bali, Indonesia',
      heroTagline: 'Follow your curiosity.',
      ctaLabel: 'Next',
      footerCaption: 'Explore more. Plan less.',
    ),
    OnboardingStepModel(
      id: 'book',
      eyebrow: 'BRING IT ALL TOGETHER',
      title: 'Your whole trip.\nOne happy place.',
      description: 'Flights, stays and little adventures.\nBook every part of your journey, all in one app.',
      imageAsset: AppConstants.onboardingHero2,
      locationLabel: 'Goa, India',
      heroTagline: 'Check in to a little calm.',
      ctaLabel: 'Next',
      footerCaption: 'Explore more. Plan less.',
    ),
    OnboardingStepModel(
      id: 'go',
      eyebrow: 'MAKE ROOM FOR MEMORIES',
      title: 'Less planning.\nMore living.',
      description: "Keep bookings and plans together in My trips.\nWe'll handle the details. You enjoy the journey.",
      imageAsset: AppConstants.onboardingHero3,
      locationLabel: 'Switzerland',
      heroTagline: 'Take the scenic route.',
      ctaLabel: 'Get started',
      footerCaption: 'Your next great story starts here.',
    ),
  ];
}
