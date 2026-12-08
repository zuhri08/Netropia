import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/progress_service.dart';
import 'referensi/referensi_screen.dart';

import '../screens/learning_feature_screen.dart';
import '../services/localization_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_pressable.dart';
import 'dasar_jaringan/evaluasi_screen.dart';
import 'dasar_jaringan/penugasan_screen.dart';
import 'dasar_jaringan/portofolio_screen.dart';
import 'dasar_jaringan/post_test_screen.dart';
import 'dasar_jaringan/pre_test_screen.dart';
import 'dasar_jaringan/pengertian_jaringan_screen.dart';
import 'dasar_jaringan/refleksi_screen.dart';
import 'dasar_jaringan/video_screen.dart';
import 'ip_address/ip_address_materi_screen.dart';
import 'k3/k3_materi_screen.dart';
import 'kabel_jaringan/pengertian_kabel_screen.dart';
import 'komponen_komputer/komponen_komputer_materi_screen.dart';
import 'perangkat_jaringan/perangkat_jaringan_materi_screen.dart';
import 'dasar_jaringan/peta_konsep_screen.dart';
import 'k3/peta_konsep_k3_screen.dart';
import 'komponen_komputer/peta_konsep_komputer_screen.dart';
import 'kabel_jaringan/peta_konsep_kabel_jaringan.dart';
import 'ip_address/peta_konsep_ip_address_screen.dart';
import 'perangkat_jaringan/peta_konsep_perangkat_jaringan_screen.dart';
import 'custom_material_reader_screen.dart';

class MateriDetailLayout extends StatefulWidget {
  final String title;
  final Color themeColor;
  final VoidCallback? onMateriTap;
  final String? customMaterialContent;
  final String? customMaterialCategory;
  final String? customMaterialGuruName;

  const MateriDetailLayout({
    super.key,
    required this.title,
    this.themeColor = AppTheme.primaryBrown,
    this.onMateriTap,
    this.customMaterialContent,
    this.customMaterialCategory,
    this.customMaterialGuruName,
  });

  @override
  State<MateriDetailLayout> createState() => _MateriDetailLayoutState();
}

class _MateriDetailLayoutState extends State<MateriDetailLayout> {
  final ProgressService _progressService = ProgressService();
  late final String _currentMotivation;
  bool _isBookmarked = false;

  static const List<String> _motivations = [
    'Jenius adalah 1% inspirasi dan 99% keringat. - Thomas Alva Edison',
    'Pendidikan adalah senjata paling mematikan di dunia, karena dengan pendidikan, Anda dapat mengubah dunia. - Nelson Mandela',
    'Hiduplah seolah-olah kamu akan mati besok. Belajarlah seolah-olah kamu akan hidup selamanya. - Mahatma Gandhi',
    'Jangan pernah berhenti belajar, karena hidup tidak pernah berhenti mengajar.',
    'Kesuksesan bukanlah kunci kebahagiaan. Kebahagiaanlah kunci kesuksesan.',
    'Masa depan adalah milik mereka yang percaya pada keindahan mimpi mereka. - Eleanor Roosevelt',
  ];

  static const Map<String, String> _englishNames = {
    'Materi': 'Material',
    'Video': 'Video',
    'Peta Konsep': 'Concept Map',
    'Referensi': 'Reference',
    'Pre Test': 'Pre Test',
    'Post Test': 'Post Test',
    'Penugasan': 'Assignment',
    'Portofolio': 'Portfolio',
    'Forum Diskusi': 'Discussion Forum',
    'Refleksi': 'Reflection',
    'Evaluasi': 'Evaluation',
    'Feedback': 'Feedback',
  };

  @override
  void initState() {
    super.initState();
    _currentMotivation = _motivations[Random().nextInt(_motivations.length)];
    _checkBookmarkStatus();
  }

  Future<void> _checkBookmarkStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> bookmarks = prefs.getStringList('bookmarked_materials') ?? [];
    if (mounted) {
      setState(() {
        _isBookmarked = bookmarks.contains(widget.title);
      });
    }
  }

  Future<void> _toggleBookmark() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> bookmarks = prefs.getStringList('bookmarked_materials') ?? [];

    if (_isBookmarked) {
      bookmarks.remove(widget.title);
      if (mounted) {
        setState(() => _isBookmarked = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Modul dihapus dari bookmark.'), behavior: SnackBarBehavior.floating),
        );
      }
    } else {
      bookmarks.add(widget.title);
      if (mounted) {
        setState(() => _isBookmarked = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Modul berhasil disimpan ke bookmark!'), behavior: SnackBarBehavior.floating),
        );
      }
    }
    await prefs.setStringList('bookmarked_materials', bookmarks);
  }

  String _getEnglishName(String name) {
    return _englishNames[name] ?? name;
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return ListenableBuilder(
      listenable: localizationService,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(isDark),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 20, 18, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildGrid(isDark),
                      const SizedBox(height: 18),
                      _buildMotivationSection(isDark),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static const Color _brownDeep = Color(0xFF8E6F5B);
  static const Color _brownLight = Color(0xFFC9A68C);

  // ---------------------------------------------------------------------------
  // Header cokelat: judul modul + progres + tombol mulai
  // ---------------------------------------------------------------------------

  Widget _buildHeader(bool isDark) {
    final en = localizationService.isEnglish;
    const radius = BorderRadius.vertical(bottom: Radius.circular(34));

    Widget bubble(double size, double opacity) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(opacity),
          ),
        );

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [Color(0xFF6E5646), Color(0xFF4A382D)]
              : const [_brownLight, _brownDeep],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: _brownDeep.withOpacity(0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            Positioned(top: -50, right: -40, child: bubble(170, 0.10)),
            Positioned(top: 80, left: -60, child: bubble(130, 0.07)),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _glassButton(
                          Icons.arrow_back_rounded,
                          () => Navigator.maybePop(context),
                          tooltip: en ? 'Back' : 'Kembali',
                        ),
                        const Spacer(),
                        _glassButton(
                          _isBookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          _toggleBookmark,
                          tooltip: 'Simpan Bookmark Modul',
                          iconColor: _isBookmarked
                              ? const Color(0xFFFFC857)
                              : Colors.white,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            en ? 'Learning module' : 'Modul pembelajaran',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.title,
                            style: const TextStyle(
                              fontSize: 28,
                              height: 1.1,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _glassButton(
    IconData icon,
    VoidCallback onTap, {
    String? tooltip,
    Color iconColor = Colors.white,
  }) {
    return Material(
      color: Colors.white.withOpacity(0.2),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Tooltip(
          message: tooltip ?? '',
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(icon, color: iconColor, size: 22),
          ),
        ),
      ),
    );
  }

  Widget _buildGrid(bool isDark) {
    final menuItems = [
      {'name': 'Materi', 'icon': Icons.menu_book_rounded, 'color': AppTheme.primaryBrown},
      {'name': 'Video', 'icon': Icons.play_circle_fill_rounded, 'color': const Color(0xFFE53935)},
      {'name': 'Peta Konsep', 'icon': Icons.account_tree_rounded, 'color': const Color(0xFF00897B)},
      {'name': 'Referensi', 'icon': Icons.library_books_rounded, 'color': AppTheme.primaryBrown},
      {'name': 'Pre Test', 'icon': Icons.assignment_rounded, 'color': AppTheme.accentAmber},
      {'name': 'Post Test', 'icon': Icons.assignment_turned_in_rounded, 'color': const Color(0xFF43A047)},
      {'name': 'Penugasan', 'icon': Icons.task_rounded, 'color': const Color(0xFFE65100)},
      {'name': 'Portofolio', 'icon': Icons.folder_shared_rounded, 'color': const Color(0xFF8E24AA)},
      {'name': 'Forum Diskusi', 'icon': Icons.forum_rounded, 'color': const Color(0xFF1E88E5)},
      {'name': 'Refleksi', 'icon': Icons.psychology_rounded, 'color': const Color(0xFFD81B60)},
      {'name': 'Evaluasi', 'icon': Icons.assessment_rounded, 'color': const Color(0xFF00ACC1)},
      {'name': 'Feedback', 'icon': Icons.feedback_rounded, 'color': const Color(0xFF5E35B1)},
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final crossAxisCount = constraints.maxWidth >= 600 ? 6 : 4;
          return GridView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 8,
              mainAxisSpacing: 10,
              mainAxisExtent: 88,
            ),
            itemCount: menuItems.length,
            itemBuilder: (context, index) {
              final item = menuItems[index];
              return _buildMenuItem(
                isDark: isDark,
                name: item['name'] as String,
                icon: item['icon'] as IconData,
                iconColor: item['color'] as Color,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildMenuItem({
    required bool isDark,
    required String name,
    required IconData icon,
    required Color iconColor,
  }) {
    final displayName = localizationService.isEnglish ? _getEnglishName(name) : name;

    return AnimatedPressable(
      onTap: () => _handleMenuTap(name),
      scaleFactor: 0.90,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isDark ? iconColor.withOpacity(0.18) : iconColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: iconColor.withOpacity(0.2)),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(height: 6),
            Text(
              displayName,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppTheme.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleMenuTap(String name) {
    if (name == 'Materi') {
      _handleMateriTap();
      return;
    }

    final materiId = _getMateriId();
    switch (name) {
      case 'Peta Konsep':
        if (materiId == 'k3') {
          _navigateTo(const PetaKonsepK3Screen());
        } else if (materiId == 'dasar_jaringan') {
          _navigateTo(const PetaKonsepScreen());
        } else if (materiId == 'komponen_komputer') {
          _navigateTo(const PetaKonsepKomputerScreen());
        } else if (materiId == 'ip_address') {
          _navigateTo(const PetaKonsepIpAddressScreen());
        } else if (materiId == 'kabel_jaringan') {
          _navigateTo(const PetaKonsepKabelJaringanScreen());
        } else if (materiId == 'perangkat_jaringan') {
          _navigateTo(const PetaKonsepPerangkatJaringanScreen());
        } else {
          _navigateTo(
            LearningFeatureScreen(
              materiId: materiId,
              materiTitle: widget.title,
              feature: name,
              themeColor: AppTheme.primaryBrown,
            ),
          );
        }
        break;

      case 'Video':
        _navigateTo(const VideoScreen());
        break;

      case 'Referensi':
        _navigateTo(
          ReferensiScreen(
            materiId: materiId,
            materiTitle: widget.title,
          ),
        );
        break;

      case 'Pre Test':
        _navigateTo(
          PreTestScreen(
            materiId: materiId,
            materiTitle: widget.title,
            themeColor: AppTheme.primaryBrown,
          ),
        );
        break;

      case 'Post Test':
        _navigateTo(
          PostTestScreen(
            materiId: materiId,
            materiTitle: widget.title,
            themeColor: AppTheme.primaryBrown,
          ),
        );
        break;

      case 'Penugasan':
        _navigateTo(
          PenugasanScreen(
            materiId: materiId,
            materiTitle: widget.title,
          ),
        );
        break;

      case 'Portofolio':
        _navigateTo(
          PortofolioScreen(
            materiId: materiId,
            materiTitle: widget.title,
          ),
        );
        break;

      case 'Refleksi':
        _navigateTo(
          RefleksiScreen(
            materiId: materiId,
            materiTitle: widget.title,
          ),
        );
        break;

      case 'Evaluasi':
        _navigateTo(
          EvaluasiScreen(
            materiId: materiId,
            materiTitle: widget.title,
          ),
        );
        break;

      default:
        _navigateTo(
          LearningFeatureScreen(
            materiId: materiId,
            materiTitle: widget.title,
            feature: name,
            themeColor: AppTheme.primaryBrown,
          ),
        );
    }
  }

  void _handleMateriTap() {
    if (widget.customMaterialContent != null) {
      _navigateTo(
        CustomMaterialReaderScreen(
          data: {
            'judul': widget.title,
            'kategori': widget.customMaterialCategory ?? 'Umum',
            'guruName': widget.customMaterialGuruName ?? 'Guru Netropia',
            'isi': widget.customMaterialContent,
          },
        ),
      );
      return;
    }

    final materiId = _getMateriId();
    if (widget.onMateriTap != null) {
      widget.onMateriTap!();
      return;
    }

    final Widget materiScreen;
    switch (materiId) {
      case 'k3':
        materiScreen = const K3MateriScreen(index: 0);
        break;
      case 'komponen_komputer':
        materiScreen = const KomponenKomputerMateriScreen(index: 0);
        break;
      case 'perangkat_jaringan':
        materiScreen = const PerangkatJaringanMateriScreen(index: 0);
        break;
      case 'dasar_jaringan':
        materiScreen = const PengertianJaringanScreen();
        break;
      case 'kabel_jaringan':
        materiScreen = const PengertianKabelScreen();
        break;
      case 'ip_address':
        materiScreen = const IpAddressMateriScreen(index: 0);
        break;
      default:
        materiScreen = const K3MateriScreen(index: 0);
        break;
    }

    _navigateTo(materiScreen);
  }

  Future<void> _navigateTo(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
    // Segarkan progres setelah kembali dari fitur.
    if (mounted) setState(() {});
  }

  String _getMateriId() {
    final t = widget.title.toLowerCase();
    if (t.contains('k3') || t.contains('ohs') || t.contains('safety')) return 'k3';
    if (t.contains('komponen') || t.contains('hardware') || t.contains('komputer')) return 'komponen_komputer';
    if (t.contains('perangkat') || t.contains('device')) return 'perangkat_jaringan';
    if (t.contains('dasar') || t.contains('basics') || t.contains('networking')) return 'dasar_jaringan';
    if (t.contains('ip') || t.contains('address')) return 'ip_address';
    if (t.contains('kabel') || t.contains('cabling') || t.contains('cable')) return 'kabel_jaringan';
    return 'k3';
  }

  Widget _buildProgressSection(bool isDark) {
    final materiId = _getMateriId();
    final activities = ProgressService.featureSuffixes
        .map((suffix) => '${materiId}_$suffix')
        .toList();

    return FutureBuilder<List<bool>>(
      future: Future.wait(
        activities.map((activity) => _progressService.isLessonCompleted(activity)),
      ),
      builder: (context, snapshot) {
        final completed = snapshot.data?.where((done) => done).length ?? 0;
        final progressValue = activities.isEmpty ? 0.0 : completed / activities.length;

        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark ? Colors.white.withOpacity(0.08) : AppTheme.borderCream,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Progress Belajar',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppTheme.textDark,
                    ),
                  ),
                  Text(
                    '${(progressValue * 100).round()}%',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryBrown,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progressValue,
                  minHeight: 8,
                  backgroundColor: isDark ? Colors.grey.shade800 : AppTheme.borderCream,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryBrown),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$completed dari ${activities.length} aktivitas utama selesai.',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMotivationSection(bool isDark) {
    final bool en = localizationService.isEnglish;
    final motivationText = en
        ? '“Never stop learning, because life never stops teaching.”'
        : '“$_currentMotivation”';
    final captionText = en ? '- Today\'s Motivation -' : '- Motivasi Hari Ini -';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.08) : AppTheme.borderCream,
        ),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.format_quote_rounded,
            color: AppTheme.primaryBrown,
            size: 28,
          ),
          const SizedBox(height: 6),
          Text(
            motivationText,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontStyle: FontStyle.italic,
              color: isDark ? Colors.white : AppTheme.textDark,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            captionText,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.bold,
              color: AppTheme.textMuted,
              letterSpacing: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}
