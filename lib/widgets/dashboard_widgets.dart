import 'package:flutter/material.dart';
import '../materi/dasar_jaringan/dasar_jaringan_screen.dart';
import '../materi/ip_address/ip_address_screen.dart';
import '../materi/k3/k3_screen.dart';
import '../materi/kabel_jaringan/kabel_jaringan_screen.dart';
import '../materi/komponen_komputer/komponen_komputer_screen.dart';
import '../materi/perangkat_jaringan/perangkat_jaringan_screen.dart';
import '../services/localization_service.dart';
import '../theme/app_theme.dart';
import 'home_effects.dart';

/// Label Seksi Dasbor dengan indikator garis cokelat
Widget buildDashboardSectionLabel(BuildContext context, String text, int index) {
  return FadeSlideIn(
    delay: Duration(milliseconds: 380 + index * 90),
    offset: const Offset(-20, 0),
    child: Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: const Color(0xFFAD8B73),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.2,
            color: Theme.of(context).textTheme.titleLarge?.color,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            height: 1,
            color: const Color(0xFFAD8B73).withOpacity(0.18),
          ),
        ),
      ],
    ),
  );
}

/// Banner Utama Pembelajaran TKJ
Widget buildDashboardHeroBanner(BuildContext context, VoidCallback onOpenMateri) {
  return AnimatedHeroCard(
    colors: const [
      Color(0xFFAD8B73),
      Color(0xFF8E6F5B),
    ],
    borderRadius: 22,
    padding: const EdgeInsets.all(18),
    shadowColor: const Color(0xFFAD8B73),
    shadowOpacity: 0.35,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            '6 MODUL UTAMA • PEMBELAJARAN TKJ',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.0,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.20),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Floating(
                amplitude: 3,
                child: Icon(
                  Icons.school_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Materi Pembelajaran TKJ',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Pelajari konsep jaringan & perakitan PC',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: ElevatedButton.icon(
            onPressed: onOpenMateri,
            icon: const Icon(
              Icons.play_circle_fill_rounded,
              size: 20,
            ),
            label: const Text(
              'Materi Pembelajaran TKJ',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13.5,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFFAD8B73),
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
}

/// Model Gaya Warna Kartu Menu
class MenuCardStyle {
  final Color accent;
  final Color accentLight;
  final Color tint;

  const MenuCardStyle(this.accent, this.accentLight, this.tint);
}

const List<MenuCardStyle> kDashboardMenuStyles = [
  MenuCardStyle(Color(0xFFC75B3B), Color(0xFFE88A6B), Color(0xFFFCE4DC)),
  MenuCardStyle(Color(0xFFE09A22), Color(0xFFF2C262), Color(0xFFFDF0CF)),
  MenuCardStyle(Color(0xFFD4607E), Color(0xFFEE92A8), Color(0xFFFBE0E7)),
  MenuCardStyle(Color(0xFF8E5E9E), Color(0xFFB88BC6), Color(0xFFEFE1F3)),
  MenuCardStyle(Color(0xFF5E86B8), Color(0xFF8FB0D8), Color(0xFFE0EBF7)),
  MenuCardStyle(Color(0xFF7A5C48), Color(0xFFA88670), Color(0xFFEFE3DA)),
  MenuCardStyle(Color(0xFF6B63B5), Color(0xFF9A94D6), Color(0xFFE6E4F5)),
];

/// Kartu Unggulan E-Book Flipbook 3D
Widget buildDashboardFeaturedCard(
  BuildContext context, {
  required String title,
  required String subtitle,
  required IconData icon,
  required VoidCallback onTap,
  int index = 0,
}) {
  final st = kDashboardMenuStyles[index % kDashboardMenuStyles.length];
  final delay = Duration(milliseconds: 420 + index * 90);
  final bool isDark = Theme.of(context).brightness == Brightness.dark;

  return FadeSlideIn(
    delay: delay,
    offset: const Offset(0, 30),
    scaleFrom: 0.94,
    duration: const Duration(milliseconds: 650),
    child: PressScale(
      pressedScale: 0.97,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: isDark
                ? [
                    Color.alphaBlend(st.accent.withOpacity(0.10), Theme.of(context).cardColor),
                    Color.alphaBlend(st.accent.withOpacity(0.22), Theme.of(context).cardColor),
                  ]
                : [Colors.white, st.tint],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: st.accent.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: st.accent.withOpacity(0.2),
              blurRadius: 18,
              offset: const Offset(0, 9),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              splashColor: st.accent.withOpacity(0.15),
              highlightColor: st.accent.withOpacity(0.06),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    FadeSlideIn(
                      delay: delay + const Duration(milliseconds: 250),
                      offset: Offset.zero,
                      scaleFrom: 0.2,
                      curve: Curves.elasticOut,
                      duration: const Duration(milliseconds: 900),
                      child: Container(
                        width: 62,
                        height: 62,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: LinearGradient(
                            colors: [st.accentLight, st.accent],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: st.accent.withOpacity(0.4),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Icon(icon, color: Colors.white, size: 34),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: isDark ? Colors.white : const Color(0xFF4A3428),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              height: 1.25,
                              color: isDark ? Colors.white70 : const Color(0xFF8A7366),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [st.accentLight, st.accent],
                              ),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: st.accent.withValues(alpha: 0.35),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  localizationService.isEnglish ? 'Start reading' : 'Mulai membaca',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kartu Menu Grid Dasbor (2 Kolom)
Widget buildDashboardMenuCard(
  BuildContext context, {
  required String title,
  required String subtitle,
  required IconData icon,
  required Color iconColor,
  required Color backgroundColor,
  required VoidCallback onTap,
  int index = 0,
}) {
  final st = kDashboardMenuStyles[index % kDashboardMenuStyles.length];
  final delay = Duration(milliseconds: 450 + index * 90);
  final bool isDark = Theme.of(context).brightness == Brightness.dark;

  return FadeSlideIn(
    delay: delay,
    offset: const Offset(0, 28),
    scaleFrom: 0.93,
    duration: const Duration(milliseconds: 650),
    child: PressScale(
      pressedScale: 0.96,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            colors: isDark
                ? [
                    Color.alphaBlend(st.accent.withOpacity(0.08), Theme.of(context).cardColor),
                    Color.alphaBlend(st.accent.withOpacity(0.18), Theme.of(context).cardColor),
                  ]
                : [Colors.white, st.tint],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: st.accent.withOpacity(isDark ? 0.30 : 0.22),
          ),
          boxShadow: [
            BoxShadow(
              color: st.accent.withOpacity(0.14),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              splashColor: st.accent.withOpacity(0.15),
              highlightColor: st.accent.withOpacity(0.06),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        FadeSlideIn(
                          delay: delay + const Duration(milliseconds: 200),
                          offset: Offset.zero,
                          scaleFrom: 0.2,
                          curve: Curves.elasticOut,
                          duration: const Duration(milliseconds: 850),
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: LinearGradient(
                                colors: [st.accentLight, st.accent],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: st.accent.withOpacity(0.35),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(icon, color: Colors.white, size: 26),
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 18,
                          color: st.accent.withOpacity(0.55),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : const Color(0xFF4A3428),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.25,
                        color: isDark ? Colors.white70 : const Color(0xFF8A7366),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
