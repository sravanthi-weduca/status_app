import 'package:flutter/material.dart';
import 'whatsapp_status_viewer.dart';

class StatusHomeScreen extends StatelessWidget {
  final VoidCallback onStatusTap;
  final Function(String) onEventTap;
  final Function(String) onAddStatusTap;
  final List<Map<String, dynamic>> events;
  final Map<String, List<Map<String, dynamic>>> eventStatuses;
  StatusHomeScreen({required this.onStatusTap, required this.onEventTap, required this.onAddStatusTap, required this.events, required this.eventStatuses});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(children: [
        // Top bar with user info
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(children: [
            CircleAvatar(radius: 28, backgroundImage: AssetImage('assets/earrings.jpg')),
            SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Hi, Malladi', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
              Text('Srinivas Kumar', style: TextStyle(color: Colors.white70)),
            ]),
            Spacer(),
            Icon(Icons.person, size: 28, color: Colors.white),
            SizedBox(width: 16),
            Icon(Icons.notifications, size: 28, color: Colors.white),
          ]),
        ),
        // My status card
        Card(
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          color: Colors.white,
          child: ListTile(
            leading: CircleAvatar(radius: 24, backgroundColor: Colors.pinkAccent, backgroundImage: AssetImage('assets/earrings.jpg')),
            title: Text('My status', style: TextStyle(fontWeight: FontWeight.bold)),
            trailing: GestureDetector(
              onTap: onStatusTap,
              child: CircleAvatar(backgroundColor: Colors.pinkAccent, radius: 16, child: Icon(Icons.add, size: 20, color: Colors.white)),
            ),
            onTap: () {
              final statuses = eventStatuses['My status'] ?? [];
              if (statuses.isNotEmpty) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => WhatsAppStatusViewer(statuses: statuses, initialIndex: statuses.length - 1),
                  ),
                );
              }
            },
          ),
        ),
        // Per-image progress bars for My status (below card)
        if ((eventStatuses['My status']?.isNotEmpty ?? false) && (eventStatuses['My status']![0]['images']?.isNotEmpty ?? false))
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 4),
            child: Row(
              children: List.generate(eventStatuses['My status']![0]['images'].length, (j) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: 1,
                        child: Container(
                          color: Colors.pinkAccent,
                          height: 4,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Event Updates', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ),
        // Event list
        Expanded(
          child: ListView.builder(
              itemCount: events.length,
              itemBuilder: (_, i) {
                final e = events[i];
                final statuses = eventStatuses[e['title']] ?? [];
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  color: Colors.white,
                  child: ListTile(
                    leading: CircleAvatar(radius: 24, backgroundColor: Colors.grey[300], backgroundImage: AssetImage('assets/earrings.jpg')),
                    title: Text(e['title'], style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${statuses.length} Updates', style: TextStyle(color: Colors.pinkAccent, fontWeight: FontWeight.bold)),
                    trailing: GestureDetector(
                      onTap: () => onAddStatusTap(e['title']),
                      child: CircleAvatar(backgroundColor: Colors.pinkAccent, radius: 16, child: Icon(Icons.add, size: 20, color: Colors.white)),
                    ),
                    onTap: () => onEventTap(e['title']),
                  ),
                );
              }),
        ),
      ]),
    );
  }
}

// Import this in main.dart and update usage accordingly.
