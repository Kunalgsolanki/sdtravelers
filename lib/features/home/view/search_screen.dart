import 'dart:async';

import 'package:flutter/services.dart'
    show MissingPluginException, PlatformException;
import 'package:material_ui/material_ui.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart' as speech;

import '../../../models/travel_search_item.dart';
import '../../../services/recent_search_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/app_sidebar_drawer.dart';
import '../../../widgets/smooth_asset_image.dart';
import '../../../widgets/travel_components.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    this.startWithVoice = false,
    this.initialQuery = '',
  });

  final bool startWithVoice;
  final String initialQuery;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _queryController = TextEditingController();
  final _speech = speech.SpeechToText();
  final _recentSearchService = RecentSearchService();
  bool _isListening = false;
  bool _isStartingVoice = false;
  String? _voiceMessage;

  List<TravelSearchItem> get _results {
    final query = _queryController.text.trim();
    if (query.isEmpty) return TravelSearchItem.mockResults;
    return TravelSearchItem.mockResults
        .where((item) => item.matches(query))
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _queryController.text = widget.initialQuery;
    if (widget.startWithVoice) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_toggleVoiceSearch());
      });
    }
    if (widget.initialQuery.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_recordSearch(widget.initialQuery));
      });
    }
  }

  @override
  void dispose() {
    _queryController.dispose();
    if (_speech.isListening) {
      unawaited(_speech.stop());
    }
    super.dispose();
  }

  Future<void> _toggleVoiceSearch() async {
    if (_speech.isListening) {
      await _speech.stop();
      return;
    }
    if (_isStartingVoice) return;

    setState(() {
      _isStartingVoice = true;
      _voiceMessage = 'Requesting microphone access…';
    });

    try {
      final available = await _speech.initialize(
        onStatus: _onSpeechStatus,
        onError: _onSpeechError,
        options: [speech.SpeechToText.androidNoBluetooth],
      );
      if (!mounted) return;
      if (!available) {
        setState(() {
          _voiceMessage =
              'Voice search is unavailable. Use the keyboard to search.';
          _isListening = false;
        });
        return;
      }

      await _speech.listen(
        onResult: _onSpeechResult,
        listenOptions: speech.SpeechListenOptions(
          cancelOnError: true,
          listenFor: Duration(seconds: 20),
          pauseFor: Duration(seconds: 4),
          partialResults: true,
          listenMode: speech.ListenMode.search,
        ),
      );
      if (mounted && _speech.isListening) {
        setState(() {
          _isListening = true;
          _voiceMessage = 'Listening… say a destination or travel service.';
        });
      }
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _isListening = false;
        _voiceMessage = switch (error) {
          MissingPluginException() =>
            'Voice search needs a full app restart to load speech recognition.',
          PlatformException(code: 'recognizerNotAvailable') => 'Speech recognition is unavailable. Enable or install a speech service on your phone.',
          _ => 'Could not start voice search. Check your speech service and microphone settings.',
        };
      });
    } finally {
      if (mounted) {
        setState(() => _isStartingVoice = false);
      }
    }
  }

  void _onSpeechStatus(String status) {
    if (!mounted) return;
    setState(() {
      _isListening = status == speech.SpeechToText.listeningStatus;
      if (_isListening) {
        _voiceMessage = 'Listening… say a destination or travel service.';
      } else if (_voiceMessage?.startsWith('Listening') ?? false) {
        _voiceMessage = _queryController.text.trim().isEmpty
            ? 'No speech detected. Tap the mic to try again.'
            : 'Showing matches for your voice search.';
      }
    });
  }

  void _onSpeechError(SpeechRecognitionError error) {
    if (!mounted) return;
    setState(() {
      _isListening = false;
      _voiceMessage = switch (error.errorMsg) {
        'error_permission' => 'Microphone or speech permission was denied. Allow access in Settings.',
        'error_no_match' || 'error_speech_timeout' =>
          'No speech detected. Tap the mic to try again.',
        'error_language_not_supported' || 'error_language_unavailable' =>
          'Your phone’s speech service does not support the selected language.',
        'error_network' ||
        'error_network_timeout' ||
        'error_server' ||
        'error_server_disconnected' => 'Speech recognition could not connect. Check your internet connection and try again.',
        'error_audio_error' || 'error_client' => 'The microphone could not start. Close other apps using it and try again.',
        'error_busy' =>
          'Speech recognition is busy. Wait a moment, then try again.',
        _ => 'Voice search failed. Check your connection and try again.',
      };
    });
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    final recognizedText = result.recognizedWords.trim();
    if (!mounted || recognizedText.isEmpty) return;

    _queryController.value = TextEditingValue(
      text: recognizedText,
      selection: TextSelection.collapsed(offset: recognizedText.length),
    );
    setState(() {
      _voiceMessage = 'Searching for “$recognizedText”';
    });
    if (result.finalResult) {
      unawaited(_recordSearch(recognizedText));
    }
  }

  void _setQuery(String query) {
    _queryController.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    setState(() => _voiceMessage = null);
    unawaited(_recordSearch(query));
  }

  Future<void> _recordSearch(String query) async {
    try {
      await _recentSearchService.addSearch(query);
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save this recent search.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = _queryController.text.trim();
    final results = _results;

    return Scaffold(
      drawer: const AppSidebarDrawer(),
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Search travel', style: AppTypography.sectionHeading),
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageHorizontal,
              AppSpacing.sm,
              AppSpacing.pageHorizontal,
              AppSpacing.md,
            ),
            child: TextField(
              key: const ValueKey('travel-search-field'),
              controller: _queryController,
              autofocus: !widget.startWithVoice,
              onChanged: (_) => setState(() => _voiceMessage = null),
              onSubmitted: (value) => unawaited(_recordSearch(value)),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Where would you like to go?',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: AppColors.deepTurquoise,
                ),
                suffixIcon: IconButton(
                  tooltip: _isListening
                      ? 'Stop voice search'
                      : 'Search by voice',
                  onPressed: _isStartingVoice ? null : _toggleVoiceSearch,
                  icon: _isStartingVoice
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          _isListening
                              ? Icons.mic_rounded
                              : Icons.mic_none_rounded,
                          color: _isListening
                              ? AppColors.error
                              : AppColors.deepTurquoise,
                        ),
                ),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: AppRadius.largeBorder,
                  borderSide: BorderSide(color: AppColors.borderSubtle),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: AppRadius.largeBorder,
                  borderSide: BorderSide(color: AppColors.borderSubtle),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: AppRadius.largeBorder,
                  borderSide: BorderSide(
                    color: AppColors.deepTurquoise,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
          if (_voiceMessage case final message?)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                0,
                AppSpacing.pageHorizontal,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Icon(
                    _isListening
                        ? Icons.graphic_eq_rounded
                        : Icons.info_outline_rounded,
                    color: _isListening
                        ? AppColors.deepTurquoise
                        : AppColors.textMuted,
                    size: 18,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(child: Text(message, style: AppTypography.caption)),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageHorizontal,
            ),
            child: TravelSectionHeader(
              title: query.isEmpty ? 'Popular searches' : 'Search results',
              actionLabel: query.isEmpty ? null : '${results.length} found',
            ),
          ),
          if (query.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                0,
                AppSpacing.pageHorizontal,
                AppSpacing.sm,
              ),
              child: Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: ['Goa', 'Hotels', 'Flights', 'Dwarka', 'Swiss Alps']
                    .map((suggestion) {
                      return ActionChip(
                        label: Text(suggestion),
                        onPressed: () => _setQuery(suggestion),
                        backgroundColor: AppColors.surface,
                        side: BorderSide(color: AppColors.borderSubtle),
                      );
                    })
                    .toList(),
              ),
            ),
          Expanded(
            child: results.isEmpty
                ? SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
                    child: TravelEmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No matches found',
                      message: 'Try another destination, hotel, flight, or travel service.',
                      actionLabel: 'Clear search',
                      onAction: () => _setQuery(''),
                      compact: true,
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pageHorizontal,
                      AppSpacing.sm,
                      AppSpacing.pageHorizontal,
                      AppSpacing.xl,
                    ),
                    itemCount: results.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final result = results[index];
                      return _SearchResultTile(
                        result: result,
                        onTap: () => _setQuery(result.title),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _SearchResultTile extends StatelessWidget {
  const _SearchResultTile({required this.result, required this.onTap});

  final TravelSearchItem result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: AppRadius.largeBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.largeBorder,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: [
              SizedBox(
                width: 64,
                height: 64,
                child: SmoothAssetImage(
                  assetPath: result.imageAsset,
                  borderRadius: AppRadius.mediumBorder,
                  semanticLabel: result.title,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.category.toUpperCase(),
                      style: AppTypography.label.copyWith(
                        fontSize: 9,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      result.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.cardHeading,
                    ),
                    Text(
                      result.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      result.price,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.darkNavy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
