import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../services/progress_service.dart';
import '../../theme/app_theme.dart';

class PortofolioScreen extends StatefulWidget {
  final String materiId;
  final String materiTitle;

  const PortofolioScreen({
    super.key,
    this.materiId = 'dasar_jaringan',
    this.materiTitle = 'Dasar Jaringan',
  });

  @override
  State<PortofolioScreen> createState() => _PortofolioScreenState();
}

class _PortofolioScreenState extends State<PortofolioScreen> {
  String _selectedCategory = 'Semua';
  bool _isSaving = false;

  final List<String> _categories = [
    'Semua',
    'Praktik',
    'Proyek',
    'Tugas',
  ];

  final List<_PortfolioItem> _defaultItems = [
    _PortfolioItem(
      id: 'default_1',
      title: 'Membuat Kabel UTP',
      category: 'Praktik',
      description:
          'Dokumentasi praktik pembuatan kabel UTP straight dan cross. Karya ini berisi proses penyusunan warna kabel, pemasangan konektor RJ45, dan pengujian menggunakan LAN tester.',
      date: '12 September 2026',
      icon: Icons.cable_rounded,
      color: AppTheme.primaryBrown,
      tag: 'Kabel Jaringan',
    ),
    _PortfolioItem(
      id: 'default_2',
      title: 'Rancangan Jaringan LAN',
      category: 'Proyek',
      description:
          'Rancangan jaringan LAN sederhana untuk laboratorium komputer sekolah dengan memperhatikan kebutuhan perangkat dan hubungan antarkomputer.',
      date: '15 September 2026',
      icon: Icons.hub_rounded,
      color: AppTheme.primaryBrown,
      tag: 'Dasar Jaringan',
    ),
  ];

  String _formatDate(dynamic timestamp) {
    if (timestamp is Timestamp) {
      final dt = timestamp.toDate();
      return '${dt.day} ${_monthName(dt.month)} ${dt.year}';
    }
    return 'Baru saja';
  }

  String _monthName(int month) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    if (month >= 1 && month <= 12) return months[month - 1];
    return '';
  }

  Future<void> _savePortfolioToFirestore(String title, String category, String description) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Silakan login terlebih dahulu.')),
        );
      }
      return;
    }

    setState(() => _isSaving = true);

    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      String namaSiswa = user.displayName ?? 'Siswa';
      String nisn = '-';
      String kelas = 'X TKJ 1';

      if (userDoc.exists) {
        final uData = userDoc.data()!;
        namaSiswa = uData['nama'] ?? uData['namaSiswa'] ?? namaSiswa;
        nisn = uData['nisn'] ?? nisn;
        kelas = uData['kelas'] ?? kelas;
      }

      await FirebaseFirestore.instance.collection('portfolios').add({
        'userId': user.uid,
        'namaSiswa': namaSiswa,
        'nisn': nisn,
        'kelas': kelas,
        'title': title,
        'category': category,
        'description': description,
        'tag': widget.materiTitle,
        'materiId': widget.materiId,
        'materiTitle': widget.materiTitle,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await ProgressService().setLessonCompleted('${widget.materiId}_portofolio', true);
      await ProgressService().saveActivity(
        title: 'Portofolio - $title',
        subtitle: 'Karya $category ditambahkan',
        time: 'Baru saja',
        type: 'portofolio',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🎉 Karya berhasil disimpan permanen ke Portofolio!'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      debugPrint('Error saving portfolio: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan karya: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryBrown,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Portofolio Saya',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: user == null
            ? const Stream.empty()
            : FirebaseFirestore.instance
                .collection('portfolios')
                .where('userId', isEqualTo: user.uid)
                .snapshots(),
        builder: (context, snapshot) {
          final List<_PortfolioItem> firestoreItems = [];

          if (snapshot.hasData) {
            final docs = snapshot.data!.docs;
            for (final doc in docs) {
              final data = doc.data();
              firestoreItems.add(
                _PortfolioItem(
                  id: doc.id,
                  title: data['title']?.toString() ?? 'Karya Siswa',
                  category: data['category']?.toString() ?? 'Praktik',
                  description: data['description']?.toString() ?? 'Dokumentasi karya.',
                  date: _formatDate(data['createdAt']),
                  icon: Icons.star_rounded,
                  color: AppTheme.primaryBrown,
                  tag: data['tag']?.toString() ?? widget.materiTitle,
                ),
              );
            }
          }

          final allItems = [...firestoreItems, ..._defaultItems];

          final filteredItems = _selectedCategory == 'Semua'
              ? allItems
              : allItems.where((item) => item.category == _selectedCategory).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHero(),
                const SizedBox(height: 18),
                _buildStats(allItems, isDark),
                const SizedBox(height: 22),
                Text(
                  'GALERI KARYA',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                    color: isDark ? Colors.grey.shade400 : AppTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Kumpulan proses dan hasil belajarmu.',
                  style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
                ),
                const SizedBox(height: 12),
                _buildFilterChips(isDark),
                const SizedBox(height: 14),
                _buildPortfolioList(filteredItems, isDark),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isSaving ? null : _showAddWorkDialog,
        backgroundColor: AppTheme.primaryBrown,
        foregroundColor: Colors.white,
        elevation: 2,
        icon: _isSaving
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : const Icon(Icons.add_rounded),
        label: const Text(
          'Tambah karya',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildHero() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [AppTheme.primaryBrown, AppTheme.darkBrown],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'PORTOFOLIO BELAJAR · ${widget.materiTitle.toUpperCase()}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Dokumentasikan\nkarya terbaikmu!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              height: 1.2,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Simpan tugas, hasil praktik, dan proyek ${widget.materiTitle} sebagai rekam jejak prestasimu.',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12.5,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStats(List<_PortfolioItem> items, bool isDark) {
    return Row(
      children: [
        _statCard('Total Karya', '${items.length}', Icons.work_history_rounded, AppTheme.primaryBrown, isDark),
        const SizedBox(width: 10),
        _statCard('Praktik', '${items.where((e) => e.category == 'Praktik').length}', Icons.build_rounded, AppTheme.primaryBrown, isDark),
        const SizedBox(width: 10),
        _statCard('Proyek', '${items.where((e) => e.category == 'Proyek').length}', Icons.account_tree_rounded, AppTheme.accentAmber, isDark),
      ],
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? Colors.white.withOpacity(0.08) : AppTheme.borderCream,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(
                color: isDark ? Colors.white : AppTheme.textDark,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips(bool isDark) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _categories.map((category) {
          final isSelected = _selectedCategory == category;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedCategory = category;
                });
              },
              selectedColor: AppTheme.primaryBrown,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : (isDark ? Colors.white : AppTheme.textDark),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 11.5,
              ),
              backgroundColor: isDark ? const Color(0xFF241C17) : AppTheme.surfaceCream,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isSelected ? AppTheme.primaryBrown : AppTheme.borderCream,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPortfolioList(List<_PortfolioItem> filteredItems, bool isDark) {
    if (filteredItems.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('Belum ada karya dalam kategori ini.', style: TextStyle(color: AppTheme.textMuted)),
        ),
      );
    }

    return Column(
      children: filteredItems.map((item) => _buildPortfolioCard(item, isDark)).toList(),
    );
  }

  Widget _buildPortfolioCard(_PortfolioItem item, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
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
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.brownTint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(item.icon, color: AppTheme.primaryBrown, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: TextStyle(
                        color: isDark ? Colors.white : AppTheme.textDark,
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.date,
                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.brownTint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  item.category,
                  style: const TextStyle(
                    color: AppTheme.primaryBrown,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            item.description,
            style: const TextStyle(
              color: AppTheme.textMuted,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2E241E) : AppTheme.surfaceCream,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '# ${item.tag}',
              style: TextStyle(color: isDark ? Colors.white70 : AppTheme.textDark, fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddWorkDialog() {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String category = 'Praktik';

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Text('Tambah Karya Baru', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(hintText: 'Judul Karya'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: category,
                items: ['Praktik', 'Proyek', 'Tugas']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setDialogState(() => category = val);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(hintText: 'Deskripsi karya...'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogCtx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () {
                final title = titleCtrl.text.trim();
                final desc = descCtrl.text.trim();
                if (title.isNotEmpty) {
                  Navigator.pop(dialogCtx);
                  _savePortfolioToFirestore(
                    title,
                    category,
                    desc.isEmpty ? 'Dokumentasi karya.' : desc,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBrown,
                foregroundColor: Colors.white,
              ),
              child: const Text('Simpan Ke Cloud'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PortfolioItem {
  final String id;
  final String title;
  final String category;
  final String description;
  final String date;
  final IconData icon;
  final Color color;
  final String tag;

  _PortfolioItem({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.date,
    required this.icon,
    required this.color,
    required this.tag,
  });
}
