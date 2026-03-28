// detail_page.dart
// Full detail screen for an ExploreEntry with parallax hero,
// media gallery, itinerary timeline, and booking CTA.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:chargedbird/theme/app_colors.dart';
import 'package:chargedbird/screens/explore_sections.dart';

class DetailPage extends StatefulWidget {
  final ExploreEntry entry;
  const DetailPage({super.key, required this.entry});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> with TickerProviderStateMixin {
  late final AnimationController _fabCtrl;
  late final AnimationController _contentCtrl;
  final ScrollController _scrollCtrl = ScrollController();
  final PageController _galleryCtrl = PageController();

  int _activeMedia = 0;
  bool _saved = false;
  double _scrollOffset = 0;

  // Mock day-by-day itinerary
  late final List<_DayPlan> _dayPlans;

  @override
  void initState() {
    super.initState();

    _fabCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _contentCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();

    _scrollCtrl.addListener(() {
      setState(() => _scrollOffset = _scrollCtrl.offset);
    });

    _dayPlans = _generateDayPlans(widget.entry);
  }

  @override
  void dispose() {
    _fabCtrl.dispose();
    _contentCtrl.dispose();
    _scrollCtrl.dispose();
    _galleryCtrl.dispose();
    super.dispose();
  }

  static List<_DayPlan> _generateDayPlans(ExploreEntry e) {
    // Generic but believable day plans per entry
    final base = <List<_Activity>>[
      [
        _Activity(
          time: '06:30',
          icon: '☀️',
          title: 'Sunrise & Orientation',
          note: 'Light breakfast at base',
        ),
        _Activity(
          time: '09:00',
          icon: '🗺️',
          title: 'Guided Trail Start',
          note: 'Easy 4km warm-up',
        ),
        _Activity(
          time: '13:00',
          icon: '🍱',
          title: 'Packed Lunch Break',
          note: 'Scenic rest stop',
        ),
        _Activity(
          time: '17:00',
          icon: '🏕️',
          title: 'Camp Setup',
          note: 'Sunset from campsite',
        ),
      ],
      [
        _Activity(
          time: '07:00',
          icon: '🌅',
          title: 'Sunrise Photography',
          note: 'Golden hour magic',
        ),
        _Activity(
          time: '10:00',
          icon: '🔍',
          title: 'Local Village Tour',
          note: 'Meet artisans & farmers',
        ),
        _Activity(
          time: '14:00',
          icon: '🎭',
          title: 'Cultural Experience',
          note: 'Local dance & music',
        ),
        _Activity(
          time: '19:00',
          icon: '🌟',
          title: 'Bonfire Dinner',
          note: 'Under the stars',
        ),
      ],
      [
        _Activity(
          time: '08:00',
          icon: '🧘',
          title: 'Morning Meditation',
          note: 'Guided session',
        ),
        _Activity(
          time: '11:00',
          icon: '🏞️',
          title: 'Highlight Viewpoint',
          note: 'The money shot',
        ),
        _Activity(
          time: '15:00',
          icon: '🛍️',
          title: 'Local Market',
          note: 'Souvenirs & spices',
        ),
        _Activity(
          time: '20:00',
          icon: '🎉',
          title: 'Farewell Dinner',
          note: 'Traditional cuisine',
        ),
      ],
    ];
    final days = int.tryParse(e.duration.split(' ').first) ?? 3;
    return List.generate(days.clamp(1, 8), (i) {
      return _DayPlan(
        day: i + 1,
        title: i == 0
            ? 'Arrival & First Impressions'
            : i == days - 1
            ? 'Farewell & Departure'
            : 'Day ${i + 1} — Deep Dive',
        activities: base[i % base.length],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.entry;
    final headerH = 340.0;
    final parallaxOffset = (_scrollOffset * 0.4).clamp(0.0, 80.0);
    final headerOpacity = (1.0 - _scrollOffset / 200).clamp(0.0, 1.0);
    final navOpacity = (_scrollOffset / 160).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // ── Main Scroll ────────────────────────────────────────────────
          CustomScrollView(
            controller: _scrollCtrl,
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ── Parallax Hero ──────────────────────────────────────────
              SliverToBoxAdapter(
                child: SizedBox(
                  height: headerH,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Media gallery
                      Transform.translate(
                        offset: Offset(0, -parallaxOffset),
                        child: _HeroGallery(
                          entry: e,
                          galleryCtrl: _galleryCtrl,
                          activeMedia: _activeMedia,
                          onPageChanged: (i) =>
                              setState(() => _activeMedia = i),
                        ),
                      ),
                      // Bottom gradient
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                AppColors.background.withOpacity(0.3),
                                AppColors.background,
                              ],
                              stops: const [0.3, 0.75, 1.0],
                            ),
                          ),
                        ),
                      ),
                      // Hero text overlay
                      Positioned(
                        left: 20,
                        right: 20,
                        bottom: 20,
                        child: Opacity(
                          opacity: headerOpacity,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Category + trending
                              Row(
                                children: [
                                  _TagChip(
                                    label: e.category,
                                    color: e.accentColor,
                                  ),
                                  if (e.isTrending) ...[
                                    const SizedBox(width: 8),
                                    _TagChip(
                                      label: '🔥 Trending',
                                      color: AppColors.secondary,
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                e.title,
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: -0.5,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black54,
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_rounded,
                                    color: Colors.white60,
                                    size: 13,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    e.location,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Media page dots
                      if (e.media.length > 1)
                        Positioned(
                          bottom: 24,
                          right: 20,
                          child: _MediaDots(
                            count: e.media.length,
                            active: _activeMedia,
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // ── Content ────────────────────────────────────────────────
              SliverToBoxAdapter(
                child: FadeTransition(
                  opacity: CurvedAnimation(
                    parent: _contentCtrl,
                    curve: Curves.easeOut,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Quick Stats ──────────────────────────────────
                        _QuickStats(entry: e),
                        const SizedBox(height: 24),

                        // ── Description ──────────────────────────────────
                        _SectionTitle(title: 'About'),
                        const SizedBox(height: 10),
                        _ExpandableText(text: e.description),
                        const SizedBox(height: 24),

                        // ── Tags ─────────────────────────────────────────
                        _SectionTitle(title: 'Highlights'),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: e.tags
                              .map(
                                (t) => Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: e.accentColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: e.accentColor.withOpacity(0.25),
                                    ),
                                  ),
                                  child: Text(
                                    t,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: e.accentColor,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 24),

                        // ── Media Gallery Strip ───────────────────────────
                        if (e.media.length > 1) ...[
                          _SectionTitle(title: 'Gallery'),
                          const SizedBox(height: 10),
                          _GalleryStrip(
                            media: e.media,
                            accentColor: e.accentColor,
                            onTap: (i) {
                              _galleryCtrl.animateToPage(
                                i,
                                duration: const Duration(milliseconds: 400),
                                curve: Curves.easeInOutCubic,
                              );
                              _scrollCtrl.animateTo(
                                0,
                                duration: const Duration(milliseconds: 500),
                                curve: Curves.easeInOutCubic,
                              );
                            },
                          ),
                          const SizedBox(height: 24),
                        ],

                        // ── Itinerary ─────────────────────────────────────
                        _SectionTitle(title: 'Day-by-Day Itinerary'),
                        const SizedBox(height: 14),
                        _ItineraryTimeline(
                          days: _dayPlans,
                          accentColor: e.accentColor,
                        ),
                        const SizedBox(height: 24),

                        // ── Reviews Summary ───────────────────────────────
                        _SectionTitle(title: 'Reviews'),
                        const SizedBox(height: 10),
                        _ReviewsSummary(
                          rating: e.rating,
                          count: e.reviewCount,
                          accentColor: e.accentColor,
                        ),
                        const SizedBox(height: 120),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          // ── Floating Nav Bar ───────────────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              color: AppColors.background.withOpacity(navOpacity),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Back
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.black45,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                      // Animated title
                      AnimatedOpacity(
                        opacity: navOpacity,
                        duration: const Duration(milliseconds: 150),
                        child: Text(
                          e.title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      // Save
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _saved = !_saved);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: _saved
                                ? AppColors.secondary
                                : Colors.black45,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _saved
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ── Bottom Booking Bar ─────────────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(0, 1),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: _fabCtrl,
                      curve: Curves.easeOutCubic,
                    ),
                  ),
              child: _BookingBar(entry: e),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Hero Gallery
// ─────────────────────────────────────────────────────────────────────────────
class _HeroGallery extends StatelessWidget {
  final ExploreEntry entry;
  final PageController galleryCtrl;
  final int activeMedia;
  final ValueChanged<int> onPageChanged;

  const _HeroGallery({
    required this.entry,
    required this.galleryCtrl,
    required this.activeMedia,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: galleryCtrl,
      itemCount: entry.media.length,
      onPageChanged: onPageChanged,
      itemBuilder: (_, i) {
        final m = entry.media[i];
        return Stack(
          fit: StackFit.expand,
          children: [
            Container(color: m.placeholderColor),
            // Center icon to represent media
            Center(
              child: Icon(
                m.type == MediaType.photo
                    ? Icons.landscape_rounded
                    : m.type == MediaType.video
                    ? Icons.play_circle_rounded
                    : Icons.loop_rounded,
                color: Colors.white.withOpacity(0.15),
                size: 80,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MediaDots extends StatelessWidget {
  final int count;
  final int active;
  const _MediaDots({required this.count, required this.active});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (i) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: i == active ? 18 : 5,
          height: 5,
          margin: const EdgeInsets.only(left: 3),
          decoration: BoxDecoration(
            color: i == active ? Colors.white : Colors.white38,
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Quick Stats Row
// ─────────────────────────────────────────────────────────────────────────────
class _QuickStats extends StatelessWidget {
  final ExploreEntry entry;
  const _QuickStats({required this.entry});

  @override
  Widget build(BuildContext context) {
    final e = entry;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface1,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatItem(
            label: 'Duration',
            value: e.duration,
            icon: Icons.schedule_rounded,
            color: e.accentColor,
          ),
          _Divider(),
          _StatItem(
            label: 'Difficulty',
            value: e.difficulty,
            icon: Icons.trending_up_rounded,
            color: switch (e.difficulty) {
              'Easy' => AppColors.success,
              'Moderate' => AppColors.secondary,
              _ => AppColors.error,
            },
          ),
          _Divider(),
          _StatItem(
            label: 'Rating',
            value: '${e.rating} ★',
            icon: Icons.star_rounded,
            color: const Color(0xFFF59E0B),
          ),
          _Divider(),
          _StatItem(
            label: 'Reviews',
            value: '${e.reviewCount}',
            icon: Icons.people_rounded,
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.textHint),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 36, color: AppColors.border);
}

// ─────────────────────────────────────────────────────────────────────────────
// Expandable Description Text
// ─────────────────────────────────────────────────────────────────────────────
class _ExpandableText extends StatefulWidget {
  final String text;
  const _ExpandableText({required this.text});

  @override
  State<_ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<_ExpandableText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedCrossFade(
          firstChild: Text(
            widget.text,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          ),
          secondChild: Text(
            widget.text,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          ),
          crossFadeState: _expanded
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 250),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Text(
            _expanded ? 'Show less ↑' : 'Read more ↓',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Gallery Strip
// ─────────────────────────────────────────────────────────────────────────────
class _GalleryStrip extends StatelessWidget {
  final List<ExploreMedia> media;
  final Color accentColor;
  final ValueChanged<int> onTap;

  const _GalleryStrip({
    required this.media,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 80,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: media.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final m = media[i];
          return GestureDetector(
            onTap: () => onTap(i),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 80,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(color: m.placeholderColor),
                    if (m.type != MediaType.photo)
                      Center(
                        child: Icon(
                          m.type == MediaType.video
                              ? Icons.play_arrow_rounded
                              : Icons.loop_rounded,
                          color: Colors.white70,
                          size: 24,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Itinerary Timeline
// ─────────────────────────────────────────────────────────────────────────────
class _Activity {
  final String time;
  final String icon;
  final String title;
  final String note;
  const _Activity({
    required this.time,
    required this.icon,
    required this.title,
    required this.note,
  });
}

class _DayPlan {
  final int day;
  final String title;
  final List<_Activity> activities;
  const _DayPlan({
    required this.day,
    required this.title,
    required this.activities,
  });
}

class _ItineraryTimeline extends StatefulWidget {
  final List<_DayPlan> days;
  final Color accentColor;
  const _ItineraryTimeline({required this.days, required this.accentColor});

  @override
  State<_ItineraryTimeline> createState() => _ItineraryTimelineState();
}

class _ItineraryTimelineState extends State<_ItineraryTimeline> {
  int _openDay = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: widget.days.map((day) {
        final isOpen = day.day - 1 == _openDay;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: GestureDetector(
            onTap: () => setState(() => _openDay = isOpen ? -1 : day.day - 1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              decoration: BoxDecoration(
                color: AppColors.surface1,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isOpen
                      ? widget.accentColor.withOpacity(0.4)
                      : AppColors.border,
                  width: isOpen ? 1.5 : 1,
                ),
              ),
              child: Column(
                children: [
                  // Day header
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: isOpen
                                ? widget.accentColor
                                : AppColors.surface2,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              '${day.day}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: isOpen
                                    ? Colors.white
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            day.title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        AnimatedRotation(
                          turns: isOpen ? 0.5 : 0,
                          duration: const Duration(milliseconds: 250),
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: isOpen
                                ? widget.accentColor
                                : AppColors.textHint,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Activities
                  AnimatedCrossFade(
                    crossFadeState: isOpen
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    duration: const Duration(milliseconds: 280),
                    sizeCurve: Curves.easeInOutCubic,
                    firstChild: const SizedBox(width: double.infinity),
                    secondChild: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                      child: Column(
                        children: day.activities.asMap().entries.map((entry) {
                          final i = entry.key;
                          final a = entry.value;
                          final isLast = i == day.activities.length - 1;
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Timeline spine
                              Column(
                                children: [
                                  Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      color: widget.accentColor.withOpacity(
                                        0.12,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Text(
                                        a.icon,
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ),
                                  ),
                                  if (!isLast)
                                    Container(
                                      width: 1.5,
                                      height: 36,
                                      color: widget.accentColor.withOpacity(
                                        0.2,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    bottom: isLast ? 0 : 20,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            a.time,
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: widget.accentColor,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              a.title,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        a.note,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reviews Summary
// ─────────────────────────────────────────────────────────────────────────────
class _ReviewsSummary extends StatelessWidget {
  final double rating;
  final int count;
  final Color accentColor;

  const _ReviewsSummary({
    required this.rating,
    required this.count,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final bars = [0.82, 0.65, 0.3, 0.1, 0.05];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface1,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Big number
          Column(
            children: [
              Text(
                rating.toString(),
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                  height: 1,
                ),
              ),
              Row(
                children: List.generate(
                  5,
                  (i) => Icon(
                    i < rating.floor()
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: const Color(0xFFF59E0B),
                    size: 14,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$count reviews',
                style: const TextStyle(fontSize: 11, color: AppColors.textHint),
              ),
            ],
          ),
          const SizedBox(width: 20),
          // Star bars
          Expanded(
            child: Column(
              children: List.generate(5, (i) {
                final stars = 5 - i;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Text(
                        '$stars',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textHint,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: bars[i],
                            backgroundColor: AppColors.surface2,
                            valueColor: AlwaysStoppedAnimation(accentColor),
                            minHeight: 6,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Booking Bar
// ─────────────────────────────────────────────────────────────────────────────
class _BookingBar extends StatelessWidget {
  final ExploreEntry entry;
  const _BookingBar({required this.entry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Starting from',
                style: TextStyle(fontSize: 11, color: AppColors.textHint),
              ),
              Text(
                entry.price,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
              const Text(
                'per person, incl. taxes',
                style: TextStyle(fontSize: 10, color: AppColors.textHint),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: GestureDetector(
              onTap: () => HapticFeedback.mediumImpact(),
              child: Container(
                height: 54,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      entry.accentColor,
                      entry.accentColor.withOpacity(0.75),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: entry.accentColor.withOpacity(0.45),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Center(
                  child: Text(
                    'Book This Trip',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────────────────────────────────────
class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w800,
      color: AppColors.textPrimary,
      letterSpacing: -0.3,
    ),
  );
}

class _TagChip extends StatelessWidget {
  final String label;
  final Color color;
  const _TagChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: color.withOpacity(0.2),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: color.withOpacity(0.4)),
    ),
    child: Text(
      label,
      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
    ),
  );
}
