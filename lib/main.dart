import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:image/image.dart' as img;
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/event.dart';
import 'package:path_provider/path_provider.dart';
import 'screens/status_home_screen.dart';
import 'screens/add_status_sheet.dart';
import 'screens/whatsapp_status_viewer.dart';
import 'screens/event_status_list_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(EventAdapter());
  await Hive.openBox<Event>('events');
  runApp(StatusApp());
}

class StatusApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Status Flow',
      theme: ThemeData(
        primarySwatch: Colors.pink,
        scaffoldBackgroundColor: Colors.purple[50],
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          selectedItemColor: Colors.pinkAccent,
          unselectedItemColor: Colors.grey,
        ),
        floatingActionButtonTheme:
            FloatingActionButtonThemeData(backgroundColor: Colors.pinkAccent),
      ),
      home: StatusHomePage(),
    );
  }
}

class StatusHomePage extends StatefulWidget {
  @override
  _StatusHomePageState createState() => _StatusHomePageState();
}

class _StatusHomePageState extends State<StatusHomePage> {
  int _currentIndex = 0;
  final _pageController = PageController();
  List<XFile> _pickedImages = [];
  String? _statusText;
  Map<String, List<Map<String, dynamic>>> eventStatuses = {};

  final List<Map<String, dynamic>> events = [
    {'title': 'Kumar Weds Neha', 'updates': 16},
    {'title': 'Harshith Birthday', 'updates': 13},
    {'title': 'Marriage Anniversary', 'updates': 12},
    {'title': 'Swapna Birthday', 'updates': 6},
    {'title': 'Marriage Anniversary', 'updates': 21},
  ];

  void _addStatusForEvent(String eventTitle) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => AddStatusSheet(
        onImagesPicked: (files) => setState(() => _pickedImages = files),
        pickedImages: _pickedImages,
        onTextChanged: (text) => _statusText = text,
        onSave: () async {
          if (_pickedImages.isEmpty) return;
          if (eventTitle == 'My status' && (eventStatuses[eventTitle]?.isNotEmpty ?? false)) {
            // Prompt user for update or create new
            final action = await showDialog<String>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text('Update Status'),
                content: Text('Do you want to update your existing status (add images) or create a new status (replace)?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, 'update'),
                    child: Text('Update Existing'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, 'create'),
                    child: Text('Create New'),
                  ),
                ],
              ),
            );
            await _uploadStatus(_pickedImages, _statusText, eventTitle, action: action);
          } else {
            await _uploadStatus(_pickedImages, _statusText, eventTitle);
          }
          Navigator.pop(context);
        },
      ),
    );
  }

  Future<List<XFile>> _addTextToImages(List<XFile> images, String? text) async {
    if (kIsWeb || text == null || text.isEmpty) return images;
    List<XFile> processed = [];
    for (final xfile in images) {
      final bytes = await xfile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);
      if (image != null) {
        img.drawString(image, text, font: img.arial24, x: 10, y: image.height - 40, color: img.ColorRgb8(255, 255, 255));
        processed.add(xfile); // On web, just use the original XFile
      } else {
        processed.add(xfile);
      }
    }
    return processed;
  }

  Future<void> _uploadStatus(List<XFile> images, String? text, String eventTitle, {String? action}) async {
    List<Uint8List> imageBytes = [];
    for (final xfile in images) {
      final bytes = await xfile.readAsBytes();
      imageBytes.add(bytes);
    }
    if (eventTitle == 'My status') {
      if (action == 'update' && (eventStatuses[eventTitle]?.isNotEmpty ?? false)) {
        // Append images to existing status
        eventStatuses[eventTitle]![0]['images'].addAll(imageBytes);
        if (text != null && text.isNotEmpty) {
          eventStatuses[eventTitle]![0]['text'] = text;
        }
        eventStatuses[eventTitle]![0]['timestamp'] = DateTime.now();
      } else {
        // Create new status (replace)
        eventStatuses[eventTitle] = [
          {
            'images': imageBytes,
            'text': text ?? '',
            'timestamp': DateTime.now(),
          }
        ];
      }
    } else {
      eventStatuses.putIfAbsent(eventTitle, () => []);
      eventStatuses[eventTitle]!.add({
        'images': imageBytes,
        'text': text ?? '',
        'timestamp': DateTime.now(),
      });
    }
    setState(() {
      _pickedImages = [];
      _statusText = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Status uploaded for $eventTitle')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(controller: _pageController, physics: NeverScrollableScrollPhysics(), children: [
        StatusHomeScreen(
          onStatusTap: () => _addStatusForEvent('My status'),
          onEventTap: (eventTitle) {
            final statuses = eventStatuses[eventTitle] ?? [];
            if (statuses.isNotEmpty) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EventStatusListScreen(eventTitle: eventTitle, statuses: statuses),
                ),
              );
            }
          },
          onAddStatusTap: (eventTitle) => _addStatusForEvent(eventTitle),
          events: events,
          eventStatuses: eventStatuses,
        ),
        Center(child: Text('My Home')),
        Center(child: Text('Vendors')),
        Center(child: Text('Contacts')),
      ]),
      floatingActionButton: FloatingActionButton(onPressed: () => _addStatusForEvent('My status'), child: Icon(Icons.add)),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.circle), label: 'Status'),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'My Home'),
          BottomNavigationBarItem(icon: Icon(Icons.store), label: 'Vendors'),
          BottomNavigationBarItem(icon: Icon(Icons.contacts), label: 'Contacts'),
        ],
        onTap: (i) {
          setState(() {
            _currentIndex = i;
            _pageController.jumpToPage(i);
          });
        },
      ),
    );
  }
}
