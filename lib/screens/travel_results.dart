// travel_results.dart
// Animated results section with staggered card entrance

import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'travel_form.dart';

// ── Data Models ──────────────────────────────────────────────────────────────
class TripResult {
  final String title;
  final String subtitle;
  final String location;
  final String duration;
  final String price;
  final String tag;
  final Color tagColor;
  final String emoji;
  final double matchScore; // 0.0 – 1.0
  final List<String> highlights;

  const TripResult({
    required this.title,
    required this.subtitle,
    required this.location,
    required this.duration,
    required this.price,
    required this.tag,
    required this.tagColor,
    required this.emoji,
    required this.matchScore,
    required this.highlights,
  });
}

// ── Mock Generator (replace with real API) ───────────────────────────────────
List<TripResult> generateMockResults(TravelFormData data) {
  const all = [
    TripResult(
      title: 'Old Town Goa',
      subtitle: 'Portuguese charm meets beach bliss',
      location: 'Goa, India',
      duration: '4–6 days',
      price: '₹8,000',
      tag: 'Beach',
      tagColor: Color(0xFF0891B2),
      emoji: '🏝️',
      matchScore: 0.96,
      highlights: ['Palolem Beach', 'Spice Plantation', 'Old Fort Aguada'],
    ),
    TripResult(
      title: 'Himalayan Circuit',
      subtitle: 'Snow peaks and cedar forests',
      location: 'Manali, HP',
      duration: '5–7 days',
      price: '₹12,000',
      tag: 'Adventure',
      tagColor: Color(0xFF059669),
      emoji: '🏔️',
      matchScore: 0.88,
      highlights: ['Rohtang Pass', 'Hadimba Temple', 'Solang Valley'],
    ),
    TripResult(
      title: 'Desert Kingdom',
      subtitle: 'Golden dunes and camel safaris',
      location: 'Jaisalmer, Raj',
      duration: '3–4 days',
      price: '₹6,500',
      tag: 'Culture',
      tagColor: Color(0xFFF59E0B),
      emoji: '🏜️',
      matchScore: 0.82,
      highlights: ['Sam Sand Dunes', 'Jaisalmer Fort', 'Desert Camp'],
    ),
    TripResult(
      title: 'Backwater Escape',
      subtitle: 'Houseboat cruises through canals',
      location: 'Alleppey, Kerala',
      duration: '3–5 days',
      price: '₹9,000',
      tag: 'Relaxation',
      tagColor: Color(0xFF7C3AED),
      emoji: '🛶',
      matchScore: 0.78,
      highlights: ['Vembanad Lake', 'Kumarakom Bird Sanctuary', 'Spice Tour'],
    ),
    TripResult(
      title: 'Lake City Royale',
      subtitle: 'Palaces mirrored in still water',
      location: 'Udaipur, Raj',
      duration: '4–5 days',
      price: '₹10,000',
      tag: 'Luxury',
      tagColor: Color(0xFFDB2777),
      emoji: '🏰',
      matchScore: 0.74,
      highlights: ['Lake Pichola', 'City Palace', 'Sajjangarh Fort'],
    ),
  ];
  return all;
}

// ─────────────────────────────────────────────────────────────────────────────
// Results Section Widget
// ─────────────────────────────────────────────────────────────────────────────
class TravelResultsSection extends StatefulWidget {
  final TravelFormData? formData;

  const TravelResultsSection({super.key, required this.formData});

  @override
  State<TravelResultsSection> createState() => _TravelResultsSectionState();
}

class _TravelResultsSectionState extends State<TravelResultsSection>
    with TickerProviderStateMixin {
  late final AnimationController _headerCtrl;
  late final AnimationController _listCtrl;
  late final List<AnimationController> _cardCtrls;

  List<TripResult>? _results;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _headerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _listCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _cardCtrls = List.generate(
      5,
      (_) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  void didUpdateWidget(TravelResultsSection old) {
    super.didUpdateWidget(old);
    if (widget.formData != null && widget.formData != old.formData) {
      _runLoadSequence();
    }
  }

  Future<void> _runLoadSequence() async {
    // Reset
    _headerCtrl.reset();
    _listCtrl.reset();
    for (final c in _cardCtrls) c.reset();
    setState(() {
      _results = null;
      _loading = true;
    });

    await Future.delayed(const Duration(milliseconds: 200));
    _headerCtrl.forward();

    await Future.delayed(const Duration(milliseconds: 600));
    setState(() {
      _results = generateMockResults(widget.formData!);
      _loading = false;
    });

    // Stagger card animations
    for (int i = 0; i < _cardCtrls.length; i++) {
      await Future.delayed(const Duration(milliseconds: 80));
      _cardCtrls[i].forward();
    }
  }

  @override
  void dispose() {
    _headerCtrl.dispose();
    _listCtrl.dispose();
    for (final c in _cardCtrls) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.formData == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Section Header ─────────────────────────────────────────────────
        FadeTransition(
          opacity: CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOut),
          child: SlideTransition(
            position:
                Tween<Offset>(
                  begin: const Offset(0, 0.2),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: _headerCtrl,
                    curve: Curves.easeOutCubic,
                  ),
                ),
            child: _ResultsHeader(
              isLoading: _loading,
              count: _results?.length ?? 0,
              formData: widget.formData!,
            ),
          ),
        ),

        const SizedBox(height: 16),

        // ── Loading Shimmer ────────────────────────────────────────────────
        if (_loading)
          Column(
            children: List.generate(
              3,
              (i) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ShimmerCard(delay: i * 100),
              ),
            ),
          )
        // ── Results List ───────────────────────────────────────────────────
        else if (_results != null)
          ...List.generate(_results!.length, (i) {
            final result = _results![i];
            final ctrl = i < _cardCtrls.length
                ? _cardCtrls[i]
                : _cardCtrls.last;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AnimatedBuilder(
                animation: ctrl,
                builder: (_, __) {
                  final anim = CurvedAnimation(
                    parent: ctrl,
                    curve: Curves.easeOutCubic,
                  );
                  return FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.18),
                        end: Offset.zero,
                      ).animate(anim),
                      child: _TripCard(
                        result: result,
                        rank: i + 1,
                        isTop: i == 0,
                      ),
                    ),
                  );
                },
              ),
            );
          }),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Results Header
// ─────────────────────────────────────────────────────────────────────────────
class _ResultsHeader extends StatelessWidget {
  final bool isLoading;
  final int count;
  final TravelFormData formData;

  const _ResultsHeader({
    required this.isLoading,
    required this.count,
    required this.formData,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: isLoading
                          ? AppColors.secondary
                          : AppColors.success,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isLoading ? 'Finding trips...' : '$count trips found',
                    style: TextStyle(
                      fontSize: 12,
                      color: isLoading
                          ? AppColors.secondary
                          : AppColors.success,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Curated for you',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        // Filter button
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.surface1,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.tune_rounded,
                size: 16,
                color: AppColors.textSecondary,
              ),
              SizedBox(width: 6),
              Text(
                'Filter',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Trip Result Card
// ─────────────────────────────────────────────────────────────────────────────
class _TripCard extends StatefulWidget {
  final TripResult result;
  final int rank;
  final bool isTop;
  const _TripCard({
    required this.result,
    required this.rank,
    required this.isTop,
  });

  @override
  State<_TripCard> createState() => _TripCardState();
}

class _TripCardState extends State<_TripCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressCtrl;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      lowerBound: 0.97,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _pressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.result;
    return GestureDetector(
      onTapDown: (_) => _pressCtrl.reverse(),
      onTapUp: (_) => _pressCtrl.forward(),
      onTapCancel: () => _pressCtrl.forward(),
      child: ScaleTransition(
        scale: _pressCtrl,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface1,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: widget.isTop
                  ? AppColors.primary.withOpacity(0.4)
                  : AppColors.border,
              width: widget.isTop ? 1.5 : 1,
            ),
            boxShadow: widget.isTop
                ? [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.12),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Row 1: Emoji + Title + Save ─────────────────────────
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Emoji badge
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.surface2,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: Text(
                          r.emoji,
                          style: const TextStyle(fontSize: 26),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top badge
                          if (widget.isTop)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      AppColors.secondary,
                                      Color(0xFFEF4444),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  '✦ Best Match',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ),
                            ),
                          Text(
                            r.title,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            r.subtitle,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Save button
                    GestureDetector(
                      onTap: () => setState(() => _saved = !_saved),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: _saved
                              ? AppColors.secondary.withOpacity(0.15)
                              : AppColors.surface2,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _saved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: _saved
                              ? AppColors.secondary
                              : AppColors.textHint,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // ── Row 2: Meta chips ─────────────────────────────────────
                Row(
                  children: [
                    _MetaChip(
                      icon: Icons.location_on_outlined,
                      label: r.location,
                    ),
                    const SizedBox(width: 8),
                    _MetaChip(icon: Icons.schedule_rounded, label: r.duration),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: r.tagColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        r.tag,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: r.tagColor,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // ── Row 3: Match bar + price ───────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Match',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Text(
                                '${(r.matchScore * 100).round()}%',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: r.matchScore > 0.85
                                      ? AppColors.success
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: r.matchScore,
                              backgroundColor: AppColors.surface2,
                              valueColor: AlwaysStoppedAnimation(
                                r.matchScore > 0.85
                                    ? AppColors.success
                                    : AppColors.primary,
                              ),
                              minHeight: 5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'FROM',
                          style: TextStyle(
                            fontSize: 9,
                            letterSpacing: 1.2,
                            color: AppColors.textHint,
                          ),
                        ),
                        Text(
                          r.price,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const Text(
                          '/ person',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.textHint,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // ── Row 4: Highlights ─────────────────────────────────────
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: r.highlights
                      .map(
                        (h) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface2,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            h,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),

                const SizedBox(height: 14),

                // ── CTA ────────────────────────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.isTop
                          ? AppColors.primary
                          : AppColors.surface2,
                      foregroundColor: widget.isTop
                          ? Colors.white
                          : AppColors.textPrimary,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      widget.isTop ? 'Explore This Trip →' : 'View Details',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.textHint),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shimmer Loading Card
// ─────────────────────────────────────────────────────────────────────────────
class _ShimmerCard extends StatefulWidget {
  final int delay;
  const _ShimmerCard({required this.delay});

  @override
  State<_ShimmerCard> createState() => _ShimmerCardState();
}

class _ShimmerCardState extends State<_ShimmerCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) {
        final opacity = 0.3 + (_anim.value * 0.35);
        return Container(
          height: 90,
          decoration: BoxDecoration(
            color: AppColors.surface1.withOpacity(opacity),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border),
          ),
        );
      },
    );
  }
}
