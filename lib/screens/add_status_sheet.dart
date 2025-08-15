import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AddStatusSheet extends StatefulWidget {
  final Function(List<XFile>) onImagesPicked;
  final Function(String) onTextChanged;
  final VoidCallback onSave;
  final List<XFile> pickedImages;

  AddStatusSheet({required this.onImagesPicked, required this.onTextChanged, required this.onSave, required this.pickedImages});

  @override
  _AddStatusSheetState createState() => _AddStatusSheetState();
}

class _AddStatusSheetState extends State<AddStatusSheet> {
  final ImagePicker _picker = ImagePicker();
  final _textController = TextEditingController();
  late List<XFile> _localPickedImages;
  bool _loadingSuggestion = false;
  bool _loadingImage = false;

  @override
  void initState() {
    super.initState();
    _localPickedImages = List<XFile>.from(widget.pickedImages);
  }

  Future<void> _pickImages() async {
    final List<XFile>? files = await _picker.pickMultiImage();
    if (files != null && files.isNotEmpty) {
      setState(() {
        _localPickedImages = files;
      });
    }
  }

  Future<void> _fetchOpenAISuggestion() async {
    setState(() => _loadingSuggestion = true);
    try {
      final apiKey = 'YOUR_OPENAI_API_KEY'; // <-- Replace with your OpenAI API key
      final response = await http.post(
        Uri.parse('https://api.openai.com/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {'role': 'system', 'content': 'You are a creative assistant for event status updates.'},
            {'role': 'user', 'content': 'Suggest a short, cheerful status message for a marriage or birthday event.'}
          ],
          'max_tokens': 30,
        }),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final suggestion = data['choices'][0]['message']['content'].trim();
        _textController.text = suggestion;
        widget.onTextChanged(suggestion);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to fetch suggestion')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _loadingSuggestion = false);
    }
  }

  Future<void> _generateOpenAIImage() async {
    setState(() => _loadingImage = true);
    try {
      final apiKey = 'YOUR_OPENAI_API_KEY'; // <-- Replace with your OpenAI API key
      final prompt = _textController.text.isNotEmpty
          ? _textController.text
          : 'A cheerful marriage or birthday celebration, vibrant, festive, digital art';
      final response = await http.post(
        Uri.parse('https://api.openai.com/v1/images/generations'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'dall-e-3',
          'prompt': prompt,
          'n': 1,
          'size': '512x512',
        }),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final imageUrl = data['data'][0]['url'];
        // Download the image and add to picked images
        final imgResp = await http.get(Uri.parse(imageUrl));
        if (imgResp.statusCode == 200) {
          final bytes = imgResp.bodyBytes;
          // Save to a temporary file (for mobile), or use XFile.fromData for web
          XFile xfile;
          if (kIsWeb) {
            xfile = XFile.fromData(bytes, name: 'openai_image.png');
          } else {
            final tempDir = Directory.systemTemp;
            final file = await File('${tempDir.path}/openai_image_${DateTime.now().millisecondsSinceEpoch}.png').writeAsBytes(bytes);
            xfile = XFile(file.path);
          }
          setState(() {
            _localPickedImages.add(xfile);
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to download generated image')));
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to generate image')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _loadingImage = false);
    }
  }

  void _onSave() {
    widget.onImagesPicked(_localPickedImages);
    widget.onSave();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Add Status', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.pinkAccent)),
                Spacer(),
                IconButton(icon: Icon(Icons.close, color: Colors.grey[700]), onPressed: () => Navigator.pop(context)),
              ],
            ),
            SizedBox(height: 16),
            Text('Upload Status Image', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            GestureDetector(
              onTap: _pickImages,
              child: DottedBorder(
                color: Colors.grey,
                strokeWidth: 1,
                borderType: BorderType.RRect,
                radius: Radius.circular(12),
                child: Container(
                  height: 120,
                  alignment: Alignment.center,
                  child: _localPickedImages.isNotEmpty
                      ? SizedBox(
                          height: 100,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _localPickedImages.length,
                            separatorBuilder: (_, __) => SizedBox(width: 8),
                            itemBuilder: (_, i) => FutureBuilder<Uint8List>(
                              future: _localPickedImages[i].readAsBytes(),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
                                  return ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.memory(snapshot.data!, height: 100, width: 100, fit: BoxFit.cover),
                                  );
                                } else {
                                  return Container(
                                    height: 100,
                                    width: 100,
                                    color: Colors.grey[200],
                                    child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                  );
                                }
                              },
                            ),
                          ),
                        )
                      : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(Icons.upload_file, color: Colors.grey, size: 32),
                          SizedBox(height: 8),
                          Text('Upload Status Image', style: TextStyle(color: Colors.grey)),
                        ]),
                ),
              ),
            ),
            SizedBox(height: 16),
            Text('Status Message', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      hintText: 'Add status message',
                    ),
                    maxLines: 3,
                    onChanged: widget.onTextChanged,
                  ),
                ),
                SizedBox(width: 8),
                _loadingSuggestion
                    ? Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)),
                      )
                    : IconButton(
                        icon: Icon(Icons.lightbulb, color: Colors.pinkAccent),
                        tooltip: 'Suggest',
                        onPressed: _fetchOpenAISuggestion,
                      ),
              ],
            ),
            SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (_localPickedImages.isNotEmpty) ? _onSave : null,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('Save Status', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pinkAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
