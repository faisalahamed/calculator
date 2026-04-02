import 'package:flutter/material.dart';

import '../config.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key, required this.history});

  final List<String> history;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        backgroundColor: Config.keySurface,
        foregroundColor: Config.textPrimary,
        elevation: 0,
      ),
      body: history.isEmpty
          ? Center(
              child: Text(
                'No history yet',
                style: TextStyle(color: Config.textSecondary),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: history.length,
              separatorBuilder: (_, __) => const Divider(height: 12),
              itemBuilder: (context, index) {
                final item = history[index];
                return ListTile(
                  title: Text(
                    item,
                    style: TextStyle(color: Config.textPrimary),
                  ),
                  dense: true,
                );
              },
            ),
    );
  }
}
