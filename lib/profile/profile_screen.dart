import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'settings_screen.dart';
import 'edit_profile_screen.dart';
import 'help_support_screen.dart';
import 'about_app_screen.dart';
import '../progres/progres_screen.dart';
import '../services/localization_service.dart';
import '../services/progress_service.dart';
import '../services/settings_service.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  final String username;
  final String role;

  const ProfileScreen({
    super.key,
    required this.username,
    required this.role,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileData {
  final int overall;
  final int modulesDone;
  final int streak;
  final List<_Badge> badges;

  const _ProfileData({
    required this.overall,
    required this.modulesDone,
    required this.streak,
    required this.badges,
  });

  int get unlocked => badges.where((b) => b.unlocked).length;
}

class _Badge {
  final String label;
  final String hint;
  final IconData icon;
  final Color color;
  final bool unlocked;

  const _Badge(this.label, this.hint, this.icon, this.color, this.unlocked);
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color _brown = Color(0xFFAD8B73);
  static const Color _brownDeep = Color(0xFF8E6F5B);
  static const Color _brownLight = Color(0xFFC9A68C);

  late Future<_ProfileData> _data;

  bool get _en => localizationService.isEnglish;
  bool get _dark => Theme.of(context).brightness == Brightness.dark;
  bool get _isTeacher => widget.role.toLowerCase() == 'guru';
  Color get _ink =>
      Theme.of(context).textTheme.bodyLarge?.color ?? AppTheme.textDark;
  Color get _muted =>
      Theme.of(context).textTheme.bodySmall?.color ?? AppTheme.textMuted;

  @override
  void initState() {
    super.initState();
    _data = _loadData();
  }

  Future<void> _refresh() async {
    setState(() => _data = _loadData());
    await _data;
  }

  Future<void> _go(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    if (mounted) setState(() => _data = _loadData());
  }

  Future<_ProfileData> _loadData() async {
    final svc = ProgressService();
    final overall = await svc.getOverallProgress();

    final mods = <String, int>{};
    for (final id in ProgressService.modules) {
      mods[id] = await svc.getModuleProgress(id);
    }
    final modulesDone = mods.values.where((p) => p >= 100).length;

    final streak = await SettingsService().getStreak();
    final activities = await svc.getRecentActivities();
    final didLab = activities.any((a) => a['type'] == 'simulasi');

    final badges = <_Badge>[
      _Badge(
        'Network Beginner',
        _en ? 'Start Basic Networks' : 'Mulai modul Dasar Jaringan',
        Icons.lan_rounded,
        _brown,
        (mods['dasar_jaringan'] ?? 0) > 0,
      ),
      _Badge(
        'First Lesson',
        _en ? 'Finish any activity' : 'Selesaikan satu aktivitas',
        Icons.school_rounded,
        const Color(0xFF2E7D32),
        overall > 0,
      ),
      _Badge(
        'Subnet Master',
        _en ? 'Complete IP Address' : 'Tamatkan modul IP Address',
        Icons.calculate_rounded,
        const Color(0xFFE65100),
        (mods['ip_address'] ?? 0) >= 100,
      ),
      _Badge(
        'Lab Explorer',
        _en ? 'Finish a lab simulation' : 'Selesaikan simulasi lab',
        Icons.science_rounded,
        const Color(0xFF7B1FA2),
        didLab,
      ),
      _Badge(
        '7 Day Streak',
        _en ? 'Study 7 days in a row' : 'Belajar 7 hari beruntun',
        Icons.local_fire_department_rounded,
        const Color(0xFFD32F2F),
        streak >= 7,
      ),
    ];

    return _ProfileData(
      overall: overall,
      modulesDone: modulesDone,
      streak: streak,
      badges: badges,
    );
  }

  BoxDecoration _cardDecoration(double radius) {
    return BoxDecoration(
      color: Theme.of(context).cardColor,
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
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: localizationService,
      builder: (context, child) {
        final user = FirebaseAuth.instance.currentUser;
        final email = user?.email ?? 'No Email';

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: RefreshIndicator(
            color: _brown,
            onRefresh: _refresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(user, email),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!_isTeacher) ...[
                          _buildStats(),
                          const SizedBox(height: 22),
                        ],
                        _buildTeacherAwards(),
                        if (!_isTeacher) ...[
                          _buildAchievements(),
                          const SizedBox(height: 22),
                        ],
                        _sectionTitle(_en ? 'Account' : 'Akun'),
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

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _ink),
    );
  }

  // ---------------------------------------------------------------------------
  // Header
  // ---------------------------------------------------------------------------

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

  Widget _buildHeader(User? user, String email) {
    const radius = BorderRadius.vertical(bottom: Radius.circular(34));
    final name = widget.username.trim();
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    final photoUrl = user?.photoURL;
    final roleText = widget.role.isEmpty
        ? (_en ? 'Student' : 'Siswa')
        : widget.role[0].toUpperCase() + widget.role.substring(1);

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
            Positioned(top: -50, right: -40, child: _bubble(170, 0.10)),
            Positioned(top: 120, left: -60, child: _bubble(130, 0.07)),
            Positioned(bottom: -40, right: 50, child: _bubble(100, 0.08)),
            SafeArea(
              bottom: false,
              child: SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                    GestureDetector(
                      onTap: () => _go(EditProfileScreen(
                        username: widget.username,
                        role: widget.role,
                      )),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.35),
                            ),
                            child: CircleAvatar(
                              radius: 48,
                              backgroundColor: Colors.white,
                              backgroundImage:
                                  photoUrl != null ? NetworkImage(photoUrl) : null,
                              child: photoUrl == null
                                  ? Text(
                                      initial,
                                      style: const TextStyle(
                                        fontSize: 40,
                                        fontWeight: FontWeight.w800,
                                        color: _brownDeep,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                          Positioned(
                            bottom: 2,
                            right: 2,
                            child: Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: Colors.orange,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                              child: const Icon(Icons.edit_rounded,
                                  size: 15, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      name.isEmpty ? 'Netropia' : name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      email,
                      style: const TextStyle(color: Colors.white70, fontSize: 13.5),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withOpacity(0.35)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _isTeacher
                                ? Icons.workspace_premium_rounded
                                : Icons.school_rounded,
                            size: 15,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            roleText,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 44,
                      child: ElevatedButton.icon(
                        onPressed: () => _go(EditProfileScreen(
                          username: widget.username,
                          role: widget.role,
                        )),
                        icon: const Icon(Icons.edit_rounded, size: 18),
                        label: Text(
                          localizationService.translate('edit_profile'),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: _brownDeep,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 26),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

  // ---------------------------------------------------------------------------
  // Statistik (data asli)
  // ---------------------------------------------------------------------------

  Widget _buildStats() {
    return FutureBuilder<_ProfileData>(
      future: _data,
      builder: (context, snapshot) {
        final d = snapshot.data;
        final total = ProgressService.modules.length;

        return Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 6),
          decoration: _cardDecoration(22),
          child: Row(
            children: [
              _statItem(Icons.trending_up_rounded, const Color(0xFF2E7D32),
                  '${d?.overall ?? 0}%', _en ? 'Progress' : 'Progres'),
              _statDivider(),
              _statItem(Icons.task_alt_rounded, const Color(0xFF0277BD),
                  '${d?.modulesDone ?? 0}/$total', _en ? 'Modules' : 'Modul'),
              _statDivider(),
              _statItem(Icons.local_fire_department_rounded, Colors.orange.shade700,
                  '${d?.streak ?? 1}', _en ? 'Streak' : 'Streak'),
              _statDivider(),
              _statItem(Icons.emoji_events_rounded, const Color(0xFF7B1FA2),
                  '${d?.unlocked ?? 0}/5', _en ? 'Badges' : 'Lencana'),
            ],
          ),
        );
      },
    );
  }

  Widget _statItem(IconData icon, Color color, String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(_dark ? 0.2 : 0.13),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: _ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 11.5, color: _muted)),
        ],
      ),
    );
  }

  Widget _statDivider() {
    return Container(height: 46, width: 1, color: _muted.withOpacity(0.18));
  }

  // ---------------------------------------------------------------------------
  // Pencapaian (dihitung dari progres asli)
  // ---------------------------------------------------------------------------

  Widget _buildAchievements() {
    return FutureBuilder<_ProfileData>(
      future: _data,
      builder: (context, snapshot) {
        final d = snapshot.data;
        final badges = d?.badges ?? const <_Badge>[];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _sectionTitle(localizationService.translate('achievements')),
                Text(
                  '${d?.unlocked ?? 0}/${badges.isEmpty ? 5 : badges.length}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: _brown,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 142,
              child: ListView.separated(
                padding: EdgeInsets.zero,
                scrollDirection: Axis.horizontal,
                itemCount: badges.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, i) => _badgeCard(badges[i]),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _badgeCard(_Badge b) {
    final on = b.unlocked;
    return Container(
      width: 118,
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 10),
      decoration: BoxDecoration(
        color: on
            ? Theme.of(context).cardColor
            : _muted.withOpacity(_dark ? 0.12 : 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: on ? b.color.withOpacity(0.45) : Colors.transparent,
          width: 1.5,
        ),
        boxShadow: on
            ? [
                BoxShadow(
                  color: b.color.withOpacity(0.16),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Column(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: on ? b.color.withOpacity(0.15) : Colors.transparent,
            ),
            child: Icon(
              on ? b.icon : Icons.lock_outline_rounded,
              color: on ? b.color : _muted.withOpacity(0.7),
              size: 26,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            b.label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: on ? _ink : _muted,
            ),
          ),
          const SizedBox(height: 3),
          Expanded(
            child: Text(
              on ? (_en ? 'Unlocked' : 'Terbuka') : b.hint,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                height: 1.25,
                fontWeight: on ? FontWeight.w700 : FontWeight.w400,
                color: on ? b.color : _muted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Menu akun
  // ---------------------------------------------------------------------------

  Widget _buildMenu() {
    final items = <List<dynamic>>[
      [
        Icons.person_outline_rounded,
        const Color(0xFFAD8B73),
        localizationService.translate('edit_profile'),
        () => _go(EditProfileScreen(
              username: widget.username,
              role: widget.role,
            )),
      ],
      [
        Icons.trending_up_rounded,
        const Color(0xFF2E7D32),
        localizationService.translate('learning_progress'),
        () => _go(const ProgresScreen()),
      ],
      [
        Icons.settings_outlined,
        const Color(0xFF0277BD),
        localizationService.translate('settings'),
        () => _go(const SettingsScreen()),
      ],
      [
        Icons.help_outline_rounded,
        const Color(0xFFE65100),
        localizationService.translate('help'),
        () => _go(const HelpSupportScreen()),
      ],
      [
        Icons.info_outline_rounded,
        const Color(0xFF7B1FA2),
        localizationService.translate('about_netropia'),
        () => _go(const AboutAppScreen()),
      ],
    ];

    return Container(
      decoration: _cardDecoration(22),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            _menuItem(
              items[i][0] as IconData,
              items[i][1] as Color,
              items[i][2] as String,
              items[i][3] as VoidCallback,
              first: i == 0,
              last: i == items.length - 1,
            ),
            if (i < items.length - 1)
              Divider(
                height: 1,
                indent: 68,
                endIndent: 16,
                color: _muted.withOpacity(0.15),
              ),
          ],
        ],
      ),
    );
  }

  Widget _menuItem(
    IconData icon,
    Color color,
    String title,
    VoidCallback onTap, {
    required bool first,
    required bool last,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(first ? 22 : 0),
        bottom: Radius.circular(last ? 22 : 0),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withOpacity(_dark ? 0.2 : 0.13),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 21),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 22, color: _muted),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Apresiasi dari guru (logika Firestore tidak berubah)
  // ---------------------------------------------------------------------------

  Widget _buildTeacherAwards() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const SizedBox.shrink();

    return StreamBuilder<DocumentSnapshot>(
      stream:
          FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final data = snapshot.data?.data() as Map<String, dynamic>?;
        final awards = (data?['awards'] as List<dynamic>?) ?? [];
        if (awards.isEmpty) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.only(bottom: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle(_en ? 'Stars from your teacher' : 'Bintang dari guru'),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
                decoration: BoxDecoration(
                  color: _dark
                      ? Colors.amber.withOpacity(0.12)
                      : const Color(0xFFFFF4D6),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: Colors.amber.shade300),
                ),
                child: Column(
                  children: awards.map((award) {
                    final badge =
                        award['badge']?.toString() ?? '⭐ Bintang Apresiasi';
                    final guruName = award['guruName']?.toString() ?? 'Guru';
                    final catatan = award['catatan']?.toString() ?? '';

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Colors.amber,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.star_rounded,
                                color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  badge,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                    color: _dark
                                        ? Colors.amber.shade200
                                        : const Color(0xFF5C3D2E),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Diberikan oleh: $guruName',
                                  style: TextStyle(fontSize: 11.5, color: _muted),
                                ),
                                if (catatan.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    '"$catatan"',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontStyle: FontStyle.italic,
                                      height: 1.4,
                                      color: _dark ? Colors.white70 : Colors.black87,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
