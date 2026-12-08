import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/progress_service.dart';
import '../services/settings_service.dart';
import '../services/notification_service.dart';
import '../services/localization_service.dart';
import '../theme/app_theme.dart';
import '../widgets/home_effects.dart';
import '../absensi/attendance_screen.dart';
import '../absensi/teacher_attendance_screen.dart';
import '../materi/materi_screen.dart';
import '../materi/ebook_list_screen.dart';
import '../kalkulator_subnet/subnet_calculator_screen.dart';
import '../peminjaman/borrowing_screen.dart';
import '../peminjaman/teacher_borrowing_screen.dart';
import '../devices_3d/device_3d_list_screen.dart';
import '../project/project_screen.dart';
import '../teacher/teacher_panel_screen.dart';
import 'notification_screen.dart';

class DashboardScreen extends StatefulWidget {
  final String username;
  final String role;

  const DashboardScreen({
    super.key,
    required this.username,
    required this.role,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _Learning {
  final int overall;
  final List<int> moduleProgress;
  final int currentIndex;
  final bool allDone;

  const _Learning({
    required this.overall,
    required this.moduleProgress,
    required this.currentIndex,
    required this.allDone,
  });

  int get doneCount => moduleProgress.where((p) => p >= 100).length;
}

class _MenuItem {
  final String label;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _MenuItem({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const Color _brown = Color(0xFFAD8B73);
  static const Color _brownDeep = Color(0xFF8E6F5B);
  static const Color _brownLight = Color(0xFFC9A68C);

  static const Map<String, String> _moduleTitles = {
    'k3': 'Materi',
    'komponen_komputer': 'Komponen Komputer',
    'perangkat_jaringan': 'Perangkat Jaringan',
    'dasar_jaringan': 'Dasar Jaringan',
    'ip_address': 'IP Address',
    'kabel_jaringan': 'Kabel Jaringan',
  };

  String _getModuleTitle(String id) {
    if (localizationService.isEnglish) {
      switch (id) {
        case 'k3':
          return 'Material';
        case 'komponen_komputer':
          return 'Computer Hardware';
        case 'perangkat_jaringan':
          return 'Network Devices';
        case 'dasar_jaringan':
          return 'Networking Basics';
        case 'ip_address':
          return 'IP Address & Subnetting';
        case 'kabel_jaringan':
          return 'Network Cabling';
        default:
          return id;
      }
    }
    return _moduleTitles[id] ?? id;
  }

  late Future<_Learning> _learning;
  late Future<int> _streak;
  late Future<int> _unread;
  // Dihitung sekali per pembukaan aplikasi (tidak ikut di-refresh).
  late final Future<int> _absent;

  bool get _isTeacher => widget.role.toLowerCase() == 'guru';
  bool get _en => localizationService.isEnglish;
  bool get _dark => Theme.of(context).brightness == Brightness.dark;
  Color get _card => Theme.of(context).cardColor;
  Color get _ink =>
      Theme.of(context).textTheme.bodyLarge?.color ?? AppTheme.textDark;
  Color get _muted =>
      Theme.of(context).textTheme.bodySmall?.color ?? AppTheme.textMuted;

  @override
  void initState() {
    super.initState();
    _absent = _loadAbsentDays();
    _load();
  }

  void _load() {
    _learning = _loadLearning();
    _streak = SettingsService().getStreak();
    _unread = NotificationService().getUnreadCount();
  }

  Future<void> _refresh() async {
    setState(_load);
    await _learning;
  }

  Future<_Learning> _loadLearning() async {
    final svc = ProgressService();
    final overall = await svc.getOverallProgress();
    final mods = <int>[];
    for (final id in ProgressService.modules) {
      mods.add(await svc.getModuleProgress(id));
    }
    var current = mods.indexWhere((p) => p < 100);
    final allDone = current == -1;
    if (allDone) current = mods.length - 1;
    return _Learning(
      overall: overall,
      moduleProgress: mods,
      currentIndex: current,
      allDone: allDone,
    );
  }

  // ---------------------------------------------------------------------------
  // Navigasi
  // ---------------------------------------------------------------------------

  Future<void> _go(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    if (mounted) setState(_load);
  }

  Future<void> _openByRole(
      Widget teacherPage, Widget studentPage, String tag) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final role = doc.data()?['role'];
      if (!mounted) return;
      await _go(role == 'guru' ? teacherPage : studentPage);
    } catch (e) {
      debugPrint('ERROR CEK ROLE $tag: $e');
    }
  }

  void _showStreakDialog(int streak) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Row(
          children: [
            const Icon(Icons.local_fire_department_rounded,
                color: Colors.orange, size: 28),
            const SizedBox(width: 8),
            Text(localizationService.translate('streak')),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$streak${localizationService.translate('streak_days')} 🔥',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              localizationService.translate('streak_desc'),
              style: const TextStyle(fontSize: 14, height: 1.4),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(localizationService.translate('close')),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: localizationService,
      builder: (context, _) {
        return Scaffold(
          body: RefreshIndicator(
            color: _brown,
            onRefresh: _refresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        if (_isTeacher) ...[
                          _buildTeacherMonitoring(),
                        ] else ...[
                          _buildAnnouncements(),
                        ],
                        // Guru: jarak setelah kartu monitoring. Siswa: jarak
                        // sudah dibawa pengumuman (hilang kalau tidak ada).
                        SizedBox(height: _isTeacher ? 20 : 0),
                        _sectionTitle(
                          _en ? 'Main menu' : 'Menu utama',
                        ),
                        const SizedBox(height: 12),
                        _buildMenu(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Header cokelat
  // ---------------------------------------------------------------------------

  Widget _buildHeader() {
    final name = widget.username.trim();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _dark
              ? const [Color(0xFF6E5646), Color(0xFF4A382D)]
              : const [_brownLight, _brownDeep],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(34)),
        boxShadow: [
          BoxShadow(
            color: _brownDeep.withOpacity(0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(34)),
        child: Stack(
          children: [
            // Lingkaran dekoratif supaya header tidak terasa kosong.
            Positioned(
              top: -50,
              right: -40,
              child: _bubble(170, 0.10),
            ),
            Positioned(
              top: 90,
              left: -60,
              child: _bubble(130, 0.07),
            ),
            Positioned(
              bottom: -40,
              right: 60,
              child: _bubble(100, 0.08),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.12),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.asset(
                                  'assets/icon/app_icon.png',
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              localizationService.translate('netropia'),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            _buildStreakPill(),
                            const SizedBox(width: 10),
                            _buildBell(),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'Halo, ${name.isEmpty ? 'Netropia' : name}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const WavingHand(fontSize: 23),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _en
                          ? 'Ready to learn new things today!'
                          : 'Semangat, hari baru untuk belajar!',
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _isTeacher ? _buildTeacherPanel() : _buildContinueLearning(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bubble(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(opacity),
      ),
    );
  }

  Widget _buildStreakPill() {
    return FutureBuilder<int>(
      future: _streak,
      builder: (context, snapshot) {
        final streak = snapshot.data ?? 1;
        return GestureDetector(
          onTap: () => _showStreakDialog(streak),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Pulse(
                  minScale: 0.94,
                  maxScale: 1.12,
                  child: Icon(Icons.local_fire_department_rounded,
                      color: Colors.orange, size: 19),
                ),
                const SizedBox(width: 4),
                Text(
                  '$streak',
                  style: const TextStyle(
                    color: Color(0xFF5C3D2E),
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBell() {
    return FutureBuilder<int>(
      future: _unread,
      builder: (context, snapshot) {
        final unread = snapshot.data ?? 0;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: Colors.white.withOpacity(0.2),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => _go(const NotificationScreen()),
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(Icons.notifications_none_rounded,
                      color: Colors.white, size: 23),
                ),
              ),
            ),
            if (unread > 0)
              Positioned(
                top: -3,
                right: -3,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 18),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _brownDeep, width: 1.5),
                  ),
                  child: Text(
                    unread > 9 ? '9+' : '$unread',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Kartu "Lanjutkan belajar" (siswa), di dalam header
  // ---------------------------------------------------------------------------

  Widget _buildContinueLearning() {
    return FutureBuilder<_Learning>(
      future: _learning,
      builder: (context, snapshot) {
        final data = snapshot.data;
        final ids = ProgressService.modules;
        final current = data?.currentIndex ?? 0;
        final allDone = data?.allDone ?? false;
        final modProgress =
            data == null ? 0 : data.moduleProgress[current];
        final started = (data?.overall ?? 0) > 0;
        final id = ids[current];

        final title = allDone
            ? (_en ? 'All modules completed' : 'Semua modul selesai')
            : _getModuleTitle(id);
        final subtitle = _en
            ? 'Module ${current + 1} of ${ids.length}'
            : 'Modul ${current + 1} dari ${ids.length}';
        final cta = !started
            ? (_en ? 'Start learning' : 'Mulai belajar')
            : localizationService.translate('continue_button');

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.18),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.38)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                localizationService.translate('continue_learning'),
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.menu_book_rounded,
                        color: _brownDeep, size: 29),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  CountUpText(
                    value: modProgress,
                    suffix: '%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: modProgress / 100.0,
                  minHeight: 8,
                  backgroundColor: Colors.white.withOpacity(0.28),
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: () => _go(const MateriScreen()),
                  icon: const Icon(Icons.play_circle_fill_rounded, size: 21),
                  label: Text(
                    cta,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: _brownDeep,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  BoxDecoration _cardDecoration(double radius) {
    return BoxDecoration(
      color: _card,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(_dark ? 0.2 : 0.06),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Pengumuman guru
  // ---------------------------------------------------------------------------

  Widget _buildAnnouncements() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('announcements').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const SizedBox.shrink();
        }

        final docs = List<QueryDocumentSnapshot>.from(snapshot.data!.docs);
        DateTime stamp(QueryDocumentSnapshot d) {
          final ts = (d.data() as Map<String, dynamic>)['createdAt'];
          return ts is Timestamp ? ts.toDate() : DateTime.now();
        }

        docs.sort((a, b) => stamp(b).compareTo(stamp(a)));
        final latest = docs.take(2).toList();

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 20),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          decoration: BoxDecoration(
            color: _dark
                ? Colors.amber.withOpacity(0.12)
                : const Color(0xFFFFF4D6),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.amber.shade300),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Colors.amber,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.campaign_rounded,
                        color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _en
                        ? 'Announcements from your teacher'
                        : 'Pengumuman dari guru',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: _dark
                          ? Colors.amber.shade200
                          : const Color(0xFF7A4B00),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              for (final doc in latest)
                _announcementItem(doc.data() as Map<String, dynamic>),
            ],
          ),
        );
      },
    );
  }

  Widget _announcementItem(Map<String, dynamic> data) {
    final body = (data['isi'] ?? '').toString();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            (data['judul'] ?? (_en ? 'Announcement' : 'Pengumuman')).toString(),
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: _dark ? Colors.white : Colors.black87,
            ),
          ),
          if (body.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              body,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.4,
                color: _dark ? Colors.white70 : Colors.grey.shade800,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Menu utama
  // ---------------------------------------------------------------------------

  Widget _buildMenu() {
    final items = <_MenuItem>[
      _MenuItem(
        label: localizationService.translate('study_materials'),
        subtitle: localizationService.translate('study_materials_desc'),
        icon: Icons.menu_book_rounded,
        color: const Color(0xFFAD8B73),
        onTap: () => _go(const EbookListScreen()),
      ),
      _MenuItem(
        label: localizationService.translate('device_3d'),
        subtitle: localizationService.translate('device_3d_desc'),
        icon: Icons.view_in_ar_rounded,
        color: const Color(0xFF00897B),
        onTap: () => _go(const Device3DListScreen()),
      ),
      _MenuItem(
        label: localizationService.translate('subnet_calculator'),
        subtitle: localizationService.translate('subnet_desc'),
        icon: Icons.calculate_rounded,
        color: const Color(0xFFE65100),
        onTap: () => _go(const SubnetCalculatorScreen()),
      ),
      _MenuItem(
        label: localizationService.translate('attendance'),
        subtitle: localizationService.translate('attendance_desc'),
        icon: Icons.fact_check_rounded,
        color: const Color(0xFF7B1FA2),
        onTap: () => _openByRole(
          const TeacherAttendanceScreen(),
          const AttendanceScreen(),
          'ABSENSI',
        ),
      ),
      _MenuItem(
        label: localizationService.translate('borrowing'),
        subtitle: _isTeacher
            ? (_en ? 'Manage tool borrowing' : 'Kelola peminjaman alat')
            : localizationService.translate('borrowing_desc'),
        icon: Icons.inventory_2_rounded,
        color: const Color(0xFF0277BD),
        onTap: () => _openByRole(
          const TeacherBorrowingScreen(),
          const BorrowingScreen(),
          'PEMINJAMAN',
        ),
      ),
      _MenuItem(
        label: localizationService.translate('project'),
        subtitle: localizationService.translate('project_desc'),
        icon: Icons.assignment_rounded,
        color: const Color(0xFF2E7D32),
        onTap: () => _go(const ProjectScreen()),
      ),
    ];

    return GridView(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        mainAxisExtent: 122,
      ),
      children: [for (final item in items) _menuCard(item)],
    );
  }

  Widget _menuCard(_MenuItem item) {
    return PressScale(
      pressedScale: 0.96,
      child: Container(
        decoration: _cardDecoration(20),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: item.onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: item.color.withOpacity(_dark ? 0.2 : 0.13),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(item.icon, color: item.color, size: 24),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        color: _ink,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Kartu bawah: api peliharaan. Makin lama tidak buka aplikasi, makin marah.
  // ---------------------------------------------------------------------------

  /// Selisih hari sejak aplikasi terakhir dibuka (disimpan per akun).
  Future<int> _loadAbsentDays() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';
      final lastKey = 'pet_last_open_$uid';
      final gapKey = 'pet_gap_$uid';

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final todayStr = '${today.year}-${today.month}-${today.day}';
      final last = prefs.getString(lastKey);

      // Dibuka lagi di hari yang sama: pakai suasana hati yang sudah ada.
      if (last == todayStr) return prefs.getInt(gapKey) ?? 0;

      var gap = 0;
      if (last != null) {
        final p = last.split('-').map(int.parse).toList();
        gap = today.difference(DateTime(p[0], p[1], p[2])).inDays;
        if (gap < 0) gap = 0;
      }
      await prefs.setString(lastKey, todayStr);
      await prefs.setInt(gapKey, gap);
      return gap;
    } catch (e) {
      debugPrint('ERROR HITUNG HARI ABSEN: $e');
      return 0;
    }
  }

  static const List<Color> _moodColors = [
    Color(0xFFFF9800),
    Color(0xFFFF8A00),
    Color(0xFFF4511E),
    Color(0xFFE53935),
    Color(0xFFB71C1C),
  ];

  String _petCaption(int mood, int gap) {
    if (_en) {
      switch (mood) {
        case 0:
          return 'Your flame is happy. Thanks for showing up!';
        case 1:
          return 'Your flame is a little upset. You skipped yesterday.';
        case 2:
          return 'Your flame is getting angry. 2 days gone!';
        case 3:
          return 'Your flame is angry! $gap days without a word.';
        default:
          return 'Your flame is furious! $gap days away from the app!!';
      }
    }
    switch (mood) {
      case 0:
        return 'Apinya senang. Makasih sudah rajin buka!';
      case 1:
        return 'Apinya agak kesal. Kemarin kamu tidak datang.';
      case 2:
        return 'Apinya mulai marah. 2 hari kamu menghilang!';
      case 3:
        return 'Apinya marah! $gap hari tanpa kabar.';
      default:
        return 'Apinya mengamuk! $gap hari kamu tidak buka aplikasi!!';
    }
  }

  Widget _buildPetCard() {
    return FutureBuilder<int>(
      future: _absent,
      builder: (context, absSnap) {
        final gap = absSnap.data ?? 0;
        final mood = gap <= 0
            ? 0
            : gap == 1
                ? 1
                : gap == 2
                    ? 2
                    : gap <= 4
                        ? 3
                        : 4;

        return FutureBuilder<_Learning>(
          future: _learning,
          builder: (context, snap) {
            final overall = snap.data?.overall ?? 0;
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: _cardDecoration(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        localizationService.translate('learning_progress'),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: _ink,
                        ),
                      ),
                      Text(
                        '$overall%',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: _brown,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _FirePet(mood: mood, color: _moodColors[mood]),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _en
                                  ? 'Keep improving your learning! Complete materials and practices to increase learning progress.'
                                  : 'Terus tingkatkan belajarmu! Selesaikan materi dan praktik untuk meningkatkan progress belajar.',
                              style: TextStyle(
                                fontSize: 12.5,
                                height: 1.45,
                                color: _muted,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _petCaption(mood, gap),
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.35,
                                fontWeight: FontWeight.w700,
                                color: _moodColors[mood],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Tampilan guru
  // ---------------------------------------------------------------------------

  Widget _buildTeacherPanel() {
    Widget panel(String tab) => TeacherPanelScreen(initialTab: tab);

    Widget group(String title, List<Widget> chips) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 10),
          GridView(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              mainAxisExtent: 46,
            ),
            children: chips,
          ),
        ],
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.38)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.admin_panel_settings_rounded,
                    color: _brownDeep, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _en ? 'Teacher Panel' : 'Panel Utama Guru',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _en ? 'TKJ learning & facility management hub' : 'Pusat kelola pembelajaran & fasilitas TKJ',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          group(_en ? 'Lessons' : 'Kelola pembelajaran', [
            _teacherChip(Icons.assignment_add, _en ? 'Manage Tasks' : 'Kelola Tugas', () => _go(panel('tugas'))),
            _teacherChip(Icons.quiz_rounded, _en ? 'Manage Quizzes' : 'Kelola Kuis', () => _go(panel('quiz'))),
            _teacherChip(Icons.note_add_rounded, _en ? 'Create Material' : 'Buat Materi', () => _go(panel('materi'))),
            _teacherChip(Icons.campaign_rounded, _en ? 'Announcements' : 'Pengumuman', () => _go(panel('pengumuman'))),
          ]),
          const SizedBox(height: 16),
          group(_en ? 'Class & lab' : 'Kelola kelas & lab TKJ', [
            _teacherChip(Icons.rate_review_rounded, _en ? 'Reviews & Reflection' : 'Ulasan & Refleksi', () => _go(panel('refleksi'))),
            _teacherChip(Icons.assessment_rounded, _en ? 'Gradebook & Feedback' : 'Rekap & Apresiasi', () => _go(panel('rekap'))),
            _teacherChip(Icons.qr_code_2_rounded, _en ? 'QR Attendance' : 'Absensi QR', () => _go(const TeacherAttendanceScreen())),
            _teacherChip(Icons.inventory_2_rounded, _en ? 'Tool Approvals' : 'Persetujuan Alat', () => _go(const TeacherBorrowingScreen())),
          ]),
        ],
      ),
    );
  }

  Widget _teacherChip(IconData icon, String label, VoidCallback onTap) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              Icon(icon, size: 18, color: _brownDeep),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2C2C2C),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTeacherMonitoring() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: _cardDecoration(20),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 4),
            child: Row(
              children: [
                const Icon(Icons.analytics_rounded, color: _brown, size: 22),
                const SizedBox(width: 8),
                Text(
                  _en ? 'Class monitoring' : 'Ringkasan monitoring kelas',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: _ink,
                  ),
                ),
              ],
            ),
          ),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('loans')
                .where('status', isEqualTo: 'menunggu')
                .snapshots(),
            builder: (context, snapshot) {
              final pending = snapshot.data?.docs.length ?? 0;
              return _monitorRow(
                icon: Icons.inventory_2_outlined,
                color:
                    pending > 0 ? Colors.orange.shade800 : Colors.green.shade700,
                title: 'Peminjaman alat menunggu',
                subtitle: pending > 0
                    ? '$pending pengajuan alat perlu disetujui'
                    : 'Tidak ada pengajuan baru',
                badge: pending > 0 ? '$pending baru' : null,
                onTap: () => _go(const TeacherBorrowingScreen()),
              );
            },
          ),
          Divider(
              height: 1,
              indent: 70,
              endIndent: 18,
              color: _muted.withOpacity(0.15)),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('reflections')
                .orderBy('createdAt', descending: true)
                .limit(10)
                .snapshots(),
            builder: (context, snapshot) {
              final docs = snapshot.data?.docs ?? [];
              final pending = docs.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                return (data['feedbackGuru']?.toString() ?? '').isEmpty;
              }).length;
              return _monitorRow(
                icon: Icons.rate_review_rounded,
                color: _brown,
                title: 'Refleksi belajar siswa',
                subtitle: pending > 0
                    ? '$pending refleksi belum ditanggapi'
                    : 'Semua refleksi sudah ditanggapi',
                badge: pending > 0 ? '$pending baru' : null,
                onTap: () =>
                    _go(const TeacherPanelScreen(initialTab: 'refleksi')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _monitorRow({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    String? badge,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.13),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: color, size: 21),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle, style: TextStyle(fontSize: 12, color: _muted)),
                ],
              ),
            ),
            if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              )
            else
              Icon(Icons.chevron_right_rounded, color: _muted, size: 22),
          ],
        ),
      ),
    );
  }
}

/// Api peliharaan dengan wajah. mood 0 = senang ... 4 = mengamuk.
class _FirePet extends StatefulWidget {
  final int mood;
  final Color color;

  const _FirePet({required this.mood, required this.color});

  @override
  State<_FirePet> createState() => _FirePetState();
}

class _FirePetState extends State<_FirePet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  static const List<int> _periodMs = [800, 1200, 900, 130, 75];

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _periodMs[widget.mood]),
    )..repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant _FirePet old) {
    super.didUpdateWidget(old);
    if (old.mood != widget.mood) {
      _c.duration = Duration(milliseconds: _periodMs[widget.mood]);
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    const double size = 86;
    final mood = widget.mood;

    return SizedBox(
      width: size + 8,
      height: size + 8,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = reduce ? 0.5 : _c.value;
          double dx = 0;
          double dy = 0;
          if (mood == 0) {
            dy = -4 * t;
          } else if (mood == 1) {
            dy = -1.5 * t;
          } else if (mood == 2) {
            dx = 1.5 * (t * 2 - 1);
          } else if (mood == 3) {
            dx = 2.5 * (t * 2 - 1);
          } else {
            dx = 4 * (t * 2 - 1);
          }

          return Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Transform.translate(
                offset: Offset(dx, dy),
                child: SizedBox(
                  width: size,
                  height: size,
                  child: Stack(
                    children: [
                      Icon(
                        Icons.local_fire_department_rounded,
                        size: size,
                        color: widget.color,
                      ),
                      Positioned.fill(
                        child: CustomPaint(painter: _FacePainter(mood)),
                      ),
                    ],
                  ),
                ),
              ),
              if (mood >= 3)
                const Positioned(
                  top: -2,
                  right: -4,
                  child: Text('💢', style: TextStyle(fontSize: 20)),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _FacePainter extends CustomPainter {
  final int mood;

  const _FacePainter(this.mood);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    const ink = Color(0xFF3B1F14);
    final white = Paint()..color = Colors.white;
    final dark = Paint()..color = ink;
    final stroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.036
      ..strokeCap = StrokeCap.round;

    final eyeY = w * 0.60;
    final eyeX = [w * 0.41, w * 0.59];

    // Mata
    if (mood == 0) {
      for (final x in eyeX) {
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(x, eyeY + w * 0.02),
            width: w * 0.11,
            height: w * 0.11,
          ),
          math.pi,
          math.pi,
          false,
          stroke,
        );
      }
    } else {
      final r = mood >= 3 ? w * 0.05 : w * 0.06;
      for (final x in eyeX) {
        canvas.drawCircle(Offset(x, eyeY), r, white);
        canvas.drawCircle(Offset(x, eyeY), r * 0.5, dark);
      }
    }

    // Alis: makin marah, makin miring ke tengah.
    if (mood >= 1) {
      const tilts = [0.0, 0.012, 0.035, 0.065, 0.09];
      final tilt = tilts[mood] * w;
      final y = eyeY - w * 0.09;
      canvas.drawLine(
        Offset(w * 0.33, y - tilt),
        Offset(w * 0.47, y + tilt),
        stroke,
      );
      canvas.drawLine(
        Offset(w * 0.53, y + tilt),
        Offset(w * 0.67, y - tilt),
        stroke,
      );
    }

    // Mulut
    final mouthY = w * 0.77;
    if (mood == 0) {
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(w * 0.5, mouthY - w * 0.03),
          width: w * 0.2,
          height: w * 0.14,
        ),
        0,
        math.pi,
        false,
        stroke,
      );
    } else if (mood == 1) {
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(w * 0.5, mouthY - w * 0.01),
          width: w * 0.12,
          height: w * 0.06,
        ),
        0,
        math.pi,
        false,
        stroke,
      );
    } else if (mood == 2) {
      canvas.drawLine(
        Offset(w * 0.44, mouthY),
        Offset(w * 0.56, mouthY),
        stroke,
      );
    } else {
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(w * 0.5, mouthY + w * 0.04),
          width: w * (mood == 4 ? 0.22 : 0.17),
          height: w * 0.12,
        ),
        math.pi,
        math.pi,
        false,
        stroke,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FacePainter old) => old.mood != mood;
}
