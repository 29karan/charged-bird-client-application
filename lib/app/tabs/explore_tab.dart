import 'package:flutter/material.dart';
import 'package:chargedbird/screens/explore_sections.dart';

class ExploreTab extends StatelessWidget {
  const ExploreTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Navigator(
      onGenerateRoute: (settings) {
        return MaterialPageRoute(builder: (_) => const ExploreSectionWidget());
      },
    );
  }
}
