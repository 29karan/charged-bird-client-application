// notifications_page.dart
// Grouped, animated notification feed with swipe-to-dismiss,
// read/unread states, and category filters.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Models
// ─────────────────────────────────────────────────────────────────────────────
enum NotifType {
  tripAlert,
  priceDropAlert,
  reminder,
  newItinerary,
  bookingUpdate,
  trendingPick,
  systemMessage,
}

class AppNotification {
  final String id;
  final NotifType type;
  final String title;
  final String body;
  final DateTime timestamp;
  final bool isRead;
  final String? actionLabel;
  final String? imageEmoji;
  final Color accentColor;

  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.timestamp,
    this.isRead = false,
    this.actionLabel,
    this.imageEmoji,
    required this.accentColor,
  });

  AppNotification copyWith({bool? isRead}) => AppNotification(
    id: id,
    type: type,
    title: title,
    body: body,
    timestamp: timestamp,
    isRead: isRead ?? this.isRead,
    actionLabel: actionLabel,
    imageEmoji: imageEmoji,
    accentColor: accentColor,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Mock Data
// ─────────────────────────────────────────────────────────────────────────────
List<AppNotification> _buildMockNotifs() {
  final now = DateTime.now();
  return [
    AppNotification(
      id: 'n1',
      type: NotifType.priceDropAlert,
      title: 'Price drop on Spiti Circuit',
      body:
          'The 8-day Spiti Valley Circuit just dropped to ₹15,200 — save ₹2,800 vs. last week.',
      timestamp: now.subtract(const Duration(minutes: 8)),
      actionLabel: 'View Deal',
      imageEmoji: '🏔️',
      accentColor: AppColors.success,
    ),
    AppNotification(
      id: 'n2',
      type: NotifType.bookingUpdate,
      title: 'Booking confirmed',
      body:
          'Your Andaman Dive Trail booking for Apr 12–17 is confirmed. Check your email for vouchers.',
      timestamp: now.subtract(const Duration(hours: 1)),
      isRead: false,
      actionLabel: 'View Booking',
      imageEmoji: '✅',
      accentColor: AppColors.primary,
    ),
    AppNotification(
      id: 'n3',
      type: NotifType.trendingPick,
      title: '🔥 Jaisalmer is trending',
      body:
          '742 travellers booked Thar Desert Safari this week. Slots are filling fast!',
      timestamp: now.subtract(const Duration(hours: 3)),
      isRead: false,
      actionLabel: 'Explore',
      imageEmoji: '🏜️',
      accentColor: const Color(0xFFF59E0B),
    ),
    AppNotification(
      id: 'n4',
      type: NotifType.reminder,
      title: 'Your trip is in 3 days!',
      body:
          'Backwater Houseboat trip starts Mar 31. Don\'t forget to pack light clothes and insect repellent.',
      timestamp: now.subtract(const Duration(hours: 5)),
      isRead: true,
      imageEmoji: '🛶',
      accentColor: const Color(0xFF059669),
    ),
    AppNotification(
      id: 'n5',
      type: NotifType.newItinerary,
      title: 'New itinerary added',
      body:
          'Coorg Monsoon Trek — a 3-day waterfall-hopping trail added based on your preferences.',
      timestamp: now.subtract(const Duration(hours: 10)),
      isRead: true,
      actionLabel: 'Check it out',
      imageEmoji: '☕',
      accentColor: const Color(0xFF84CC16),
    ),
    AppNotification(
      id: 'n6',
      type: NotifType.tripAlert,
      title: 'Weather alert for Manali',
      body:
          'Heavy snowfall forecast for Mar 30–Apr 2. Roads may be affected. Check conditions before travel.',
      timestamp: now.subtract(const Duration(days: 1)),
      isRead: false,
      imageEmoji: '⛄',
      accentColor: AppColors.error,
    ),
    AppNotification(
      id: 'n7',
      type: NotifType.priceDropAlert,
      title: 'Limited early bird offer',
      body:
          'Book any trip before April 5 and get 10% off with code WANDEREARLY.',
      timestamp: now.subtract(const Duration(days: 1, hours: 4)),
      isRead: true,
      actionLabel: 'Apply Offer',
      imageEmoji: '🎁',
      accentColor: AppColors.secondary,
    ),
    AppNotification(
      id: 'n8',
      type: NotifType.systemMessage,
      title: 'Your preferences updated',
      body:
          'We\'ve refreshed your recommendations based on your recent searches and saved trips.',
      timestamp: now.subtract(const Duration(days: 2)),
      isRead: true,
      imageEmoji: '⚡',
      accentColor: AppColors.textHint,
    ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────────
// Notification Page
// ─────────────────────────────────────────────────────────────────────────────
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage>
    with TickerProviderStateMixin {
  late final AnimationController _entranceCtrl;
  late List<AppNotification> _notifs;
  String _filter = 'All';
  static const _filters = ['All', 'Unread', 'Alerts', 'Bookings', 'Offers'];

  // Track dismissed items for animation
  final Set<String> _removing = {};

  @override
  void initState() {
    super.initState();
    _notifs = _buildMockNotifs();
    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    super.dispose();
  }

  List<AppNotification> get _filtered {
    if (_filter == 'All') return _notifs;
    if (_filter == 'Unread') return _notifs.where((n) => !n.isRead).toList();
    if (_filter == 'Alerts')
      return _notifs
          .where(
            (n) =>
                n.type == NotifType.tripAlert ||
                n.type == NotifType.priceDropAlert,
          )
          .toList();
    if (_filter == 'Bookings')
      return _notifs
          .where(
            (n) =>
                n.type == NotifType.bookingUpdate ||
                n.type == NotifType.reminder,
          )
          .toList();
    if (_filter == 'Offers')
      return _notifs
          .where(
            (n) =>
                n.type == NotifType.trendingPick ||
                n.type == NotifType.newItinerary,
          )
          .toList();
    return _notifs;
  }

  int get _unreadCount => _notifs.where((n) => !n.isRead).length;

  void _markAllRead() {
    HapticFeedback.selectionClick();
    setState(() {
      _notifs = _notifs.map((n) => n.copyWith(isRead: true)).toList();
    });
  }

  void _markRead(String id) {
    setState(() {
      _notifs = _notifs
          .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
          .toList();
    });
  }

  void _dismiss(String id) {
    HapticFeedback.mediumImpact();
    setState(() => _notifs.removeWhere((n) => n.id == id));
  }

  // Group by time
  Map<String, List<AppNotification>> _groupByTime(
    List<AppNotification> notifs,
  ) {
    final now = DateTime.now();
    final result = <String, List<AppNotification>>{};
    for (final n in notifs) {
      final diff = now.difference(n.timestamp);
      final key = diff.inHours < 1
          ? 'Just Now'
          : diff.inHours < 24
          ? 'Today'
          : diff.inDays == 1
          ? 'Yesterday'
          : 'Earlier';
      result.putIfAbsent(key, () => []).add(n);
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final grouped = _groupByTime(_filtered);
    final groupOrder = ['Just Now', 'Today', 'Yesterday', 'Earlier'];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: FadeTransition(
          opacity: CurvedAnimation(
            parent: _entranceCtrl,
            curve: Curves.easeOut,
          ),
          child: Column(
            children: [
              // ── Header ──────────────────────────────────────────────────
              _NotifHeader(
                unreadCount: _unreadCount,
                onMarkAll: _unreadCount > 0 ? _markAllRead : null,
              ),

              // ── Filter Pills ─────────────────────────────────────────────
              _FilterRow(
                filters: _filters,
                active: _filter,
                onSelect: (f) => setState(() => _filter = f),
                unreadCount: _unreadCount,
              ),
              const SizedBox(height: 8),

              // ── Notification List ────────────────────────────────────────
              Expanded(
                child: _filtered.isEmpty
                    ? _EmptyState()
                    : ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _buildItems(grouped, groupOrder).length,
                        itemBuilder: (ctx, i) {
                          final item = _buildItems(grouped, groupOrder)[i];
                          if (item is String) {
                            return _GroupHeader(label: item);
                          }
                          final notif = item as AppNotification;
                          return _DismissibleNotifTile(
                            key: ValueKey(notif.id),
                            notif: notif,
                            onTap: () => _markRead(notif.id),
                            onDismiss: () => _dismiss(notif.id),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<dynamic> _buildItems(
    Map<String, List<AppNotification>> grouped,
    List<String> order,
  ) {
    final items = <dynamic>[];
    for (final group in order) {
      if (grouped.containsKey(group)) {
        items.add(group);
        items.addAll(grouped[group]!);
      }
    }
    return items;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Header
// ─────────────────────────────────────────────────────────────────────────────
class _NotifHeader extends StatelessWidget {
  final int unreadCount;
  final VoidCallback? onMarkAll;

  const _NotifHeader({required this.unreadCount, this.onMarkAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 12),
      child: Row(
        children: [
          // Back
          GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.surface1,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: AppColors.textSecondary,
                size: 15,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Notifications',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.4,
                  ),
                ),
                if (unreadCount > 0)
                  Text(
                    '$unreadCount unread',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          // Mark all read
          if (onMarkAll != null)
            TextButton(
              onPressed: onMarkAll,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              child: const Text(
                'Mark all read',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Filter Row
// ─────────────────────────────────────────────────────────────────────────────
class _FilterRow extends StatelessWidget {
  final List<String> filters;
  final String active;
  final ValueChanged<String> onSelect;
  final int unreadCount;

  const _FilterRow({
    required this.filters,
    required this.active,
    required this.onSelect,
    required this.unreadCount,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        physics: const BouncingScrollPhysics(),
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final f = filters[i];
          final sel = f == active;
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              onSelect(f);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: sel ? AppColors.primary : AppColors.surface1,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: sel ? Colors.transparent : AppColors.border,
                ),
                boxShadow: sel
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.35),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : [],
              ),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      f,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: sel ? Colors.white : AppColors.textSecondary,
                      ),
                    ),
                    // Unread badge on "All" / "Unread"
                    if ((f == 'All' || f == 'Unread') && unreadCount > 0) ...[
                      const SizedBox(width: 5),
                      Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: sel
                              ? Colors.white.withOpacity(0.25)
                              : AppColors.error,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '$unreadCount',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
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
// Group Header
// ─────────────────────────────────────────────────────────────────────────────
class _GroupHeader extends StatelessWidget {
  final String label;
  const _GroupHeader({required this.label});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
    child: Text(
      label,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: AppColors.textSecondary,
        letterSpacing: 0.8,
      ),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Dismissible Notification Tile
// ─────────────────────────────────────────────────────────────────────────────
class _DismissibleNotifTile extends StatefulWidget {
  final AppNotification notif;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  const _DismissibleNotifTile({
    super.key,
    required this.notif,
    required this.onTap,
    required this.onDismiss,
  });

  @override
  State<_DismissibleNotifTile> createState() => _DismissibleNotifTileState();
}

class _DismissibleNotifTileState extends State<_DismissibleNotifTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceCtrl;

  @override
  void initState() {
    super.initState();
    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..forward();
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut),
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0.08, 0), end: Offset.zero)
            .animate(
              CurvedAnimation(
                parent: _entranceCtrl,
                curve: Curves.easeOutCubic,
              ),
            ),
        child: Dismissible(
          key: ValueKey(widget.notif.id),
          direction: DismissDirection.endToStart,
          onDismissed: (_) => widget.onDismiss(),
          background: _DismissBackground(),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _NotifTile(notif: widget.notif, onTap: widget.onTap),
          ),
        ),
      ),
    );
  }
}

class _DismissBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.15),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.error.withOpacity(0.3)),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 22),
          SizedBox(height: 3),
          Text(
            'Remove',
            style: TextStyle(
              fontSize: 10,
              color: AppColors.error,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Notification Tile
// ─────────────────────────────────────────────────────────────────────────────
class _NotifTile extends StatelessWidget {
  final AppNotification notif;
  final VoidCallback onTap;

  const _NotifTile({required this.notif, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final n = notif;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: n.isRead ? AppColors.surface1 : AppColors.surface1,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: n.isRead
                ? AppColors.border
                : n.accentColor.withOpacity(0.35),
            width: n.isRead ? 1 : 1.5,
          ),
          boxShadow: n.isRead
              ? []
              : [
                  BoxShadow(
                    color: n.accentColor.withOpacity(0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon badge
            Stack(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: n.accentColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(
                      n.imageEmoji ?? '🔔',
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                ),
                // Unread dot
                if (!n.isRead)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: n.accentColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.surface1, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          n.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: n.isRead
                                ? FontWeight.w500
                                : FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _relTime(n.timestamp),
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textHint,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    n.body,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  // Action button
                  if (n.actionLabel != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: n.accentColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: n.accentColor.withOpacity(0.25),
                        ),
                      ),
                      child: Text(
                        n.actionLabel!,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: n.accentColor,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _relTime(DateTime t) {
    final diff = DateTime.now().difference(t);
    if (diff.inMinutes < 1) return 'now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    if (diff.inDays == 1) return 'Yesterday';
    return '${diff.inDays}d ago';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Empty State
// ─────────────────────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.surface1,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text('🔔', style: TextStyle(fontSize: 36)),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'All caught up!',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'No notifications here.',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
