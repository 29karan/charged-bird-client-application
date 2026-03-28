// travel_form.dart
// Collapsible form that animates into a summary chip strip on submit

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';

class TravelFormData {
  final int days;
  final DateTimeRange? dateRange;
  final String destination;
  final String vibe;

  const TravelFormData({
    required this.days,
    this.dateRange,
    required this.destination,
    required this.vibe,
  });
}

class TravelFormWidget extends StatefulWidget {
  final void Function(TravelFormData data) onSubmit;

  const TravelFormWidget({super.key, required this.onSubmit});

  @override
  State<TravelFormWidget> createState() => _TravelFormWidgetState();
}

class _TravelFormWidgetState extends State<TravelFormWidget>
    with TickerProviderStateMixin {
  // ── Controllers ─────────────────────────────────────────────────────────
  late final AnimationController _entranceCtrl;
  late final AnimationController _collapseCtrl;
  late final List<Animation<double>> _sectionFades;
  late final List<Animation<Offset>> _sectionSlides;

  // ── Form State ──────────────────────────────────────────────────────────
  double _days = 5;
  DateTimeRange? _dateRange;
  final TextEditingController _destCtrl = TextEditingController();
  String? _vibe;
  bool _submitted = false;
  int _activeSection = 0; // which accordion is open

  static const _vibes = [
    ('🏔️', 'Adventure'),
    ('💻', 'Workation'),
    ('🌊', 'Relaxation'),
    ('🍜', 'Culture'),
    ('🎉', 'Nightlife'),
    ('🧘', 'Wellness'),
  ];

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  bool get _canSubmit =>
      _days > 0 && (_destCtrl.text.isNotEmpty || _vibe != null);

  @override
  void initState() {
    super.initState();
    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _collapseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    // Staggered section animations
    _sectionFades = List.generate(4, (i) {
      final start = i * 0.15;
      return Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(
          parent: _entranceCtrl,
          curve: Interval(
            start,
            (start + 0.4).clamp(0, 1),
            curve: Curves.easeOut,
          ),
        ),
      );
    });

    _sectionSlides = List.generate(4, (i) {
      final start = i * 0.15;
      return Tween<Offset>(
        begin: const Offset(0, 0.25),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _entranceCtrl,
          curve: Interval(
            start,
            (start + 0.4).clamp(0, 1),
            curve: Curves.easeOutCubic,
          ),
        ),
      );
    });

    _entranceCtrl.forward();
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    _collapseCtrl.dispose();
    _destCtrl.dispose();
    super.dispose();
  }

  // ── Submit ───────────────────────────────────────────────────────────────
  void _handleSubmit() {
    if (!_canSubmit) return;
    HapticFeedback.mediumImpact();
    setState(() => _submitted = true);
    _collapseCtrl.forward();
    widget.onSubmit(
      TravelFormData(
        days: _days.round(),
        dateRange: _dateRange,
        destination: _destCtrl.text,
        vibe: _vibe ?? '',
      ),
    );
  }

  void expandForm() {
    setState(() => _submitted = false);
    _collapseCtrl.reverse();
  }

  // ── Build ────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_entranceCtrl, _collapseCtrl]),
      builder: (context, _) {
        final collapseProgress = CurvedAnimation(
          parent: _collapseCtrl,
          curve: Curves.easeInOutCubic,
        ).value;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Collapsed Summary Bar ─────────────────────────────────────
            if (_submitted)
              _SummaryBar(
                days: _days.round(),
                dateRange: _dateRange,
                destination: _destCtrl.text,
                vibe: _vibe ?? '',
                onEdit: expandForm,
                progress: collapseProgress,
              )
            else ...[
              // ── Section 0: Days ─────────────────────────────────────────
              FadeTransition(
                opacity: _sectionFades[0],
                child: SlideTransition(
                  position: _sectionSlides[0],
                  child: _AccordionSection(
                    index: 0,
                    activeIndex: _activeSection,
                    icon: Icons.schedule_rounded,
                    label: 'Duration',
                    valuePreview: '${_days.round()} days',
                    onTap: () => setState(() => _activeSection = 0),
                    child: _DaysBody(
                      value: _days,
                      onChanged: (v) => setState(() => _days = v),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // ── Section 1: Dates ────────────────────────────────────────
              FadeTransition(
                opacity: _sectionFades[1],
                child: SlideTransition(
                  position: _sectionSlides[1],
                  child: _AccordionSection(
                    index: 1,
                    activeIndex: _activeSection,
                    icon: Icons.calendar_month_rounded,
                    label: 'Travel Dates',
                    valuePreview: _dateRange != null
                        ? '${_dateRange!.start.day} ${_months[_dateRange!.start.month - 1]} → ${_dateRange!.end.day} ${_months[_dateRange!.end.month - 1]}'
                        : 'Optional',
                    onTap: () => setState(() => _activeSection = 1),
                    child: _DatesBody(
                      range: _dateRange,
                      onPick: () async {
                        final result = await showDateRangePicker(
                          context: context,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(
                            const Duration(days: 730),
                          ),
                          builder: (ctx, child) => Theme(
                            data: ThemeData.dark().copyWith(
                              colorScheme: ColorScheme.dark(
                                primary: AppColors.primary,
                                onPrimary: Colors.white,
                                surface: AppColors.surface1,
                              ),
                            ),
                            child: child!,
                          ),
                        );
                        if (result != null) setState(() => _dateRange = result);
                      },
                      onClear: () => setState(() => _dateRange = null),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // ── Section 2: Destination ──────────────────────────────────
              FadeTransition(
                opacity: _sectionFades[2],
                child: SlideTransition(
                  position: _sectionSlides[2],
                  child: _AccordionSection(
                    index: 2,
                    activeIndex: _activeSection,
                    icon: Icons.location_on_rounded,
                    label: 'Destination',
                    valuePreview: _destCtrl.text.isEmpty
                        ? 'Optional'
                        : _destCtrl.text,
                    onTap: () => setState(() => _activeSection = 2),
                    child: _DestinationBody(
                      controller: _destCtrl,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // ── Section 3: Vibe ─────────────────────────────────────────
              FadeTransition(
                opacity: _sectionFades[3],
                child: SlideTransition(
                  position: _sectionSlides[3],
                  child: _AccordionSection(
                    index: 3,
                    activeIndex: _activeSection,
                    icon: Icons.explore_rounded,
                    label: 'Travel Vibe',
                    valuePreview: _vibe ?? 'Optional',
                    onTap: () => setState(() => _activeSection = 3),
                    child: _VibeBody(
                      vibes: _vibes,
                      selected: _vibe,
                      onSelect: (v) => setState(() => _vibe = v),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ── CTA ─────────────────────────────────────────────────────
              FadeTransition(
                opacity: _sectionFades[3],
                child: _SubmitCTA(isReady: _canSubmit, onTap: _handleSubmit),
              ),
            ],
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Accordion Section Shell
// ─────────────────────────────────────────────────────────────────────────────
class _AccordionSection extends StatelessWidget {
  final int index;
  final int activeIndex;
  final IconData icon;
  final String label;
  final String valuePreview;
  final VoidCallback onTap;
  final Widget child;

  const _AccordionSection({
    required this.index,
    required this.activeIndex,
    required this.icon,
    required this.label,
    required this.valuePreview,
    required this.onTap,
    required this.child,
  });

  bool get _isOpen => index == activeIndex;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOutCubic,
      decoration: BoxDecoration(
        color: AppColors.surface1,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _isOpen
              ? AppColors.primary.withOpacity(0.6)
              : AppColors.border,
          width: _isOpen ? 1.5 : 1,
        ),
        boxShadow: _isOpen
            ? [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.15),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ]
            : [],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            // Header
            InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 15,
                ),
                child: Row(
                  children: [
                    // Icon badge
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        gradient: _isOpen
                            ? LinearGradient(
                                colors: [
                                  AppColors.primary,
                                  AppColors.primary.withOpacity(0.7),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : null,
                        color: _isOpen ? null : AppColors.surface2,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(
                        icon,
                        color: _isOpen ? Colors.white : AppColors.textSecondary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            label,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.3,
                            ),
                          ),
                          if (!_isOpen) ...[
                            const SizedBox(height: 2),
                            Text(
                              valuePreview,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: valuePreview == 'Optional'
                                    ? AppColors.textHint
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    AnimatedRotation(
                      turns: _isOpen ? 0.5 : 0,
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeInOutCubic,
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: _isOpen ? AppColors.primary : AppColors.textHint,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Body
            AnimatedCrossFade(
              firstChild: const SizedBox(width: double.infinity),
              secondChild: Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                child: child,
              ),
              crossFadeState: _isOpen
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 300),
              sizeCurve: Curves.easeInOutCubic,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Days Body
// ─────────────────────────────────────────────────────────────────────────────
class _DaysBody extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;
  const _DaysBody({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    const quickPicks = [2, 3, 5, 7, 14, 21];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Divider(color: AppColors.border, height: 1),
        const SizedBox(height: 16),
        // Big day display
        Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: value - 1, end: value),
            duration: const Duration(milliseconds: 180),
            builder: (_, v, __) => RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '${v.round()}',
                    style: const TextStyle(
                      fontSize: 56,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                      height: 1,
                    ),
                  ),
                  const TextSpan(
                    text: ' days',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 3,
            activeTrackColor: AppColors.primary,
            inactiveTrackColor: AppColors.border,
            thumbColor: Colors.white,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 11),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
            overlayColor: AppColors.primary.withOpacity(0.15),
          ),
          child: Slider(
            value: value,
            min: 1,
            max: 30,
            divisions: 29,
            onChanged: onChanged,
          ),
        ),
        const SizedBox(height: 8),
        // Quick picks
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: quickPicks.map((d) {
            final sel = value.round() == d;
            return GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                onChanged(d.toDouble());
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: sel ? AppColors.primary : AppColors.surface2,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: sel ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Text(
                  '${d}d',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: sel ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Dates Body
// ─────────────────────────────────────────────────────────────────────────────
class _DatesBody extends StatelessWidget {
  final DateTimeRange? range;
  final VoidCallback onPick;
  final VoidCallback onClear;
  const _DatesBody({
    required this.range,
    required this.onPick,
    required this.onClear,
  });

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Divider(color: AppColors.border, height: 1),
        const SizedBox(height: 16),
        if (range == null)
          GestureDetector(
            onTap: onPick,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 18),
              decoration: BoxDecoration(
                color: AppColors.surface2,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_rounded, color: AppColors.textHint, size: 18),
                  SizedBox(width: 6),
                  Text(
                    'Select date range',
                    style: TextStyle(color: AppColors.textHint, fontSize: 14),
                  ),
                ],
              ),
            ),
          )
        else
          Row(
            children: [
              Expanded(
                child: _DateTile(
                  label: 'DEPART',
                  date: range!.start,
                  onTap: onPick,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Container(width: 28, height: 1, color: AppColors.border),
              ),
              Expanded(
                child: _DateTile(
                  label: 'RETURN',
                  date: range!.end,
                  onTap: onPick,
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onClear,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.surface2,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    color: AppColors.textHint,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _DateTile extends StatelessWidget {
  final String label;
  final DateTime date;
  final VoidCallback onTap;
  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  const _DateTile({
    required this.label,
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.primary.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 9,
                letterSpacing: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${date.day} ${_months[date.month - 1]}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              '${date.year}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Destination Body
// ─────────────────────────────────────────────────────────────────────────────
class _DestinationBody extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  const _DestinationBody({required this.controller, required this.onChanged});

  static const _suggestions = [
    '🏝️ Goa',
    '🏔️ Manali',
    '🏜️ Jaisalmer',
    '🛶 Kerala',
    '🏰 Udaipur',
    '🌊 Andaman',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Divider(color: AppColors.border, height: 1),
        const SizedBox(height: 16),
        TextField(
          controller: controller,
          onChanged: onChanged,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 15),
          decoration: InputDecoration(
            hintText: 'City, region or country...',
            hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 14),
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: AppColors.textHint,
              size: 20,
            ),
            filled: true,
            fillColor: AppColors.surface2,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 14,
              horizontal: 14,
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Trending destinations',
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _suggestions.map((s) {
            final clean = s.substring(s.indexOf(' ') + 1);
            final sel = controller.text == clean;
            return GestureDetector(
              onTap: () {
                controller.text = clean;
                onChanged(clean);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: sel ? AppColors.primary : AppColors.surface2,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: sel ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Text(
                  s,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: sel ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Vibe Body
// ─────────────────────────────────────────────────────────────────────────────
class _VibeBody extends StatelessWidget {
  final List<(String, String)> vibes;
  final String? selected;
  final ValueChanged<String> onSelect;
  const _VibeBody({
    required this.vibes,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Divider(color: AppColors.border, height: 1),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.1,
          ),
          itemCount: vibes.length,
          itemBuilder: (_, i) {
            final (emoji, label) = vibes[i];
            final sel = selected == label;
            return GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                onSelect(label);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                decoration: BoxDecoration(
                  gradient: sel
                      ? const LinearGradient(
                          colors: [AppColors.primary, Color(0xFF1D4ED8)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  color: sel ? null : AppColors.surface2,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: sel ? Colors.transparent : AppColors.border,
                  ),
                  boxShadow: sel
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.35),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(emoji, style: const TextStyle(fontSize: 26)),
                    const SizedBox(height: 6),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: sel ? Colors.white : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Submit CTA
// ─────────────────────────────────────────────────────────────────────────────
class _SubmitCTA extends StatefulWidget {
  final bool isReady;
  final VoidCallback onTap;
  const _SubmitCTA({required this.isReady, required this.onTap});

  @override
  State<_SubmitCTA> createState() => _SubmitCTAState();
}

class _SubmitCTAState extends State<_SubmitCTA>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmerCtrl;

  @override
  void initState() {
    super.initState();
    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.isReady ? widget.onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: double.infinity,
        height: 58,
        decoration: BoxDecoration(
          gradient: widget.isReady
              ? const LinearGradient(
                  colors: [AppColors.primary, Color(0xFF1D4ED8)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                )
              : null,
          color: widget.isReady ? null : AppColors.surface1,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: widget.isReady ? Colors.transparent : AppColors.border,
          ),
          boxShadow: widget.isReady
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              widget.isReady ? 'Find My Trip  →' : 'Fill in at least 2 fields',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: widget.isReady ? Colors.white : AppColors.textHint,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Summary Bar (collapsed state after submit)
// ─────────────────────────────────────────────────────────────────────────────
class _SummaryBar extends StatelessWidget {
  final int days;
  final DateTimeRange? dateRange;
  final String destination;
  final String vibe;
  final VoidCallback onEdit;
  final double progress;

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  const _SummaryBar({
    required this.days,
    required this.dateRange,
    required this.destination,
    required this.vibe,
    required this.onEdit,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final chips = <String>[];
    chips.add('$days days');
    if (dateRange != null) {
      chips.add(
        '${dateRange!.start.day} ${_months[dateRange!.start.month - 1]} → ${dateRange!.end.day} ${_months[dateRange!.end.month - 1]}',
      );
    }
    if (destination.isNotEmpty) chips.add(destination);
    if (vibe.isNotEmpty) chips.add(vibe);

    return Opacity(
      opacity: progress,
      child: Transform.translate(
        offset: Offset(0, (1 - progress) * -12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surface1,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.primary.withOpacity(0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.12),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: chips
                      .map(
                        (c) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            c,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: onEdit,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface2,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.edit_rounded,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Edit',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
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
