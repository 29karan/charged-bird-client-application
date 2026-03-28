import 'package:flutter/material.dart';

class CreateTab extends StatelessWidget {
  const CreateTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Navigator(
      onGenerateRoute: (settings) {
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Create')),
            body: const Center(child: Text('Create Tab Content')),
          ),
        );
      },
    );
  }
}
