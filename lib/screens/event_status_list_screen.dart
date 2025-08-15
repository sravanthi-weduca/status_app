import 'package:flutter/material.dart';

class EventStatusListScreen extends StatelessWidget {
  final String eventTitle;
  final List<Map<String, dynamic>> statuses;
  EventStatusListScreen({required this.eventTitle, required this.statuses});

  @override
  Widget build(BuildContext context) {
    if (eventTitle == 'My status') {
      // Don't show a list for 'My status'
      return Scaffold(
        appBar: AppBar(title: Text('My Status')),
        body: Center(child: Text('You can only view your latest status.')),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text('$eventTitle Statuses')),
      body: statuses.isEmpty
          ? Center(child: Text('No statuses yet.'))
          : ListView.builder(
              itemCount: statuses.length,
              itemBuilder: (context, i) {
                final status = statuses[i];
                return ListTile(
                  title: Text(status['text'].toString().isNotEmpty ? status['text'] : 'Image Status'),
                  subtitle: Text('${status['timestamp']}'),
                  onTap: () {
                    // TODO: Implement WhatsAppStatusViewer navigation here
                  },
                );
              },
            ),
    );
  }
}
