import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import '../models/scan_model.dart';
import '../providers/scan_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import '../utils/scan_type_detector.dart';
import '../widgets/scan_result_sheet.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with WidgetsBindingObserver {
  late MobileScannerController _controller;
  bool _isTorchOn = false;
  bool _isPermissionDenied = false;
  bool _isPermissionGranted = false;
  DateTime? _lastScanTime;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController();
    WidgetsBinding.instance.addObserver(this);
    _checkPermission();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_controller.value.isInitialized) return;
    switch (state) {
      case AppLifecycleState.resumed:
        _controller.start();
        break;
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        _controller.stop();
        break;
    }
  }

  Future<void> _checkPermission() async {
    final status = await Permission.camera.status;
    if (status.isGranted) {
      if (mounted) {
        setState(() {
          _isPermissionGranted = true;
        });
      }
      return;
    }
    if (status.isDenied) {
      final result = await Permission.camera.request();
      if (mounted) {
        if (result.isGranted) {
          setState(() {
            _isPermissionGranted = true;
          });
        } else if (result.isPermanentlyDenied) {
          setState(() {
            _isPermissionDenied = true;
          });
        }
      }
    } else if (status.isPermanentlyDenied && mounted) {
      setState(() {
        _isPermissionDenied = true;
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_isProcessing) return;
    // Debounce: prevent multiple scans within 1.5 seconds
    final now = DateTime.now();
    if (_lastScanTime != null &&
        now.difference(_lastScanTime!) < const Duration(milliseconds: 1500)) {
      return;
    }
    _lastScanTime = now;

    final Barcode barcode = capture.barcodes.first;
    if (barcode.rawValue == null) return;

    setState(() {
      _isProcessing = true;
    });

    // Haptic feedback — only if enabled in settings
    final settings = context.read<SettingsProvider>();
    if (settings.vibrateOnScan) {
      HapticFeedback.mediumImpact();
    }

    // Sound feedback — play a system click if enabled
    if (settings.soundOnScan) {
      SystemSound.play(SystemSoundType.click);
    }

    final content = barcode.rawValue!;
    final type = ScanTypeDetector.formatName(barcode.format);
    final scanType = ScanTypeDetector.detect(content).name;
    final scan = ScanModel(
      content: content,
      type: type,
      scanType: scanType,
      timestamp: DateTime.now().toIso8601String(),
    );

    _checkDuplicateAndShowResult(scan);

    setState(() {
      _isProcessing = false;
    });
  }

  Future<void> _checkDuplicateAndShowResult(ScanModel scan) async {
    final provider = context.read<ScanProvider>();
    final isDuplicate = await provider.isDuplicate(scan.content);
    if (isDuplicate && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Already saved'),
          backgroundColor: AppTheme.onSurfaceMuted,
        ),
      );
      return;
    }
    if (mounted) {
      _showResultSheet(scan);
    }
  }

  void _toggleTorch() {
    setState(() {
      _isTorchOn = !_isTorchOn;
    });
    _controller.toggleTorch();
  }

  Future<void> _pickFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        final String path = image.path;
        try {
          final BarcodeCapture? result = await _controller.analyzeImage(path);
          if (result != null && result.barcodes.isNotEmpty) {
            _onDetect(result);
          } else {
            _showError('No barcode found in image');
          }
        } catch (e) {
          _showError('Could not analyze image');
        }
      }
    } catch (e) {
      _showError('Error accessing gallery');
    }
  }

  void _showResultSheet(ScanModel scan) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ScanResultSheet(
        scan: scan,
        onSave: () async {
          final existing =
              await context.read<ScanProvider>().isDuplicate(scan.content);
          if (existing && mounted) {
            _showInfo('Already saved');
            return;
          }
          await context.read<ScanProvider>().addScan(scan);
          if (mounted) {
            _showSuccess('Saved');
          }
        },
        onDiscard: () {},
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 12),
            Text(message),
          ],
        ),
        backgroundColor: AppTheme.accent,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showInfo(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.onSurfaceMuted,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.errorRed,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Scanner is always dark per spec
    return Scaffold(
      backgroundColor: AppTheme.background,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppTheme.background,
                AppTheme.background.withAlpha(204),
                Colors.transparent,
              ],
            ),
          ),
        ),
        title: Row(
          children: [
            const Icon(
              Icons.qr_code_scanner,
              color: AppTheme.accent,
              size: 28,
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Precision Lens',
                  style: AppTheme.manropeBold(18),
                ),
                Text(
                  'made by D.cyber',
                  style: AppTheme.cookieRegular(14, color: AppTheme.indigo400),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              _isTorchOn ? Icons.flash_on : Icons.flash_off,
              color: AppTheme.onSurface,
            ),
            onPressed: _toggleTorch,
          ),
          IconButton(
            icon: const Icon(
              Icons.image,
              color: AppTheme.onSurface,
            ),
            onPressed: _pickFromGallery,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          // Camera layer
          if (_isPermissionGranted && !_isPermissionDenied)
            MobileScanner(
              controller: _controller,
              onDetect: _onDetect,
            ),
          // Viewfinder overlay
          _buildViewfinderOverlay(),
          // Status pill
          Positioned(
            bottom: MediaQuery.of(context).size.height * 0.18,
            left: 0,
            right: 0,
            child: Center(
              child: _buildStatusPill(),
            ),
          ),
          // Permission denied widget
          if (_isPermissionDenied) _buildPermissionDeniedWidget(),
        ],
      ),
    );
  }

  Widget _buildViewfinderOverlay() {
    const cornerColor = AppTheme.accent;
    return Center(
      child: SizedBox(
        width: 280,
        height: 280,
        child: Stack(
          children: [
            // Top-left corner
            Positioned(
              top: 0,
              left: 0,
              child: _buildCorner(
                isTop: true,
                isLeft: true,
                color: cornerColor,
              ),
            ),
            // Top-right corner
            Positioned(
              top: 0,
              right: 0,
              child: _buildCorner(
                isTop: true,
                isLeft: false,
                color: cornerColor,
              ),
            ),
            // Bottom-left corner
            Positioned(
              bottom: 0,
              left: 0,
              child: _buildCorner(
                isTop: false,
                isLeft: true,
                color: cornerColor,
              ),
            ),
            // Bottom-right corner
            Positioned(
              bottom: 0,
              right: 0,
              child: _buildCorner(
                isTop: false,
                isLeft: false,
                color: cornerColor,
              ),
            ),
            // Scan line
            const _ScanLineAnimation(color: cornerColor),
          ],
        ),
      ),
    );
  }

  Widget _buildCorner({
    required bool isTop,
    required bool isLeft,
    required Color color,
  }) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: isTop && isLeft ? const Radius.circular(24) : Radius.zero,
          topRight: isTop && !isLeft ? const Radius.circular(24) : Radius.zero,
          bottomLeft:
              !isTop && isLeft ? const Radius.circular(24) : Radius.zero,
          bottomRight:
              !isTop && !isLeft ? const Radius.circular(24) : Radius.zero,
        ),
        border: Border(
          top: isTop ? BorderSide(color: color, width: 3) : BorderSide.none,
          bottom: !isTop ? BorderSide(color: color, width: 3) : BorderSide.none,
          left: isLeft ? BorderSide(color: color, width: 3) : BorderSide.none,
          right: !isLeft ? BorderSide(color: color, width: 3) : BorderSide.none,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(77),
            blurRadius: 15,
            spreadRadius: 0,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusPill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withAlpha(26),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: AppTheme.accentDim,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.accentDim.withAlpha(128),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'SCANNING ACTIVE...',
            style: AppTheme.interMedium(11, color: AppTheme.onSurfaceMuted)
                .copyWith(letterSpacing: 1),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionDeniedWidget() {
    return Container(
      color: AppTheme.background,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.camera_alt_outlined,
                size: 80,
                color: AppTheme.onSurfaceMuted.withAlpha(77),
              ),
              const SizedBox(height: 24),
              Text(
                'Camera access required',
                style: AppTheme.manropeExtraBold(24),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Precision Lens needs camera access to scan QR codes and barcodes. Please grant camera permission in app settings.',
                style:
                    AppTheme.interRegular(14, color: AppTheme.onSurfaceMuted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () async {
                  await openAppSettings();
                  // Recheck after returning from settings
                  _checkPermission();
                },
                icon: const Icon(Icons.settings),
                label: const Text('Open Settings'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScanLineAnimation extends StatefulWidget {
  final Color color;

  const _ScanLineAnimation({required this.color});

  @override
  State<_ScanLineAnimation> createState() => _ScanLineAnimationState();
}

class _ScanLineAnimationState extends State<_ScanLineAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Positioned(
          top: _animation.value * 280 - 1,
          left: 8,
          right: 8,
          child: Container(
            height: 2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  widget.color.withAlpha(204),
                  widget.color,
                  widget.color.withAlpha(204),
                  Colors.transparent,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: widget.color.withAlpha(102),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
