import 'dart:async';
import 'package:url_launcher/url_launcher.dart';
import '../../subscriptions/presentation/station_follow_controls.dart';
import "../../../core/services/share_service.dart";
import '../../../core/theme/app_colors.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../account/presentation/account_screen.dart';
import '../../favorites/presentation/controllers/favorites_controller.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../home/domain/models/station.dart';
import '../../player/presentation/controllers/station_player_state.dart';
import '../../player/presentation/widgets/mini_player.dart';
import '../../station_content/domain/models/station_program.dart';
import '../../station_content/presentation/controllers/station_content_state.dart';
import '../../station_content/presentation/program_details_screen.dart';
import '../../station_content/presentation/widgets/station_programs_tab.dart';
import '../../station_content/presentation/widgets/station_schedule_tab.dart';

Future<void> _completedRefresh() async {}

void _ignoreProgram(StationProgram _) {}

void _ignoreWeekday(int _) {}

class StationDetailsScreen extends ConsumerStatefulWidget {
  const StationDetailsScreen(
      {required this.station, this.clock = DateTime.now, super.key});

  final DateTime Function() clock;

  final Station station;

  @override
  ConsumerState<StationDetailsScreen> createState() =>
      _StationDetailsScreenState();
}

class _StationDetailsScreenState extends ConsumerState<StationDetailsScreen>
    with WidgetsBindingObserver {
  Timer? _clockTimer;
  Station get station => widget.station;
  void _startClock() {
    _clockTimer?.cancel();
    final now = widget.clock();
    final nextMinute = DateTime.fromMillisecondsSinceEpoch(
        (now.millisecondsSinceEpoch ~/ 60000 + 1) * 60000,
        isUtc: now.isUtc);
    _clockTimer = Timer(nextMinute.difference(now), () {
      if (!mounted) return;
      setState(() {});
      _startClock();
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startClock();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      setState(() {});
      _startClock();
      unawaited(ref
          .read(stationSubscriptionsControllerProvider.notifier)
          .reconcileDevice());
    } else {
      _clockTimer?.cancel();
    }
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final playerState = ref.watch(stationPlayerControllerProvider);
    final playerController = ref.read(stationPlayerControllerProvider.notifier);
    final contentState = ref.watch(
      stationContentControllerProvider(station.id),
    );
    final contentController = ref.read(
      stationContentControllerProvider(station.id).notifier,
    );
    final isSelected = playerState.isSelected(station.id);
    final status = isSelected ? playerState.status : StationPlaybackStatus.idle;
    final favoritesState = ref.watch(favoritesControllerProvider);
    final favoritesController = ref.read(favoritesControllerProvider.notifier);
    final isFavorite = favoritesState.isFavorite(station.id);

    Future<void> handleFavoriteToggle() async {
      final strings = AppLocalizations.of(context);
      final messenger = ScaffoldMessenger.of(context);
      final outcome =
          await favoritesController.toggleFavoriteStation(station.id);
      if (!context.mounted) return;
      switch (outcome) {
        case FavoriteActionOutcome.ignored:
          break;
        case FavoriteActionOutcome.successAdded:
          messenger.hideCurrentSnackBar();
          messenger.showSnackBar(
            SnackBar(
              content: Text(strings.favoriteAddedMessage),
              duration: const Duration(seconds: 2),
            ),
          );
          break;
        case FavoriteActionOutcome.successRemoved:
          messenger.hideCurrentSnackBar();
          messenger.showSnackBar(
            SnackBar(
              content: Text(strings.favoriteRemovedMessage),
              duration: const Duration(seconds: 2),
            ),
          );
          break;
        case FavoriteActionOutcome.requireSignIn:
          messenger.hideCurrentSnackBar();
          messenger.showSnackBar(
            SnackBar(
              content: Text(strings.signInToFavoritePrompt),
              action: SnackBarAction(
                label: strings.signIn,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => const AccountScreen()),
                ),
              ),
            ),
          );
          break;
        case FavoriteActionOutcome.requireEmailVerification:
          messenger.hideCurrentSnackBar();
          messenger.showSnackBar(
            SnackBar(
              content: Text(strings.verifyEmailToFavoritePrompt),
              action: SnackBarAction(
                label: strings.verifyEmail,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => const AccountScreen()),
                ),
              ),
            ),
          );
          break;
        case FavoriteActionOutcome.failed:
          messenger.hideCurrentSnackBar();
          messenger.showSnackBar(
            SnackBar(content: Text(strings.favoriteActionFailed)),
          );
          break;
      }
    }

    void openProgram(StationProgram program) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => ProgramDetailsScreen(
            station: station,
            program: program,
            episodes: contentState.episodesFor(program.id),
          ),
        ),
      );
    }

    return StationDetailsView(
      now: widget.clock(),
      station: station,
      playbackStatus: status,
      isFavorite: isFavorite,
      onFavoriteToggle:
          favoritesState.isPending(station.id) ? null : handleFavoriteToggle,
      followControls: StationFollowControls(stationId: station.id),
      onPlayPressed: () {
        if (station.streamUrl.isEmpty) {
          final messenger = ScaffoldMessenger.of(context);
          final strings = AppLocalizations.of(context);
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  station.frequency.isNotEmpty
                      ? strings.terrestrialFrequencyNotice(station.frequency)
                      : strings.terrestrialOnlyNotice,
                ),
                duration: const Duration(seconds: 3),
              ),
            );
          return;
        }
        if (isSelected && status == StationPlaybackStatus.failure) {
          playerController.retry();
        } else {
          playerController.play(station);
        }
      },
      onStopPressed: playerController.stop,
      contentState: contentState,
      onContentRefresh: contentController.refresh,
      onMorePrograms: contentController.loadMorePrograms,
      onProgramPressed: openProgram,
      onWeekdaySelected: contentController.selectWeekday,
      playerBar: !playerState.hasSelection
          ? null
          : MiniPlayer(
              state: playerState,
              onToggle: playerController.toggleCurrent,
              onStop: playerController.stop,
            ),
    );
  }
}

class StationDetailsView extends StatelessWidget {
  const StationDetailsView({
    required this.station,
    this.now,
    required this.playbackStatus,
    required this.onPlayPressed,
    required this.onStopPressed,
    this.isFavorite = false,
    this.onFavoriteToggle,
    this.onSharePressed,
    this.contentState = const StationContentState(isInitialLoading: false),
    this.onContentRefresh,
    this.onMorePrograms,
    this.onProgramPressed,
    this.onWeekdaySelected,
    this.playerBar,
    this.followControls,
    super.key,
  });

  final Station station;
  final DateTime? now;
  final StationPlaybackStatus playbackStatus;
  final VoidCallback onPlayPressed;
  final VoidCallback onStopPressed;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;
  final VoidCallback? onSharePressed;
  final StationContentState contentState;
  final Future<void> Function()? onContentRefresh;
  final Future<void> Function()? onMorePrograms;
  final ValueChanged<StationProgram>? onProgramPressed;
  final ValueChanged<int>? onWeekdaySelected;
  final Widget? playerBar;
  final Widget? followControls;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final hasFailed = playbackStatus == StationPlaybackStatus.failure;

    return DefaultTabController(
      length: 3,
      initialIndex: 2,
      child: Scaffold(
        bottomNavigationBar: playerBar,
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverAppBar(
              pinned: true,
              foregroundColor: Colors.white,
              backgroundColor: context.appTheme.heroGradientStart,
              title: Text(station.name),
              actions: [
                if (onFavoriteToggle != null)
                  IconButton(
                    key: const Key('station-favorite-button'),
                    onPressed: onFavoriteToggle,
                    tooltip: isFavorite
                        ? strings.removeFromFavorites
                        : strings.addToFavorites,
                    icon: Icon(
                      isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: isFavorite ? Colors.redAccent : Colors.white,
                    ),
                  ),
                IconButton(
                  key: const Key('station-share-button'),
                  onPressed: onSharePressed ??
                      () => const ShareService().shareStation(context, station),
                  tooltip: strings.shareStation,
                  icon: const Icon(Icons.share_rounded),
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: _StationHero(
                station: station,
                playbackStatus: playbackStatus,
                onPlayPressed: onPlayPressed,
                onStopPressed: onStopPressed,
              ),
            ),
            if (followControls != null)
              SliverToBoxAdapter(
                  child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: followControls)),
            SliverPersistentHeader(
              pinned: true,
              delegate: _TabBarHeaderDelegate(
                TabBar(
                  isScrollable: MediaQuery.textScalerOf(context).scale(14) > 20,
                  tabs: [
                    Tab(text: strings.programs),
                    Tab(text: strings.schedule),
                    Tab(text: strings.aboutStation),
                  ],
                ),
              ),
            ),
          ],
          body: TabBarView(
            children: [
              StationProgramsTab(
                state: contentState,
                onRefresh: onContentRefresh ?? _completedRefresh,
                onLoadMore: onMorePrograms,
                onProgramPressed: onProgramPressed ?? _ignoreProgram,
              ),
              StationScheduleTab(
                state: contentState,
                now: now ?? DateTime.now(),
                onRefresh: onContentRefresh ?? _completedRefresh,
                onWeekdaySelected: onWeekdaySelected ?? _ignoreWeekday,
                onProgramPressed: onProgramPressed ?? _ignoreProgram,
              ),
              _AboutTab(station: station, hasPlaybackFailed: hasFailed),
            ],
          ),
        ),
      ),
    );
  }
}

class _StationHero extends StatelessWidget {
  const _StationHero({
    required this.station,
    required this.playbackStatus,
    required this.onPlayPressed,
    required this.onStopPressed,
  });

  final Station station;
  final StationPlaybackStatus playbackStatus;
  final VoidCallback onPlayPressed;
  final VoidCallback onStopPressed;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final isLoading = playbackStatus == StationPlaybackStatus.loading;
    final isPlaying = playbackStatus == StationPlaybackStatus.playing;
    final hasFailed = playbackStatus == StationPlaybackStatus.failure;
    final subtitle = [
      station.frequency,
      station.cityNameAr,
    ].where((value) => value.isNotEmpty).join(' • ');

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: context.appTheme.heroGradient,
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _StationArtwork(station: station),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                station.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                    ),
                              ),
                            ),
                            if (station.isVerified)
                              const Padding(
                                padding: EdgeInsetsDirectional.only(start: 6),
                                child: Icon(
                                  Icons.verified_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                          ],
                        ),
                        if (subtitle.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              child: Text(
                                subtitle,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 7),
                        Text(
                          station.description.isNotEmpty
                              ? station.description
                              : station.tagline.isNotEmpty
                                  ? station.tagline
                                  : strings.stationDescriptionFallback,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.85),
                                    height: 1.45,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      key: const Key('station-playback-button'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        backgroundColor: (station.streamHealthState ==
                                    StationStreamHealthState
                                        .temporarilyStopped ||
                                station.streamHealthState ==
                                    StationStreamHealthState.noOnlineSource)
                            ? Colors.amber.shade100
                            : Colors.white,
                        foregroundColor: (station.streamHealthState ==
                                    StationStreamHealthState
                                        .temporarilyStopped ||
                                station.streamHealthState ==
                                    StationStreamHealthState.noOnlineSource)
                            ? Colors.amber.shade900
                            : AppColors.primary,
                      ),
                      onPressed: isLoading ? null : onPlayPressed,
                      icon: isLoading
                          ? const SizedBox.square(
                              dimension: 19,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColors.primary,
                              ),
                            )
                          : Icon(
                              hasFailed
                                  ? Icons.refresh_rounded
                                  : isPlaying
                                      ? Icons.pause_rounded
                                      : (station.streamUrl.isEmpty
                                          ? Icons.radio_rounded
                                          : Icons.play_arrow_rounded),
                            ),
                      label: Text(
                        isLoading
                            ? strings.connecting
                            : hasFailed
                                ? strings.retryPlayback
                                : isPlaying
                                    ? strings.pause
                                    : (station.streamUrl.isEmpty
                                        ? strings.terrestrialBroadcast
                                        : ((station.streamHealthState ==
                                                    StationStreamHealthState
                                                        .temporarilyStopped ||
                                                station.streamHealthState ==
                                                    StationStreamHealthState
                                                        .noOnlineSource)
                                            ? strings.tryListening
                                            : strings.listenLive)),
                      ),
                    ),
                  ),
                  if (playbackStatus != StationPlaybackStatus.idle) ...[
                    const SizedBox(width: 10),
                    IconButton.outlined(
                      onPressed: onStopPressed,
                      tooltip: strings.stop,
                      style: IconButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.55),
                        ),
                      ),
                      icon: const Icon(Icons.stop_rounded),
                    ),
                  ],
                ],
              ),
              if (station.streamHealthState ==
                      StationStreamHealthState.temporarilyStopped ||
                  station.streamHealthState ==
                      StationStreamHealthState.noOnlineSource) ...[
                const SizedBox(height: 14),
                _StreamNoticeCard(
                  title: strings.streamNoticeTitle,
                  disclaimer: strings.streamNoticeDisclaimer,
                ),
              ],
              const SizedBox(height: 16),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      _HeroStat(
                        value: '${station.programsCount}',
                        label: strings.programs,
                      ),
                      const _HeroDivider(),
                      _HeroStat(
                        value: '${station.subscribersCount}',
                        label: strings.subscribers,
                      ),
                      const _HeroDivider(),
                      _HeroStat(
                        value: '${station.totalPlays}',
                        label: strings.totalPlays,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _launchExternalUrl(BuildContext context, String urlString) async {
  final uri = Uri.tryParse(urlString);
  if (uri == null) return;
  try {
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).launchError),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).launchError),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}

class _AboutTab extends StatelessWidget {
  const _AboutTab({required this.station, required this.hasPlaybackFailed});

  final Station station;
  final bool hasPlaybackFailed;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    final hasSocialLinks = station.websiteUrl.isNotEmpty ||
        station.facebookUrl.isNotEmpty ||
        station.instagramUrl.isNotEmpty ||
        station.youtubeUrl.isNotEmpty ||
        station.twitterUrl.isNotEmpty ||
        station.whatsapp.isNotEmpty;

    return ListView(
      key: const PageStorageKey('station-about-tab'),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.stationInformation,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 10),
                Text(
                  station.description.isEmpty
                      ? strings.stationDescriptionFallback
                      : station.description,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(height: 1.6),
                ),
                const Divider(height: 28),
                _InfoRow(
                  icon: Icons.location_on_outlined,
                  label: '${station.cityNameAr}، ${station.countryNameAr}',
                ),
                if (station.frequency.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _InfoRow(
                    icon: Icons.graphic_eq_rounded,
                    label: station.frequency,
                  ),
                ],
                const SizedBox(height: 10),
                _InfoRow(
                  icon: _resolveStreamDetailsIcon(station.streamHealthState),
                  label: _resolveStreamDetailsLabel(
                    station.streamHealthState,
                    strings,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (hasSocialLinks) ...[
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.stationSocialLinks,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (station.websiteUrl.isNotEmpty)
                        _SocialChip(
                          icon: Icons.language_rounded,
                          label: strings.stationWebsite,
                          onTap: () => _launchExternalUrl(
                            context,
                            station.websiteUrl,
                          ),
                        ),
                      if (station.facebookUrl.isNotEmpty)
                        _SocialChip(
                          icon: Icons.facebook_rounded,
                          label: strings.stationFacebook,
                          onTap: () => _launchExternalUrl(
                            context,
                            station.facebookUrl,
                          ),
                        ),
                      if (station.instagramUrl.isNotEmpty)
                        _SocialChip(
                          icon: Icons.camera_alt_outlined,
                          label: strings.stationInstagram,
                          onTap: () => _launchExternalUrl(
                            context,
                            station.instagramUrl,
                          ),
                        ),
                      if (station.youtubeUrl.isNotEmpty)
                        _SocialChip(
                          icon: Icons.smart_display_outlined,
                          label: strings.stationYoutube,
                          onTap: () => _launchExternalUrl(
                            context,
                            station.youtubeUrl,
                          ),
                        ),
                      if (station.twitterUrl.isNotEmpty)
                        _SocialChip(
                          icon: Icons.alternate_email_rounded,
                          label: strings.stationTwitter,
                          onTap: () => _launchExternalUrl(
                            context,
                            station.twitterUrl,
                          ),
                        ),
                      if (station.whatsapp.isNotEmpty)
                        _SocialChip(
                          icon: Icons.chat_bubble_outline_rounded,
                          label: strings.stationWhatsapp,
                          onTap: () {
                            final raw = station.whatsapp.trim();
                            final url = raw.startsWith('http')
                                ? raw
                                : raw.startsWith('wa.me')
                                    ? 'https://$raw'
                                    : 'https://wa.me/${raw.replaceAll(RegExp(r'[^0-9]'), '')}';
                            _launchExternalUrl(context, url);
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
        if (hasPlaybackFailed) ...[
          const SizedBox(height: 14),
          Card(
            color: colors.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.error_outline_rounded, color: colors.error),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      strings.playbackErrorMessage,
                      style: TextStyle(color: colors.onErrorContainer),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _StationArtwork extends StatelessWidget {
  const _StationArtwork({required this.station});

  final Station station;

  @override
  Widget build(BuildContext context) {
    final imageUrl = station.logoUrl;
    return Semantics(
      image: true,
      label: AppLocalizations.of(context).stationLogo(station.name),
      child: Container(
        width: 88,
        height: 88,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: imageUrl.isEmpty
              ? Image.asset(
                  'assets/images/branding/station_placeholder.webp',
                  fit: BoxFit.cover,
                )
              : CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.cover,
                  memCacheWidth: 300,
                  memCacheHeight: 300,
                  maxWidthDiskCache: 400,
                  maxHeightDiskCache: 400,
                  placeholder: (context, url) => Image.asset(
                    'assets/images/branding/station_placeholder.webp',
                    fit: BoxFit.cover,
                  ),
                  errorWidget: (context, url, error) => Image.asset(
                    'assets/images/branding/station_placeholder.webp',
                    fit: BoxFit.cover,
                  ),
                ),
        ),
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.7),
                ),
          ),
        ],
      ),
    );
  }
}

class _HeroDivider extends StatelessWidget {
  const _HeroDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 28,
      color: Colors.white.withValues(alpha: 0.18),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 20, color: colors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(label, style: TextStyle(color: colors.onSurfaceVariant)),
        ),
      ],
    );
  }
}

class _SocialChip extends StatelessWidget {
  const _SocialChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      onPressed: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }
}

class _TabBarHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _TabBarHeaderDelegate(this.tabBar);

  final TabBar tabBar;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant _TabBarHeaderDelegate oldDelegate) => false;
}

IconData _resolveStreamDetailsIcon(StationStreamHealthState state) {
  switch (state) {
    case StationStreamHealthState.available:
      return Icons.podcasts_rounded;
    case StationStreamHealthState.backupAvailable:
      return Icons.sync_rounded;
    case StationStreamHealthState.unstable:
      return Icons.warning_amber_rounded;
    case StationStreamHealthState.temporarilyStopped:
      return Icons.pause_circle_outline_rounded;
    case StationStreamHealthState.unverified:
      return Icons.help_outline_rounded;
    case StationStreamHealthState.noOnlineSource:
      return Icons.radio_rounded;
    case StationStreamHealthState.deviceConnectionError:
      return Icons.wifi_off_rounded;
  }
}

String _resolveStreamDetailsLabel(
  StationStreamHealthState state,
  AppLocalizations strings,
) {
  switch (state) {
    case StationStreamHealthState.available:
      return strings.streamAvailable;
    case StationStreamHealthState.backupAvailable:
      return strings.streamAvailableBackup;
    case StationStreamHealthState.unstable:
      return strings.streamUnstable;
    case StationStreamHealthState.temporarilyStopped:
      return strings.streamTemporarilyStopped;
    case StationStreamHealthState.unverified:
      return strings.streamUnverifiedStatus;
    case StationStreamHealthState.noOnlineSource:
      return strings.streamNoOnlineSource;
    case StationStreamHealthState.deviceConnectionError:
      return strings.streamDeviceConnectionError;
  }
}

class _StreamNoticeCard extends StatelessWidget {
  const _StreamNoticeCard({
    required this.title,
    required this.disclaimer,
  });

  final String title;
  final String disclaimer;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '$title $disclaimer',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.amber.shade900.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.amber.shade400.withValues(alpha: 0.4),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.amber.shade300,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                disclaimer,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 12.5,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
