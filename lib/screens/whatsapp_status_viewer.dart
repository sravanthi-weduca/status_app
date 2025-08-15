import 'dart:typed_data';
import 'package:flutter/material.dart';

class WhatsAppStatusViewer extends StatefulWidget {
  final List<Map<String, dynamic>> statuses;
  final int initialIndex;
  WhatsAppStatusViewer({required this.statuses, this.initialIndex = 0});

  @override
  _WhatsAppStatusViewerState createState() => _WhatsAppStatusViewerState();
}

class _WhatsAppStatusViewerState extends State<WhatsAppStatusViewer> with TickerProviderStateMixin {
  late PageController _statusPageController;
  late int _currentStatusIndex;
  late int _currentImageIndex;
  late AnimationController _progressController;

  List<Uint8List> get _currentImages => List<Uint8List>.from(widget.statuses[_currentStatusIndex]['images'] ?? []);

  @override
  void initState() {
    super.initState();
    _currentStatusIndex = widget.initialIndex;
    _currentImageIndex = 0;
    _statusPageController = PageController(initialPage: _currentStatusIndex);
    _startProgress();
  }

  void _startProgress() {
    _progressController = AnimationController(vsync: this, duration: Duration(seconds: 4));
    _progressController.addListener(() => setState(() {}));
    _progressController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _nextImageOrStatus();
      }
    });
    _progressController.forward(from: 0);
  }

  void _nextImageOrStatus() {
    final images = _currentImages;
    if (_currentImageIndex < images.length - 1) {
      setState(() {
        _currentImageIndex++;
        _progressController.dispose();
        _startProgress();
      });
    } else {
      _nextStatus();
    }
  }

  void _prevImageOrStatus() {
    if (_currentImageIndex > 0) {
      setState(() {
        _currentImageIndex--;
        _progressController.dispose();
        _startProgress();
      });
    } else {
      _prevStatus();
    }
  }

  void _nextStatus() {
    if (_currentStatusIndex < widget.statuses.length - 1) {
      setState(() {
        _currentStatusIndex++;
        _currentImageIndex = 0;
        _statusPageController.jumpToPage(_currentStatusIndex);
        _progressController.dispose();
        _startProgress();
      });
    } else {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  void _prevStatus() {
    if (_currentStatusIndex > 0) {
      setState(() {
        _currentStatusIndex--;
        _currentImageIndex = 0;
        _statusPageController.jumpToPage(_currentStatusIndex);
        _progressController.dispose();
        _startProgress();
      });
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    _statusPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = widget.statuses[_currentStatusIndex];
    final images = _currentImages;
    final text = status['text'] as String? ?? '';
    return Scaffold(
      backgroundColor: Color(0xFF3B295A),
      body: SafeArea(
        child: Stack(
          children: [
            if (images.isNotEmpty)
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.memory(images[_currentImageIndex], fit: BoxFit.cover, width: double.infinity, height: double.infinity),
                ),
              ),
            // Top bar with user info
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Row(
                  children: [
                    CircleAvatar(radius: 22, backgroundImage: AssetImage('assets/earrings.jpg')),
                    SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Hi, Malladi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                        Text('Srinivas Kumar', style: TextStyle(color: Colors.white70)),
                      ],
                    ),
                    Spacer(),
                    Icon(Icons.person, size: 24, color: Colors.white),
                    SizedBox(width: 12),
                    Icon(Icons.notifications, size: 24, color: Colors.white),
                  ],
                ),
              ),
            ),
            // Per-image progress bars (below image)
            if (images.isNotEmpty)
              Positioned(
                bottom: 140,
                left: 24,
                right: 24,
                child: Row(
                  children: List.generate(images.length, (j) {
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: j < _currentImageIndex
                                ? Colors.white
                                : j == _currentImageIndex
                                    ? Colors.white.withOpacity(0.8)
                                    : Colors.white30,
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: j == _currentImageIndex ? _progressController.value : 1,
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
            // Status message overlay
            if (text.isNotEmpty)
              Positioned(
                bottom: 32,
                left: 24,
                right: 24,
                child: Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Sunku Pranitha', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      SizedBox(height: 8),
                      Text(text, style: TextStyle(color: Colors.white, fontSize: 18)),
                    ],
                  ),
                ),
              ),
            // Back button
            Positioned(
              top: 24,
              left: 8,
              child: IconButton(
                icon: Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            // Tap/swipe navigation
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (details) {
                final width = MediaQuery.of(context).size.width;
                if (details.globalPosition.dx < width / 3) {
                  _prevImageOrStatus();
                } else if (details.globalPosition.dx > 2 * width / 3) {
                  _nextImageOrStatus();
                } else {
                  if (_progressController.isAnimating) {
                    _progressController.stop();
                  } else {
                    _progressController.forward();
                  }
                }
              },
              child: Container(color: Colors.transparent),
            ),
          ],
        ),
      ),
    );
  }
}
