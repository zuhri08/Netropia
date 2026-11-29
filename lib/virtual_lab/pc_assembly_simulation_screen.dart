import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import 'device_3d_viewer_screen.dart';

// Conditional import for Web iFrame
import 'webview_stub.dart' if (dart.library.html) 'webview_web.dart' as platform_web;

class PcAssemblySimulationScreen extends StatefulWidget {
  const PcAssemblySimulationScreen({super.key});

  @override
  State<PcAssemblySimulationScreen> createState() => _PcAssemblySimulationScreenState();
}

class _PcAssemblySimulationScreenState extends State<PcAssemblySimulationScreen> {
  int _currentStep = 0;
  bool _isAssemblyDone = false;
  bool _showK3Hint = false;

  final List<Map<String, dynamic>> _steps = [
    {
      'title': 'Pemasangan CPU Processor',
      'component': 'CPU Processor (Intel / AMD)',
      'subtitle': 'Langkah 1: Memasang Processor ke Socket Motherboard',
      'desc': 'Buka tuas pengunci socket CPU pada Motherboard. Posisikan CPU mental searah dengan tanda segitiga emas di sudut socket, lalu tempatkan dengan lembut tanpa ditekan paksa.',
      'k3': '💡 K3LH: Gunakan gelang antistatis (anti-static wrist strap) agar arus statis dari tubuh tidak merusak PIN sensitif pada CPU.',
      '3d_url': 'https://sketchfab.com/models/2e11c4583ebe4fc98c073fd8a2690a06/embed',
      'icon': Icons.memory_rounded,
    },
    {
      'title': 'Pemasangan Memori RAM',
      'component': 'Memori RAM DDR4 / DDR5',
      'subtitle': 'Langkah 2: Memasang RAM ke Slot Dual-Channel',
      'desc': 'Buka kedua klip pengunci di ujung slot RAM. Sejajarkan takik (notch) pada RAM dengan tonjolan slot Motherboard. Tekan kedua ujung RAM hingga terdengar suara "KLIK".',
      'k3': '💡 K3LH: Pastikan kedua klip pengunci mengunci otomatis dengan sempurna agar RAM terhubung stabil.',
      '3d_url': 'https://sketchfab.com/models/3a232f3f4c0a4e5cae2840d710f6e520/embed',
      'icon': Icons.developer_board_rounded,
    },
    {
      'title': 'Pemasangan Motherboard ke Casing',
      'component': 'Motherboard & I/O Shield',
      'subtitle': 'Langkah 3: Memasang Motherboard ke Casing PC',
      'desc': 'Pasang pelat I/O Shield pada belakang Casing. Posisikan Motherboard di atas baut standoff Casing, lalu kencangkan baut pengunci Motherboard.',
      'k3': '💡 K3LH: Gunakan obeng bermagnet ringan dan jangan terlalu kencang memutar baut agar jalur PCB Motherboard tidak retak.',
      '3d_url': 'https://sketchfab.com/models/3bc94057328243d4b341a55f59160f8a/embed',
      'icon': Icons.developer_board_outlined,
    },
    {
      'title': 'Pemasangan Power Supply (PSU)',
      'component': 'Power Supply Unit (PSU 550W)',
      'subtitle': 'Langkah 4: Memasang Power Supply ke Casing PC',
      'desc': 'Masukkan unit PSU ke kompartemen bawah Casing. Arahkan kipas PSU ke lubang ventilasi casing, lalu kencangkan 4 baut dibelakang Casing.',
      'k3': '💡 K3LH: Pastikan saklar daya PSU dalam posisi OFF (0) dan kabel daya belum dicolokkan ke stopkontak listrik.',
      '3d_url': 'https://sketchfab.com/models/ee1527ef0c164fc98971f11a88a03c05/embed',
      'icon': Icons.power_rounded,
    },
    {
      'title': 'Pemasangan Storage & Kabel Power',
      'component': 'Harddisk / SSD & Kabel SATA',
      'subtitle': 'Langkah 5: Memasang Drive Storage & Kabel SATA/Power',
      'desc': 'Masukkan Harddisk/SSD ke drive bay. Kencangkan baut, lalu hubungkan Kabel Data SATA ke Motherboard dan Kabel Power 24-Pin ATX & 8-Pin CPU dari PSU.',
      'k3': '💡 K3LH: Rapikan kabel menggunakan cable-tie agar sirkulasi udara (airflow) di dalam Casing tetap maksimal.',
      '3d_url': 'https://sketchfab.com/models/b237f8f94df6461a9c37cbef7946caec/embed',
      'icon': Icons.storage_rounded,
    },
    {
      'title': 'Pengujian Booting PC (POST Test)',
      'component': 'Komputer Rakitan Utuh (Display)',
      'subtitle': 'Langkah 6: Pengujian Listrik & Menampilkan Layar BIOS',
      'desc': 'Hubungkan kabel monitor VGA/HDMI dan kabel listrik. Tekan tombol Power di Casing PC. Amati indikator LED & layar BIOS (POST Boot Successful).',
      'k3': '💡 K3LH: Dengarkan bunyi BEEP tunggal dari buzzer BIOS yang menandakan seluruh perangkat keras terdeteksi normal.',
      '3d_url': 'https://sketchfab.com/models/95465ef0b9bb47ceba7f0931536b04a8/embed',
      'icon': Icons.desktop_windows_rounded,
    },
  ];

  void _nextStep() {
    HapticFeedback.mediumImpact();
    if (_currentStep < _steps.length - 1) {
      setState(() {
        _currentStep++;
        _showK3Hint = false;
      });
    } else {
      setState(() {
        _isAssemblyDone = true;
      });
      _saveProgress();
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
        _showK3Hint = false;
      });
    }
  }

  void _resetSimulation() {
    setState(() {
      _currentStep = 0;
      _isAssemblyDone = false;
      _showK3Hint = false;
    });
  }

  Future<void> _saveProgress() async {
    await ProgressService().saveActivity(
      title: 'Simulasi Rakit PC 3D',
      subtitle: 'Selesai merakit utuh 6 komponen PC',
      time: 'Baru saja',
      type: 'simulasi',
    );

    await ProgressService().setLessonCompleted('komponen_komputer_rakit_pc', true);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🎉 Selamat! Perakitan PC 3D berhasil dan tersimpan ke Progres Belajar!'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final stepData = _steps[_currentStep];
    final double progress = (_currentStep + 1) / _steps.length;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Simulasi Merakit PC 3D', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        backgroundColor: AppTheme.primaryBrown,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Ulangi Simulasi',
            onPressed: _resetSimulation,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progres Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              color: isDark ? const Color(0xFF2E241E) : AppTheme.brownTint,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Langkah ${_currentStep + 1} dari ${_steps.length}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.primaryBrown),
                      ),
                      Text(
                        '${(progress * 100).round()}% Selesai',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.primaryBrown),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 7,
                      backgroundColor: Colors.grey.shade300,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryBrown),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_isAssemblyDone)
                      _buildSuccessCard(isDark)
                    else ...[
                      // Component Header Badge
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryBrown,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(stepData['icon'] as IconData, color: Colors.white, size: 24),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  stepData['title'] as String,
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? Colors.white : AppTheme.textDark,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  stepData['component'] as String,
                                  style: const TextStyle(fontSize: 12, color: AppTheme.textMuted, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Clean 3D Embed Viewport (Height 300px)
                      Container(
                        height: 300,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFF2B2522),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.primaryBrown.withValues(alpha: 0.35), width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Stack(
                            children: [
                              // Pure 3D Canvas without overlay UI
                              Positioned.fill(
                                child: Device3DEmbedWidget(
                                  key: ValueKey('3d-${stepData['3d_url']}-$_currentStep'),
                                  embedUrl: stepData['3d_url'] as String,
                                ),
                              ),

                              // Top Right Floating Helper Tag
                              Positioned(
                                top: 10,
                                right: 10,
                                child: PointerInterceptor(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.70),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.screen_rotation_rounded, color: Colors.white, size: 14),
                                        SizedBox(width: 6),
                                        Text(
                                          '3D Rotasi 360°',
                                          style: TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                              // Bottom Right Fullscreen Expand Button
                              Positioned(
                                bottom: 10,
                                right: 10,
                                child: PointerInterceptor(
                                  child: InkWell(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => Device3DViewerScreen(
                                            deviceName: stepData['title'] as String,
                                            embedUrl: stepData['3d_url'] as String,
                                          ),
                                        ),
                                      );
                                    },
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: AppTheme.primaryBrown.withValues(alpha: 0.90),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.fullscreen_rounded, color: Colors.white, size: 16),
                                          SizedBox(width: 4),
                                          Text(
                                            'Layar Penuh',
                                            style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Instruksi Langkah & K3LH
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: isDark ? Colors.white10 : AppTheme.borderCream),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              stepData['subtitle'] as String,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.primaryBrown),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              stepData['desc'] as String,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.45,
                                color: isDark ? Colors.white : AppTheme.textDark,
                              ),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: () {
                                setState(() => _showK3Hint = !_showK3Hint);
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.primaryBrown,
                                side: const BorderSide(color: AppTheme.primaryBrown),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              icon: Icon(_showK3Hint ? Icons.lightbulb_rounded : Icons.lightbulb_outline_rounded, size: 18),
                              label: Text(_showK3Hint ? 'Sembunyikan Petunjuk K3LH' : 'Tampilkan Petunjuk K3LH'),
                            ),
                            if (_showK3Hint) ...[
                              const SizedBox(height: 10),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.amber.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.amber.shade300),
                                ),
                                child: Text(
                                  stepData['k3'] as String,
                                  style: TextStyle(fontSize: 12, height: 1.4, color: Colors.brown.shade900, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Bottom Navigation Action Bar
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  if (_currentStep > 0 && !_isAssemblyDone) ...[
                    Expanded(
                      flex: 1,
                      child: OutlinedButton.icon(
                        onPressed: _prevStep,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.primaryBrown,
                          side: const BorderSide(color: AppTheme.primaryBrown),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: const Icon(Icons.arrow_back_rounded, size: 18),
                        label: const Text('Kembali'),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _isAssemblyDone ? _resetSimulation : _nextStep,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryBrown,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: Icon(_isAssemblyDone ? Icons.refresh_rounded : Icons.check_circle_rounded, size: 18),
                      label: Text(
                        _isAssemblyDone
                            ? 'Ulangi Simulasi'
                            : (_currentStep == _steps.length - 1 ? 'Selesaikan Perakitan PC' : 'Pasang Komponen Ini'),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.green.shade300, width: 2),
      ),
      child: Column(
        children: [
          const Icon(Icons.verified_rounded, size: 65, color: Colors.green),
          const SizedBox(height: 12),
          Text(
            'PERAKITAN PC 3D SELESAI!',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Colors.green.shade900),
          ),
          const SizedBox(height: 8),
          Text(
            'Selamat! Kamu telah berhasil memasang seluruh 6 komponen utama PC rakitan (Processor, RAM, Motherboard, Power Supply, Storage, & Monitor Display) secara aman sesuai dengan standar K3LH.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, height: 1.45, color: Colors.green.shade900),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade800,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.arrow_back_rounded),
            label: const Text('Kembali ke Virtual Lab', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

/// Clean 3D Embed Viewport tanpa AppBar/Scaffold tambahan
class Device3DEmbedWidget extends StatefulWidget {
  final String embedUrl;

  const Device3DEmbedWidget({super.key, required this.embedUrl});

  @override
  State<Device3DEmbedWidget> createState() => _Device3DEmbedWidgetState();
}

class _Device3DEmbedWidgetState extends State<Device3DEmbedWidget> {
  WebViewController? _controller;
  bool _isLoading = true;
  late String _viewTypeId;
  late String _finalUrl;

  @override
  void initState() {
    super.initState();
    final url = widget.embedUrl;
    _finalUrl = url.contains('?')
        ? '$url&autostart=1&ui_infos=0&ui_controls=1'
        : '$url?autostart=1&ui_infos=0&ui_controls=1';

    _viewTypeId = '3d-embed-${widget.embedUrl.hashCode}-${DateTime.now().millisecondsSinceEpoch}';

    if (kIsWeb) {
      platform_web.registerWebView(_viewTypeId, _finalUrl);
      setState(() {
        _isLoading = false;
      });
    } else {
      _controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(const Color(0xFF1E1E1E))
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageStarted: (_) {
              if (mounted) setState(() => _isLoading = true);
            },
            onPageFinished: (_) {
              if (mounted) setState(() => _isLoading = false);
            },
          ),
        )
        ..loadRequest(Uri.parse(_finalUrl));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: kIsWeb
              ? HtmlElementView(viewType: _viewTypeId)
              : (_controller != null ? WebViewWidget(controller: _controller!) : const SizedBox()),
        ),
        if (!kIsWeb && _isLoading)
          const Center(
            child: CircularProgressIndicator(color: AppTheme.primaryBrown),
          ),
      ],
    );
  }
}
