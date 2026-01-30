import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:gallery_saver_plus/gallery_saver.dart';

List<CameraDescription> cameras = [];

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  cameras = await availableCameras();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Camera App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const CameraScreen(),
    );
  }
}

// Filter model
class FilterOption {
  final String name;
  final ColorFilter? filter;

  const FilterOption({required this.name, this.filter});
}

// Predefined filters
final List<FilterOption> filters = [
  const FilterOption(name: 'None', filter: null),
  FilterOption(
    name: 'Grayscale',
    filter: ColorFilter.matrix(<double>[
      0.2126,
      0.7152,
      0.0722,
      0,
      0,
      0.2126,
      0.7152,
      0.0722,
      0,
      0,
      0.2126,
      0.7152,
      0.0722,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ]),
  ),
  FilterOption(
    name: 'Sepia',
    filter: ColorFilter.matrix(<double>[
      0.393,
      0.769,
      0.189,
      0,
      0,
      0.349,
      0.686,
      0.168,
      0,
      0,
      0.272,
      0.534,
      0.131,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ]),
  ),
  FilterOption(
    name: 'Vintage',
    filter: ColorFilter.matrix(<double>[
      0.9,
      0.5,
      0.1,
      0,
      0,
      0.3,
      0.8,
      0.1,
      0,
      0,
      0.2,
      0.3,
      0.5,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ]),
  ),
  FilterOption(
    name: 'Cold',
    filter: ColorFilter.matrix(<double>[
      1,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      0,
      0,
      1.2,
      0,
      20,
      0,
      0,
      0,
      1,
      0,
    ]),
  ),
  FilterOption(
    name: 'Warm',
    filter: ColorFilter.matrix(<double>[
      1.2,
      0,
      0,
      0,
      20,
      0,
      1,
      0,
      0,
      0,
      0,
      0,
      0.9,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ]),
  ),
];

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? controller;
  bool _isCameraInitialized = false;
  int selectedCameraIndex = 0;
  int selectedFilterIndex = 0;

  @override
  void initState() {
    super.initState();
    if (cameras.isNotEmpty) {
      onNewCameraSelected(cameras[selectedCameraIndex]);
    }
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  void onNewCameraSelected(CameraDescription cameraDescription) async {
    if (controller != null) {
      await controller!.dispose();
    }
    controller = CameraController(
      cameraDescription,
      ResolutionPreset.high,
      enableAudio: false,
    );
    try {
      await controller!.initialize();
      if (!mounted) return;
      setState(() {
        _isCameraInitialized = true;
      });
    } on CameraException catch (e) {
      debugPrint('Error initializing camera: $e');
    }
  }

  void switchCamera() {
    if (cameras.length < 2) return;
    selectedCameraIndex = (selectedCameraIndex + 1) % cameras.length;
    onNewCameraSelected(cameras[selectedCameraIndex]);
  }

  void onTakePictureButtonPressed() async {
    if (controller == null || !controller!.value.isInitialized) return;
    if (controller!.value.isTakingPicture) return;

    try {
      XFile picture = await controller!.takePicture();
      debugPrint('Picture saved to ${picture.path}');
      await GallerySaver.saveImage(picture.path).then((bool? success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                success == true
                    ? 'รูปถูกบันทึกลง Gallery แล้ว!'
                    : 'ไม่สามารถบันทึกรูปได้',
              ),
              backgroundColor: success == true ? Colors.green : Colors.red,
            ),
          );
        }
      });
    } catch (e) {
      debugPrint('Error taking picture: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('📷 Camera App'),
        centerTitle: true,
        backgroundColor: Colors.black.withValues(alpha: 0.5),
      ),
      body: Column(
        children: [
          // Camera Preview with Filter
          Expanded(
            child: _isCameraInitialized
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: filters[selectedFilterIndex].filter != null
                        ? ColorFiltered(
                            colorFilter: filters[selectedFilterIndex].filter!,
                            child: CameraPreview(controller!),
                          )
                        : CameraPreview(controller!),
                  )
                : const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
          ),

          // Filter Selection
          Container(
            height: 100,
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: filters.length,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemBuilder: (context, index) {
                final isSelected = selectedFilterIndex == index;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedFilterIndex = index;
                    });
                  },
                  child: Container(
                    width: 70,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? Colors.white : Colors.grey,
                        width: isSelected ? 3 : 1,
                      ),
                      color: isSelected
                          ? Colors.white.withValues(alpha: 0.2)
                          : Colors.grey.withValues(alpha: 0.1),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.filter,
                          color: isSelected ? Colors.white : Colors.grey,
                          size: 28,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          filters[index].name,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.grey,
                            fontSize: 11,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Control Buttons
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 32),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Switch Camera Button
                IconButton(
                  onPressed: cameras.length > 1 ? switchCamera : null,
                  icon: const Icon(Icons.cameraswitch_rounded),
                  iconSize: 36,
                  color: Colors.white,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    padding: const EdgeInsets.all(16),
                  ),
                ),

                // Capture Button
                GestureDetector(
                  onTap: onTakePictureButtonPressed,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                    ),
                    child: Container(
                      margin: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                // Placeholder for symmetry
                const SizedBox(width: 68),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
