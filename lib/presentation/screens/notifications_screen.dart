import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> mockNotifications = [
      {'title': 'Points Expiring!', 'desc': 'Your Starbucks stars expire in 3 days.', 'type': 'alert', 'time': '2h ago'},
      {'title': 'Double Reward', 'desc': 'Get 2x points at Shell today only!', 'type': 'offer', 'time': '5h ago'},
      {'title': 'Security Alert', 'desc': 'Successful sync with Cloud.', 'type': 'info', 'time': 'Yesterday'},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: mockNotifications.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final n = mockNotifications[index];
          final color = n['type'] == 'alert' ? Colors.red : (n['type'] == 'offer' ? Colors.orange : Colors.blue);
          
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(n['type'] == 'alert' ? Icons.error_outline : Icons.notifications_none, color: color, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(n['title']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(n['desc']!, style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
                      const SizedBox(height: 4),
                      Text(n['time']!, style: TextStyle(color: Colors.grey.shade400, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: (150 * index).ms).slideX(begin: 0.05, end: 0);
        },
      ),
    );
  }
}
