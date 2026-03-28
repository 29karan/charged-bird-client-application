import 'package:flutter/material.dart';
import 'package:chargedbird/screens/notification_screen.dart';

class NotificationTab extends StatelessWidget {
  const NotificationTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Navigator(
      onGenerateRoute: (settings) {
        return MaterialPageRoute(builder: (_) => const NotificationsPage());
      },
    );
  }
}
