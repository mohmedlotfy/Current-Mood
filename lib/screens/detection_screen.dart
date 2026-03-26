import 'package:flutter/material.dart';
import 'package:mood_app/widgets/background_widget.dart';
import 'package:mood_app/screens/recommendations_screen.dart';
import 'dart:math';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

class DetectionScreen extends StatefulWidget {
  final String userName;
  const DetectionScreen({Key? key, required this.userName}) : super(key: key);

  @override
  State<DetectionScreen> createState() => _DetectionScreenState();
}

class _DetectionScreenState extends State<DetectionScreen> {
  File? _pickedFile;
  String? _pickedFileName;
  String? predictedEmotion;
  bool isLoading = false;
  bool isImage = false;
  
  final ImagePicker _picker = ImagePicker();
  int _emotionIndex = 0;
  final List<String> _emotions = ['Happy', 'Sad', 'Neutral', 'Angry'];

  // 1. Pick Image from Gallery or Camera
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image != null) {
        setState(() {
          _pickedFile = File(image.path);
          _pickedFileName = image.name;
          isImage = true;
          predictedEmotion = null; 
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  // 2. Pick Video from Gallery or Camera
  Future<void> _pickVideo(ImageSource source) async {
    try {
      final XFile? video = await _picker.pickVideo(source: source);
      if (video != null) {
        setState(() {
          _pickedFile = File(video.path);
          _pickedFileName = video.name;
          isImage = false;
          predictedEmotion = null;
        });
      }
    } catch (e) {
      debugPrint('Error picking video: $e');
    }
  }

  // 3. Pick Audio/Record from Storage
  Future<void> _pickAudio() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
      );
      if (result != null) {
        setState(() {
          _pickedFile = File(result.files.single.path!);
          _pickedFileName = result.files.single.name;
          isImage = false;
          predictedEmotion = null;
        });
      }
    } catch (e) {
      debugPrint('Error picking audio: $e');
    }
  }

  Future<void> _predictEmotion() async {
    if (_pickedFile == null) return;
    setState(() => isLoading = true);

    // This is where you will later call your MODEL (API or Local)
    // Example: var result = await myAIModel.analyze(_pickedFile!.path);
    
    await Future.delayed(const Duration(seconds: 1)); // Mock processing

    final nextEmotion = _emotions[_emotionIndex];
    _emotionIndex = (_emotionIndex + 1) % _emotions.length;

    if (!mounted) return;
    setState(() {
      predictedEmotion = nextEmotion;
      isLoading = false;
    });

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RecommendationsScreen(
          userName: widget.userName,
          emotion: nextEmotion,
        ),
      ),
    );
  }

  Widget _buildButton(String text, IconData icon, VoidCallback onPressed) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Text(text, style: const TextStyle(fontSize: 12)),
      style: ElevatedButton.styleFrom(
        backgroundColor: ThemeColors.accentColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BackgroundWidget(
        emotion: predictedEmotion ?? 'happy',
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Text(
                  'Welcome, ${widget.userName}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: ThemeColors.redColor,
                  ),
                ),
                const SizedBox(height: 25),
                // Preview Box
                Container(
                  width: double.infinity,
                  height: 220,
                  decoration: BoxDecoration(
                    border: Border.all(color: ThemeColors.accentColor, width: 2),
                    borderRadius: BorderRadius.circular(12),
                    color: _pickedFile != null ? ThemeColors.cardColor : Colors.white,
                  ),
                  child: Center(
                    child: _pickedFile != null
                        ? (isImage 
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.file(_pickedFile!, fit: BoxFit.cover, width: double.infinity, height: double.infinity),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.insert_drive_file, color: ThemeColors.redColor, size: 50),
                                  const SizedBox(height: 10),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    child: Text(
                                      _pickedFileName ?? 'File Selected',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ))
                        : const Text(
                            'No Item Selected.',
                            style: TextStyle(color: Colors.grey, fontSize: 16),
                          ),
                  ),
                ),
                const SizedBox(height: 20),
                // Input Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildButton('Upload Picture', Icons.photo_library, () => _pickImage(ImageSource.gallery)),
                    _buildButton('Take Picture', Icons.camera_alt, () => _pickImage(ImageSource.camera)),
                  ],
                ),
                const SizedBox(height: 10),
                Center(child: _buildButton('Upload Record', Icons.audiotrack, _pickAudio)),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildButton('Upload Video', Icons.video_library, () => _pickVideo(ImageSource.gallery)),
                    _buildButton('Take Video', Icons.videocam, () => _pickVideo(ImageSource.camera)),
                  ],
                ),
                const SizedBox(height: 30),
                // Predict Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _pickedFile != null && !isLoading ? _predictEmotion : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ThemeColors.redColor,
                      disabledBackgroundColor: Colors.grey[300],
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Text(
                            'Predict Emotion',
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
                if (_pickedFile == null)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text('Please select a file first', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
