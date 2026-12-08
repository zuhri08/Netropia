import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_pressable.dart';
import 'pdf_flipbook_reader_screen.dart';

class EbookListScreen extends StatefulWidget {
  const EbookListScreen({super.key});

  @override
  State<EbookListScreen> createState() => _EbookListScreenState();
}

class _EbookListScreenState extends State<EbookListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'Semua';
  String _searchQuery = '';

  static const List<Map<String, String>> _allEbooks = [
    {
      'title': 'Jaringan Dasar 1',
      'class': 'Kelas 10 SMK',
      'category': 'Kelas X',
      'asset': 'assets/ebook/Kelas_10_SMK_Jaringan_Dasar_1.pdf',
      'description': 'Modul resmi konsep dasar jaringan komputer, topologi, dan OSI Layer.',
    },
    {
      'title': 'Jaringan Dasar 2',
      'class': 'Kelas 10 SMK',
      'category': 'Kelas X',
      'asset': 'assets/ebook/Kelas_10_SMK_Jaringan_Dasar_2.pdf',
      'description': 'Pengalamatan IP Address IPv4, Subnetting, dan konfigurasi jaringan.',
    },
    {
      'title': 'Perakitan Komputer 1',
      'class': 'Kelas 10 SMK',
      'category': 'Kelas X',
      'asset': 'assets/ebook/Kelas_10_SMK_Perakitan_Komputer_1.pdf',
      'description': 'Mengenal komponen hardware utama, Processor, RAM, Motherboard, dan Power Supply.',
    },
    {
      'title': 'Perakitan Komputer 2',
      'class': 'Kelas 10 SMK',
      'category': 'Kelas X',
      'asset': 'assets/ebook/Kelas_10_SMK_Perakitan_Komputer_2.pdf',
      'description': 'Langkah praktikum perakitan PC, troubleshooting hardware, dan BIOS.',
    },
    {
      'title': 'Sistem Operasi 1',
      'class': 'Kelas 10 SMK',
      'category': 'Kelas X',
      'asset': 'assets/ebook/Kelas_10_SMK_Sistem_Operasi_1.pdf',
      'description': 'Konsep dasar Sistem Operasi GUI & CLI (Windows & Linux).',
    },
    {
      'title': 'Sistem Operasi 2',
      'class': 'Kelas 10 SMK',
      'category': 'Kelas X',
      'asset': 'assets/ebook/Kelas_10_SMK_Sistem_Operasi_2.pdf',
      'description': 'Instalasi, manajemen berkas, serta utilitas sistem operasi.',
    },
    {
      'title': 'Pemrograman Web 1',
      'class': 'Kelas 10 SMK',
      'category': 'Kelas X',
      'asset': 'assets/ebook/Kelas_10_SMK_Pemrograman_Web_1.pdf',
      'description': 'Dasar HTML, CSS, dan pembuatan layout halaman web interaktif.',
    },
    {
      'title': 'Simulasi Digital 1',
      'class': 'Kelas 10 SMK',
      'category': 'Kelas X',
      'asset': 'assets/ebook/Kelas_10_SMK_Simulasi_Digital_1.pdf',
      'description': 'Komunikasi dalam jaringan, penelusuran informasi, dan kolaborasi digital.',
    },
    {
      'title': 'Simulasi Digital 2',
      'class': 'Kelas 10 SMK',
      'category': 'Kelas X',
      'asset': 'assets/ebook/Kelas_10_SMK_Simulasi_Digital_2.pdf',
      'description': 'Pembuatan e-book, presentasi video, dan publikasi digital.',
    },
    {
      'title': 'Sistem Operasi Jaringan 1',
      'class': 'Kelas 11 SMK',
      'category': 'Kelas XI',
      'asset': 'assets/ebook/Kelas_11_SMK_Sistem_Operasi_Jaringan_1.pdf',
      'description': 'Administrasi server Linux/Windows, DHCP, DNS, dan Web Server.',
    },
    {
      'title': 'Sistem Operasi Jaringan 2',
      'class': 'Kelas 11 SMK',
      'category': 'Kelas XI',
      'asset': 'assets/ebook/Kelas_11_SMK_Sistem_Operasi_Jaringan_2.pdf',
      'description': 'FTP, Mail Server, Remote Server, dan keamanan sistem operasi jaringan.',
    },
    {
      'title': 'Basis Data 2',
      'class': 'Kelas 11 SMK',
      'category': 'Kelas XI',
      'asset': 'assets/ebook/Kelas_11_SMK_Basis_Data_2.pdf',
      'description': 'Perancangan ERD, SQL query, Joins, dan DDL/DML database.',
    },
    {
      'title': 'Desain Grafis',
      'class': 'Kelas 11 SMK',
      'category': 'Kelas XI',
      'asset': 'assets/ebook/Kelas_11_SMK_Desain_Grafis.pdf',
      'description': 'Prinsip desain vektor & bitmap menggunakan Photoshop & CorelDraw.',
    },
    {
      'title': 'Desain Multimedia 1',
      'class': 'Kelas 11 SMK',
      'category': 'Kelas XI',
      'asset': 'assets/ebook/Kelas_11_SMK_Desain_Multimedia_1.pdf',
      'description': 'Alir produksi multimedia, animasi 2D/3D, dan pengolahan audio video.',
    },
    {
      'title': 'Desain Multimedia 2',
      'class': 'Kelas 11 SMK',
      'category': 'Kelas XI',
      'asset': 'assets/ebook/Kelas_11_SMK_Desain_Multimedia_2.pdf',
      'description': 'Interaktivitas multimedia, authoring tools, dan rendering.',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final filteredEbooks = _allEbooks.where((ebook) {
      final matchesCategory = _selectedCategory == 'Semua' || ebook['category'] == _selectedCategory;
      final matchesQuery = ebook['title']!.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          ebook['description']!.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesQuery;
    }).toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Perpustakaan E-Book TKJ', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.primaryBrown,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 50),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primaryBrown, AppTheme.darkBrown],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryBrown.withOpacity(0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.auto_stories_rounded, color: Colors.white, size: 36),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Flipbook E-Book TKJ',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Baca modul SMK secara interaktif dengan efek membalik halaman 3D seperti buku fisik.',
                          style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 11.5, height: 1.3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Search Bar
            TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Cari judul e-book atau modul...',
                prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.primaryBrown),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Theme.of(context).cardColor,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: isDark ? Colors.white.withOpacity(0.1) : AppTheme.borderCream),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Category Tabs
            Row(
              children: ['Semua', 'Kelas X', 'Kelas XI'].map((cat) {
                final isSelected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    selectedColor: AppTheme.primaryBrown,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppTheme.textDark,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    onSelected: (selected) {
                      if (selected) setState(() => _selectedCategory = cat);
                    },
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // E-Book Cards List
            if (filteredEbooks.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    children: [
                      Icon(Icons.search_off_rounded, size: 50, color: Colors.grey.shade400),
                      const SizedBox(height: 10),
                      const Text(
                        'E-Book tidak ditemukan',
                        style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...filteredEbooks.map((ebook) {
                return _buildEbookCard(context, isDark, ebook);
              }),
          ],
        ),
      ),
    );
  }

  (IconData, List<Color>) _getCoverTheme(String title) {
    final lower = title.toLowerCase();
    if (lower.contains('jaringan dasar')) {
      return (Icons.lan_rounded, const [Color(0xFF00897B), Color(0xFF004D40)]);
    } else if (lower.contains('perakitan komputer')) {
      return (Icons.developer_board_rounded, const [Color(0xFF2E7D32), Color(0xFF1B5E20)]);
    } else if (lower.contains('sistem operasi jaringan')) {
      return (Icons.dns_rounded, const [Color(0xFF006064), Color(0xFF00363A)]);
    } else if (lower.contains('sistem operasi')) {
      return (Icons.terminal_rounded, const [Color(0xFF4A148C), Color(0xFF311B92)]);
    } else if (lower.contains('pemrograman web')) {
      return (Icons.code_rounded, const [Color(0xFFE65100), Color(0xFFBF360C)]);
    } else if (lower.contains('simulasi digital')) {
      return (Icons.devices_other_rounded, const [Color(0xFF1565C0), Color(0xFF0D47A1)]);
    } else if (lower.contains('basis data')) {
      return (Icons.dataset_rounded, const [Color(0xFF880E4F), Color(0xFF4A148C)]);
    } else if (lower.contains('desain grafis')) {
      return (Icons.palette_rounded, const [Color(0xFFAD1457), Color(0xFF6A1B9A)]);
    } else if (lower.contains('desain multimedia')) {
      return (Icons.movie_filter_rounded, const [Color(0xFF6A1B9A), Color(0xFF4A148C)]);
    }
    return (Icons.menu_book_rounded, const [AppTheme.primaryBrown, AppTheme.darkBrown]);
  }

  Widget _buildEbookCard(BuildContext context, bool isDark, Map<String, String> ebook) {
    final theme = _getCoverTheme(ebook['title']!);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : AppTheme.borderCream,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            // Dynamic Sampul Asli PDF dengan Fallback Tema Unik per Mapel
            _PdfCoverThumbnail(
              assetPath: ebook['asset']!,
              fallbackIcon: theme.$1,
              gradientColors: theme.$2,
            ),
            const SizedBox(width: 14),

            // Book Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppTheme.brownTint,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          ebook['class']!,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryBrown,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    ebook['title']!,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ebook['description']!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppTheme.textMuted,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Open Flipbook Button
                  AnimatedPressable(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PdfFlipbookReaderScreen(
                            assetPath: ebook['asset']!,
                            title: ebook['title']!,
                          ),
                        ),
                      );
                    },
                    scaleFactor: 0.95,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryBrown,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.flip_to_front_rounded, color: Colors.white, size: 14),
                          SizedBox(width: 6),
                          Text(
                            'Baca Flipbook 3D',
                            style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ],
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
}

// ─────────────────────────── Widget Render Sampul Asli E-Book ───────────────────────────
final Map<String, Uint8List> _coverCache = {};

class _PdfCoverThumbnail extends StatefulWidget {
  final String assetPath;
  final IconData fallbackIcon;
  final List<Color> gradientColors;

  const _PdfCoverThumbnail({
    required this.assetPath,
    required this.fallbackIcon,
    required this.gradientColors,
  });

  @override
  State<_PdfCoverThumbnail> createState() => _PdfCoverThumbnailState();
}

class _PdfCoverThumbnailState extends State<_PdfCoverThumbnail> {
  Uint8List? _coverBytes;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCover();
  }

  Future<void> _loadCover() async {
    if (_coverCache.containsKey(widget.assetPath)) {
      if (mounted) {
        setState(() {
          _coverBytes = _coverCache[widget.assetPath];
          _loading = false;
        });
      }
      return;
    }

    try {
      final ByteData data = await rootBundle.load(widget.assetPath);
      final Uint8List bytes = data.buffer.asUint8List();

      await for (final page in Printing.raster(bytes, pages: [0], dpi: 100)) {
        final imageBytes = await page.toPng();
        _coverCache[widget.assetPath] = imageBytes;
        if (mounted) {
          setState(() {
            _coverBytes = imageBytes;
            _loading = false;
          });
        }
        return;
      }
    } catch (e) {
      debugPrint('Gagal memuat sampul PDF ${widget.assetPath}: $e');
    }

    if (mounted) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_coverBytes != null) {
      return Container(
        width: 60,
        height: 82,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: widget.gradientColors.first.withValues(alpha: 0.35),
              blurRadius: 10,
              offset: const Offset(2, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.memory(
            _coverBytes!,
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    return Container(
      width: 60,
      height: 82,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: widget.gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: widget.gradientColors.first.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(2, 4),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (_loading)
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white.withValues(alpha: 0.8)),
              ),
            )
          else
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(widget.fallbackIcon, color: Colors.white, size: 26),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'E-BOOK',
                    style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
