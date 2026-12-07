import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_doctor/utils/constants.dart';
import 'dart:typed_data';
import 'dart:async';

class DemoAiVideo extends StatefulWidget {
  final bool isCameraEnabled;
  final bool isMicrophoneEnabled;

  const DemoAiVideo({
    super.key,
    required this.isCameraEnabled,
    required this.isMicrophoneEnabled,
  });

  @override
  State<DemoAiVideo> createState() => _DemoAiVideoState();
}

class _DemoAiVideoState extends State<DemoAiVideo> {
  CameraController? _cameraController;
  bool _isInitialized = false;
  String? _errorMessage;
  Uint8List? _processedImage;
  String? _detectedPose;
  final String _apiUrl = AppConstant.baseAiUrl;
  Timer? _frameTimer;
  bool _isProcessing = false;
  List<CameraDescription>? _cameras;

  @override
  void initState() {
    super.initState();
    debugPrint('🔴 DemoAiVideo initState called');
    _initializeWebRTC();
  }

  @override
  void didUpdateWidget(DemoAiVideo oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.isCameraEnabled != widget.isCameraEnabled) {
      if (!widget.isCameraEnabled) {
        _frameTimer?.cancel();
      } else {
        if (_isInitialized) {
          _startFrameCapture();
        }
      }
    }
  }

  Future<void> _initializeWebRTC() async {
    try {
      debugPrint('Starting camera initialization...');

      // Get available cameras
      _cameras = await availableCameras().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Camera detection timeout');
        },
      );

      debugPrint('Cameras found: ${_cameras?.length}');

      if (_cameras == null || _cameras!.isEmpty) {
        if (mounted) {
          setState(() {
            _errorMessage = 'No cameras found on this device.';
          });
        }
        return;
      }

      // Use front camera
      final frontCamera = _cameras!.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => _cameras!.first,
      );

      debugPrint('Initializing controller for camera: ${frontCamera.name}');

      _cameraController = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _cameraController!.initialize().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Camera initialization timeout');
        },
      );

      debugPrint('Camera initialized successfully');

      if (!mounted) return;

      setState(() {
        _isInitialized = true;
        _errorMessage = null;
      });

      // Start periodic frame capture and API calls
      _startFrameCapture();
    } catch (e) {
      debugPrint('Camera initialization error: $e');
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to initialize camera: ${e.toString()}';
        });
      }
    }
  }

  void _startFrameCapture() {
    // Capture and send frame every 1 second
    _frameTimer = Timer.periodic(const Duration(milliseconds: 30), (
      timer,
    ) async {
      if (!_isInitialized || _cameraController == null || _isProcessing) {
        return;
      }

      try {
        final imageFile = await _cameraController!.takePicture();
        final bytes = await imageFile.readAsBytes();
        await _sendFrameToApi(bytes);
      } catch (e) {
        debugPrint('Frame capture error: $e');
      }
    });
  }

  Future<void> _sendFrameToApi(Uint8List imageBytes) async {
    _isProcessing = true;
    try {
      debugPrint("Calling server");
      // Create multipart request
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$_apiUrl/predict_image'),
      );

      // Add image file
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: 'frame.jpg',
        ),
      );

      // Send request with timeout
      final response = await request.send().timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Request timeout - API server may be unreachable');
        },
      );

      if (response.statusCode == 200) {
        // Get the processed image from response
        final responseBytes = await response.stream.toBytes();
        if (mounted) {
          setState(() {
            _processedImage = responseBytes;
            _detectedPose = 'Pose detected';
          });
        }
      } else {
        debugPrint('API error: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('API call error: $e');
    } finally {
      _isProcessing = false;
    }
  }

  @override
  void dispose() {
    _frameTimer?.cancel();
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    debugPrint(
      '🔴 DemoAiVideo build called - isInitialized: $_isInitialized, hasError: $_errorMessage',
    );

    try {
      if (_errorMessage != null) {
        debugPrint('🔴 Showing error: $_errorMessage');
        return Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.wifi_off_rounded, color: Colors.grey, size: 64),
                const SizedBox(height: 16),
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    "Couldn't start video. Please check your connection and try again.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                ElevatedButton(
                  onPressed: () => _initializeWebRTC(),
                  child: const Text('Try Again'),
                ),
              ],
            ),
          ),
        );
      }

      if (!_isInitialized || _cameraController == null) {
        debugPrint('🔴 Camera not initialized yet, showing loading');
        return Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                const Text('Initializing camera and AI...'),
              ],
            ),
          ),
        );
      }

      debugPrint('🔴 Showing camera feed');
      return SizedBox.expand(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Only show the processed image from server
            _processedImage != null
                ? Image.memory(_processedImage!, fit: BoxFit.cover)
                : Container(
                    color: Colors.black,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
            // Status overlay at top
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    if (_detectedPose != null)
                      Text(
                        'Detected: $_detectedPose',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      )
                    else
                      const Text(
                        'Analyzing pose...',
                        style: TextStyle(color: Colors.white, fontSize: 14),
                        textAlign: TextAlign.center,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      debugPrint('🔴 ERROR in build: $e');
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.wifi_off_rounded, color: Colors.grey, size: 64),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  "Something went wrong. Please try again.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }
}
