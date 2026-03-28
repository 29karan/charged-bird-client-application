// explore_section.dart
// Horizontally scrollable Explore feed with categories, rich media cards,
// and an expandable media viewer per entry.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:chargedbird/theme/app_colors.dart';
import 'detail_page.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Data Models
// ─────────────────────────────────────────────────────────────────────────────
enum MediaType { photo, video, reel }

class ExploreMedia {
  final MediaType type;
  final String url; // asset path or network url
  final String? caption;
  final Color placeholderColor; // used as placeholder while image loads

  const ExploreMedia({
    required this.type,
    required this.url,
    this.caption,
    required this.placeholderColor,
  });
}

class ExploreEntry {
  final String id;
  final String title;
  final String location;
  final String category;
  final String duration;
  final String difficulty; // Easy / Moderate / Hard
  final double rating;
  final int reviewCount;
  final String description;
  final List<ExploreMedia> media;
  final List<String> tags;
  final String price;
  final Color accentColor;
  final String emoji;
  final bool isTrending;
  final bool isSaved;

  const ExploreEntry({
    required this.id,
    required this.title,
    required this.location,
    required this.category,
    required this.duration,
    required this.difficulty,
    required this.rating,
    required this.reviewCount,
    required this.description,
    required this.media,
    required this.tags,
    required this.price,
    required this.accentColor,
    required this.emoji,
    this.isTrending = false,
    this.isSaved = false,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Mock Data
// ─────────────────────────────────────────────────────────────────────────────
final kExploreEntries = <ExploreEntry>[
  ExploreEntry(
    id: '1',
    title: 'Spiti Valley Circuit',
    location: 'Himachal Pradesh',
    category: 'Adventure',
    duration: '8 Days',
    difficulty: 'Hard',
    rating: 4.9,
    reviewCount: 312,
    description:
        'A raw, high-altitude odyssey through one of India\'s most dramatic landscapes. '
        'From Key Monastery perched on a cliff to the surreal Chandratal Lake, every '
        'mile rewards with vistas that feel beyond this world. Best done June–September.',
    media: [
      ExploreMedia(
        type: MediaType.photo,
        url: 'spiti_1',
        placeholderColor: Color(0xFF1E3A5F),
      ),
      ExploreMedia(
        type: MediaType.video,
        url: 'spiti_2',
        placeholderColor: Color(0xFF2D4A6F),
        caption: 'Key Monastery at sunrise',
      ),
      ExploreMedia(
        type: MediaType.photo,
        url: 'spiti_3',
        placeholderColor: Color(0xFF162B47),
      ),
    ],
    tags: ['High Altitude', 'Monastery', 'Road Trip', 'Snow'],
    price: '₹18,000',
    accentColor: Color(0xFF2563EB),
    emoji: '🏔️',
    isTrending: true,
  ),
  ExploreEntry(
    id: '2',
    title: 'Backwater Houseboat',
    location: 'Alleppey, Kerala',
    category: 'Relaxation',
    duration: '3 Days',
    difficulty: 'Easy',
    rating: 4.8,
    reviewCount: 528,
    description:
        'Drift through a labyrinth of shimmering canals on a traditional kettuvallam. '
        'Wake up to mist rising off Vembanad Lake, watch fishermen cast their Chinese '
        'nets, and feast on coconut-laced curries made fresh on board.',
    media: [
      ExploreMedia(
        type: MediaType.photo,
        url: 'kerala_1',
        placeholderColor: Color(0xFF1A4A3A),
      ),
      ExploreMedia(
        type: MediaType.photo,
        url: 'kerala_2',
        placeholderColor: Color(0xFF0F3528),
      ),
      ExploreMedia(
        type: MediaType.reel,
        url: 'kerala_3',
        placeholderColor: Color(0xFF245A46),
        caption: 'Sunrise on the backwaters',
      ),
    ],
    tags: ['Houseboat', 'Sunset', 'Seafood', 'Nature'],
    price: '₹9,500',
    accentColor: Color(0xFF059669),
    emoji: '🛶',
    isTrending: false,
  ),
  ExploreEntry(
    id: '3',
    title: 'Thar Desert Safari',
    location: 'Jaisalmer, Rajasthan',
    category: 'Culture',
    duration: '2 Days',
    difficulty: 'Easy',
    rating: 4.7,
    reviewCount: 743,
    description:
        'Camel-back into the golden dunes of Sam, sleep under a canopy of a billion '
        'stars, and be woken by folk musicians at dawn. Jaisalmer fort glows honey-gold '
        'at every hour — plan at least one sunrise on the battlements.',
    media: [
      ExploreMedia(
        type: MediaType.photo,
        url: 'jais_1',
        placeholderColor: Color(0xFF5C3A1E),
      ),
      ExploreMedia(
        type: MediaType.video,
        url: 'jais_2',
        placeholderColor: Color(0xFF7A4E28),
        caption: 'Camel caravan at dusk',
      ),
      ExploreMedia(
        type: MediaType.photo,
        url: 'jais_3',
        placeholderColor: Color(0xFF4A2E14),
      ),
    ],
    tags: ['Desert Camp', 'Camel', 'Stargazing', 'Folk Music'],
    price: '₹6,500',
    accentColor: Color(0xFFF59E0B),
    emoji: '🏜️',
    isTrending: true,
  ),
  ExploreEntry(
    id: '4',
    title: 'Andaman Dive Trail',
    location: 'Port Blair & Havelock',
    category: 'Adventure',
    duration: '5 Days',
    difficulty: 'Moderate',
    rating: 4.9,
    reviewCount: 219,
    description:
        'Slip beneath the turquoise surface into coral gardens teeming with marine life. '
        'Radhanagar Beach (Asia\'s finest) bookends a dive itinerary covering Elephant '
        'Beach and Neil Island reefs — unforgettable even for first-timers.',
    media: [
      ExploreMedia(
        type: MediaType.photo,
        url: 'and_1',
        placeholderColor: Color(0xFF0C4A6E),
      ),
      ExploreMedia(
        type: MediaType.reel,
        url: 'and_2',
        placeholderColor: Color(0xFF075985),
        caption: 'Coral reef at Elephant Beach',
      ),
      ExploreMedia(
        type: MediaType.photo,
        url: 'and_3',
        placeholderColor: Color(0xFF0369A1),
      ),
    ],
    tags: ['Scuba', 'Snorkeling', 'Beach', 'Marine Life'],
    price: '₹14,000',
    accentColor: Color(0xFF0EA5E9),
    emoji: '🤿',
    isTrending: false,
  ),
  ExploreEntry(
    id: '5',
    title: 'Coorg Coffee Trail',
    location: 'Coorg, Karnataka',
    category: 'Workation',
    duration: '4 Days',
    difficulty: 'Easy',
    rating: 4.6,
    reviewCount: 381,
    description:
        'Nestle into a plantation bungalow wrapped in mist and cardamom-scented air. '
        'Days alternate between co-working from the veranda, waterfall hikes, and '
        'learning the full bean-to-cup process with local farmers.',
    media: [
      ExploreMedia(
        type: MediaType.photo,
        url: 'coorg_1',
        placeholderColor: Color(0xFF2D4A20),
      ),
      ExploreMedia(
        type: MediaType.photo,
        url: 'coorg_2',
        placeholderColor: Color(0xFF3A5A28),
      ),
    ],
    tags: ['Coffee', 'Plantation', 'Workation', 'Mist'],
    price: '₹7,200',
    accentColor: Color(0xFF84CC16),
    emoji: '☕',
    isTrending: false,
  ),
];

const kCategories = [
  'All',
  'Adventure',
  'Relaxation',
  'Culture',
  'Workation',
  'Wellness',
];

// ─────────────────────────────────────────────────────────────────────────────
// Explore Section Widget
// ─────────────────────────────────────────────────────────────────────────────
class ExploreSectionWidget extends StatefulWidget {
  const ExploreSectionWidget({super.key});

  @override
  State<ExploreSectionWidget> createState() => _ExploreSectionWidgetState();
}

class _ExploreSectionWidgetState extends State<ExploreSectionWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceCtrl;
  String _activeCategory = 'All';
  final ScrollController _cardScrollCtrl = ScrollController();

  List<ExploreEntry> get _filtered => _activeCategory == 'All'
      ? kExploreEntries
      : kExploreEntries.where((e) => e.category == _activeCategory).toList();

  @override
  void initState() {
    super.initState();
    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    _cardScrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ──────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            child: _SectionHeader(),
          ),
          const SizedBox(height: 16),

          // ── Category Filter ──────────────────────────────────────────────
          _CategoryFilter(
            categories: kCategories,
            active: _activeCategory,
            onSelect: (c) {
              HapticFeedback.selectionClick();
              setState(() => _activeCategory = c);
            },
          ),
          const SizedBox(height: 18),

          // ── Horizontal Card Scroll ───────────────────────────────────────
          SizedBox(
            height: 420,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              child: ListView.builder(
                key: ValueKey(_activeCategory),
                controller: _cardScrollCtrl,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                physics: const BouncingScrollPhysics(),
                itemCount: _filtered.length,
                itemBuilder: (ctx, i) {
                  return Padding(
                    padding: EdgeInsets.only(
                      right: i == _filtered.length - 1 ? 0 : 14,
                    ),
                    child: _ExploreCard(
                      entry: _filtered[i],
                      index: i,
                      onTap: () => Navigator.of(
                        context,
                      ).push(_slideRoute(DetailPage(entry: _filtered[i]))),
                    ),
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 20),

          // ── Trending Row (small chips) ───────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _TrendingRow(),
          ),
        ],
      ),
    );
  }
}

PageRouteBuilder _slideRoute(Widget page) => PageRouteBuilder(
  pageBuilder: (_, a, __) => page,
  transitionsBuilder: (_, anim, __, child) => SlideTransition(
    position: Tween<Offset>(
      begin: const Offset(1, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
    child: child,
  ),
  transitionDuration: const Duration(milliseconds: 380),
);

// ─────────────────────────────────────────────────────────────────────────────
// Section Header
// ─────────────────────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Explore',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Curated itineraries & experiences',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          ],
        ),
        TextButton(
          onPressed: () {},
          style: TextButton.styleFrom(foregroundColor: AppColors.primary),
          child: const Text(
            'See all →',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Category Filter Pills
// ─────────────────────────────────────────────────────────────────────────────
class _CategoryFilter extends StatelessWidget {
  final List<String> categories;
  final String active;
  final ValueChanged<String> onSelect;

  const _CategoryFilter({
    required this.categories,
    required this.active,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        physics: const BouncingScrollPhysics(),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final cat = categories[i];
          final sel = cat == active;
          return GestureDetector(
            onTap: () => onSelect(cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                gradient: sel
                    ? const LinearGradient(
                        colors: [AppColors.primary, Color(0xFF1D4ED8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: sel ? null : AppColors.surface1,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: sel ? Colors.transparent : AppColors.border,
                ),
                boxShadow: sel
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : [],
              ),
              child: Center(
                child: Text(
                  cat,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: sel ? Colors.white : AppColors.textSecondary,
                  ),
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
// Explore Card (tall, with media carousel)
// ─────────────────────────────────────────────────────────────────────────────
class _ExploreCard extends StatefulWidget {
  final ExploreEntry entry;
  final int index;
  final VoidCallback onTap;

  const _ExploreCard({
    required this.entry,
    required this.index,
    required this.onTap,
  });

  @override
  State<_ExploreCard> createState() => _ExploreCardState();
}

class _ExploreCardState extends State<_ExploreCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceCtrl;
  int _activeMedia = 0;
  bool _saved = false;
  final PageController _pageCtrl = PageController();

  @override
  void initState() {
    super.initState();
    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    Future.delayed(Duration(milliseconds: widget.index * 90), () {
      if (mounted) _entranceCtrl.forward();
    });
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.entry;
    return AnimatedBuilder(
      animation: _entranceCtrl,
      builder: (_, child) {
        final t = CurvedAnimation(
          parent: _entranceCtrl,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: t,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.15, 0),
              end: Offset.zero,
            ).animate(t),
            child: child,
          ),
        );
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          width: 280,
          decoration: BoxDecoration(
            color: AppColors.surface1,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: e.accentColor.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Media Carousel ──────────────────────────────────────
                SizedBox(
                  height: 210,
                  child: Stack(
                    children: [
                      // Pages
                      PageView.builder(
                        controller: _pageCtrl,
                        itemCount: e.media.length,
                        onPageChanged: (i) => setState(() => _activeMedia = i),
                        itemBuilder: (_, mi) {
                          final m = e.media[mi];
                          return Stack(
                            fit: StackFit.expand,
                            children: [
                              // Placeholder colored bg
                              Container(color: m.placeholderColor),
                              // Gradient overlay
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withOpacity(0.5),
                                    ],
                                    stops: const [0.4, 1.0],
                                  ),
                                ),
                              ),
                              // Media type badge
                              Positioned(
                                top: 12,
                                left: 12,
                                child: _MediaBadge(type: m.type),
                              ),
                              // Caption
                              if (m.caption != null)
                                Positioned(
                                  bottom: 10,
                                  left: 12,
                                  right: 12,
                                  child: Text(
                                    m.caption!,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.white70,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                          );
                        },
                      ),

                      // Dots
                      if (e.media.length > 1)
                        Positioned(
                          bottom: 10,
                          right: 12,
                          child: Row(
                            children: List.generate(e.media.length, (i) {
                              final active = i == _activeMedia;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: active ? 16 : 5,
                                height: 5,
                                margin: const EdgeInsets.only(left: 3),
                                decoration: BoxDecoration(
                                  color: active ? Colors.white : Colors.white38,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              );
                            }),
                          ),
                        ),

                      // Save button
                      Positioned(
                        top: 12,
                        right: 12,
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _saved = !_saved);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: _saved
                                  ? AppColors.secondary
                                  : Colors.black38,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _saved
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ),

                      // Trending badge
                      if (e.isTrending)
                        Positioned(
                          top: 12,
                          left: e.media.first.type != MediaType.photo ? 70 : 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.secondary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.local_fire_department_rounded,
                                  color: Colors.white,
                                  size: 11,
                                ),
                                SizedBox(width: 3),
                                Text(
                                  'Trending',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // ── Info Section ────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title + emoji
                      Row(
                        children: [
                          Text(e.emoji, style: const TextStyle(fontSize: 18)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              e.title,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),

                      // Location
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 12,
                            color: AppColors.textHint,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            e.location,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Meta row
                      Row(
                        children: [
                          _SmallChip(e.duration, e.accentColor),
                          const SizedBox(width: 6),
                          _SmallChip(
                            e.difficulty,
                            _difficultyColor(e.difficulty),
                          ),
                          const Spacer(),
                          // Rating
                          Row(
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: Color(0xFFF59E0B),
                                size: 14,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                e.rating.toString(),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Price + CTA
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: e.price,
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: e.accentColor,
                                  ),
                                ),
                                const TextSpan(
                                  text: ' /person',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textHint,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  e.accentColor,
                                  e.accentColor.withOpacity(0.75),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: e.accentColor.withOpacity(0.35),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Text(
                              'View →',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _difficultyColor(String d) => switch (d) {
    'Easy' => AppColors.success,
    'Moderate' => AppColors.secondary,
    _ => AppColors.error,
  };
}

class _SmallChip extends StatelessWidget {
  final String label;
  final Color color;
  const _SmallChip(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _MediaBadge extends StatelessWidget {
  final MediaType type;
  const _MediaBadge({required this.type});

  @override
  Widget build(BuildContext context) {
    if (type == MediaType.photo) return const SizedBox.shrink();
    final isReel = type == MediaType.reel;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isReel ? Icons.loop_rounded : Icons.play_circle_rounded,
            color: Colors.white,
            size: 12,
          ),
          const SizedBox(width: 4),
          Text(
            isReel ? 'Reel' : 'Video',
            style: const TextStyle(
              fontSize: 10,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Trending Row
// ─────────────────────────────────────────────────────────────────────────────
class _TrendingRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final trending = kExploreEntries.where((e) => e.isTrending).toList();
    if (trending.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(
              Icons.local_fire_department_rounded,
              color: AppColors.secondary,
              size: 16,
            ),
            SizedBox(width: 6),
            Text(
              'Trending Now',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...trending.map(
          (e) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface1,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: e.accentColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        e.emoji,
                        style: const TextStyle(fontSize: 22),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          e.location,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    e.price,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: e.accentColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
