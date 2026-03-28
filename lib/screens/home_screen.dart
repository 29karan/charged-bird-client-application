// home_page.dart
// Main container: animated header + form + results in a single scroll

import 'package:flutter/material.dart';
// import 'app_colors.dart';
import '../theme/app_colors.dart';
import 'travel_form.dart';
import 'travel_results.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Home Page Container
// ─────────────────────────────────────────────────────────────────────────────
class TravelHomePage extends StatefulWidget {
  const TravelHomePage({super.key});

  @override
  State<TravelHomePage> createState() => _TravelHomePageState();
}

class _TravelHomePageState extends State<TravelHomePage>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollCtrl = ScrollController();
  late final AnimationController _headerCtrl;
  TravelFormData? _formData;

  @override
  void initState() {
    super.initState();
    _headerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _headerCtrl.forward();
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _headerCtrl.dispose();
    super.dispose();
  }

  void _onFormSubmit(TravelFormData data) {
    setState(() => _formData = data);
    // Scroll to results after a brief delay
    Future.delayed(const Duration(milliseconds: 500), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // ── Ambient background orbs ──────────────────────────────────────
          const _AmbientBackground(),

          // ── Main scroll view ─────────────────────────────────────────────
          SafeArea(
            child: CustomScrollView(
              controller: _scrollCtrl,
              physics: const BouncingScrollPhysics(),
              slivers: [
                // ── Top Nav ─────────────────────────────────────────────
                SliverToBoxAdapter(child: _TopNav(animCtrl: _headerCtrl)),

                // ── Hero Header ──────────────────────────────────────────
                SliverToBoxAdapter(child: _HeroHeader(animCtrl: _headerCtrl)),

                // ── Form ─────────────────────────────────────────────────
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverToBoxAdapter(
                    child: TravelFormWidget(onSubmit: _onFormSubmit),
                  ),
                ),

                // ── Divider / transition ─────────────────────────────────
                if (_formData != null)
                  SliverToBoxAdapter(child: _SectionDivider()),

                // ── Results ──────────────────────────────────────────────
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverToBoxAdapter(
                    child: TravelResultsSection(formData: _formData),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 60)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Ambient Background (animated gradient orbs)
// ─────────────────────────────────────────────────────────────────────────────
class _AmbientBackground extends StatefulWidget {
  const _AmbientBackground();

  @override
  State<_AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<_AmbientBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        final t = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut).value;
        return SizedBox.expand(child: CustomPaint(painter: _OrbPainter(t)));
      },
    );
  }
}

class _OrbPainter extends CustomPainter {
  final double t;
  const _OrbPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    // Blue orb (top-right)
    final paint1 = Paint()
      ..shader =
          RadialGradient(
            colors: [
              const Color(0xFF2563EB).withOpacity(0.18 + t * 0.07),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * (0.75 + t * 0.1), size.height * 0.15),
              radius: 220,
            ),
          );
    canvas.drawCircle(
      Offset(size.width * (0.75 + t * 0.1), size.height * 0.15),
      220,
      paint1,
    );

    // Orange orb (bottom-left)
    final paint2 = Paint()
      ..shader =
          RadialGradient(
            colors: [
              const Color(0xFFF97316).withOpacity(0.10 + t * 0.05),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(
                size.width * (0.15 - t * 0.05),
                size.height * 0.85,
              ),
              radius: 180,
            ),
          );
    canvas.drawCircle(
      Offset(size.width * (0.15 - t * 0.05), size.height * 0.85),
      180,
      paint2,
    );
  }

  @override
  bool shouldRepaint(_OrbPainter old) => old.t != t;
}

// ─────────────────────────────────────────────────────────────────────────────
// Top Nav Bar
// ─────────────────────────────────────────────────────────────────────────────
class _TopNav extends StatelessWidget {
  final AnimationController animCtrl;
  const _TopNav({required this.animCtrl});

  @override
  Widget build(BuildContext context) {
    final fade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: animCtrl,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );
    return FadeTransition(
      opacity: fade,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Logo mark
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, Color(0xFF1D4ED8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Center(
                    child: Text('✈', style: TextStyle(fontSize: 16)),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Wander',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
            // Avatar
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.surface1,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.person_outline_rounded,
                color: AppColors.textSecondary,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Hero Header
// ─────────────────────────────────────────────────────────────────────────────
class _HeroHeader extends StatelessWidget {
  final AnimationController animCtrl;
  const _HeroHeader({required this.animCtrl});

  @override
  Widget build(BuildContext context) {
    final slide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: animCtrl,
            curve: const Interval(0.1, 0.7, curve: Curves.easeOutCubic),
          ),
        );
    final fade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: animCtrl,
        curve: const Interval(0.1, 0.6, curve: Curves.easeOut),
      ),
    );

    return FadeTransition(
      opacity: fade,
      child: SlideTransition(
        position: slide,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Eyebrow tag
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.secondary.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text(
                      '✦',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.secondary,
                      ),
                    ),
                    SizedBox(width: 6),
                    Text(
                      'AI-powered travel planning',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.secondary,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Title with gradient span
              RichText(
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                    height: 1.15,
                    letterSpacing: -0.8,
                  ),
                  children: [
                    const TextSpan(text: 'Where will\nyou go '),
                    TextSpan(
                      text: 'next?',
                      style: TextStyle(
                        foreground: Paint()
                          ..shader = const LinearGradient(
                            colors: [AppColors.primary, Color(0xFF60A5FA)],
                          ).createShader(Rect.fromLTWH(0, 0, 120, 50)),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Tell us your preferences and we\'ll\ncurate the perfect trip for you.',
                style: TextStyle(
                  fontSize: 15,
                  color: AppColors.textSecondary,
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

// ─────────────────────────────────────────────────────────────────────────────
// Section Divider (form → results transition)
// ─────────────────────────────────────────────────────────────────────────────
class _SectionDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Row(
        children: [
          Expanded(child: Divider(color: AppColors.border.withOpacity(0.5))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.surface1,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    size: 12,
                    color: AppColors.secondary,
                  ),
                  SizedBox(width: 5),
                  Text(
                    'AI Picks',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(child: Divider(color: AppColors.border.withOpacity(0.5))),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// App Entry (for standalone preview)
// ─────────────────────────────────────────────────────────────────────────────
void main() => runApp(const _WanderApp());

class _WanderApp extends StatelessWidget {
  const _WanderApp();
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: const ColorScheme.dark(primary: AppColors.primary),
      ),
      home: const TravelHomePage(),
    );
  }
}
