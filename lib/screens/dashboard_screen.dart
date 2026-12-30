import 'package:login_firebase/widgets/glass_controls.dart';

import 'tracker_screen.dart';

import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:login_firebase/auth_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:login_firebase/api/api_service.dart';
import 'package:login_firebase/fcm_token_card.dart';
import 'package:login_firebase/models/user_profile.dart';
import 'package:login_firebase/notification_service.dart';
import 'package:login_firebase/presence_service.dart';
import 'package:login_firebase/screens/chat_list_screen.dart';
import 'package:login_firebase/screens/inbox_screen.dart';
import 'package:login_firebase/screens/profile_screen.dart';
import 'package:login_firebase/theme/app_theme.dart';
import 'package:login_firebase/widgets/dashboard_glass_dock.dart';
import 'package:login_firebase/widgets/persistent_slide_pages.dart';

/// Dashboard setelah login (pengganti UserInfoScreen di materi 7).
class DashboardScreen extends StatefulWidget {
  final User user;

  const DashboardScreen({super.key, required this.user});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<UserProfile> _profileFuture;
  int _unread = 0;
  int _unreadChats = 0;
  StreamSubscription? _messageSub;
  int _page = 0;
  bool _tracking = false;

  @override
  void initState() {
    super.initState();
    _profileFuture = _syncWithBackend();
    _messageSub = NotificationService.onForegroundMessage.listen((msg) {
      final type = msg.data['type'];
      if (type == 'chat' || type == 'chat_read') {
        _loadUnreadChats();
      } else {
        _loadUnread();
      }
    });
  }

  @override
  void dispose() {
    _messageSub?.cancel();
    super.dispose();
  }

  Future<UserProfile> _syncWithBackend() async {
    final profile = await ApiService.login();
    PresenceService.instance.onlineAfterLogin();
    // Daftarkan device & muat badge di background agar Dashboard langsung tampil
    _registerDeviceInBackground();
    _loadUnread();
    _loadUnreadChats();
    return profile;
  }

  Future<void> _registerDeviceInBackground() async {
    try {
      final token = await NotificationService.getToken().timeout(
        const Duration(seconds: 8),
        onTimeout: () => null,
      );
      if (token != null) await ApiService.registerDevice(token);
    } on ApiException catch (e) {
      debugPrint('[API] Gagal mendaftarkan device: $e');
    } catch (e) {
      debugPrint('[API] Error register device: $e');
    }
  }

  Future<void> _loadUnread() async {
    try {
      final page = await ApiService.getNotifications(unreadOnly: true);
      if (mounted) setState(() => _unread = page.unreadCount);
    } on ApiException catch (e) {
      debugPrint('[API] Gagal memuat jumlah belum dibaca: $e');
    }
  }

  Future<void> _loadUnreadChats() async {
    try {
      final list = await ApiService.getChats();
      if (mounted) setState(() => _unreadChats = list.totalUnread);
    } on ApiException catch (e) {
      debugPrint('[API] Gagal memuat jumlah chat belum dibaca: $e');
    }
  }

  Future<void> _go(int page) async {
    if (!mounted || page == _page) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _page = page);
    unawaited(_loadUnread());
    unawaited(_loadUnreadChats());
  }

  void _goHome() => unawaited(_go(0));

  void _retry() {
    setState(() {
      _profileFuture = _syncWithBackend();
    });
  }

  Future<void> _logout() async {
    await PresenceService.instance.offline().timeout(
      const Duration(seconds: 3),
      onTimeout: () {},
    );
    try {
      final token = await NotificationService.getToken();
      if (token != null) await ApiService.unregisterDevice(token);
    } on ApiException catch (e) {
      debugPrint('[API] Gagal menghapus device: $e');
    }
    await AuthService.signOut();
  }

  Future<void> _openProfile(UserProfile profile) async {
    final updated = await Navigator.push<UserProfile>(
      context,
      MaterialPageRoute(builder: (_) => ProfileScreen(profile: profile)),
    );
    if (updated != null) {
      setState(() {
        _profileFuture = Future.value(updated);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = switch (_page) {
      1 => 0,
      3 => 2,
      _ => 1,
    };
    return PopScope(
      canPop: _page == 0 && !_tracking,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_page != 0) {
          _goHome();
        } else if (_tracking) {
          unawaited(_go(2));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Hentikan rekaman sebelum keluar.')),
          );
        }
      },
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            PersistentSlidePages(
              index: _page,
              pages: [
                _dashboardPage(context),
                ChatListScreen(
                  onBack: _goHome,
                  active: _page == 1,
                  bottomClearance: DashboardGlassDock.scrollClearance,
                ),
                TrackerScreen(
                  uid: widget.user.uid,
                  onBack: _goHome,
                  bottomClearance: DashboardGlassDock.scrollClearance,
                  onRecordingChanged: (active) {
                    if (mounted) setState(() => _tracking = active);
                  },
                ),
                InboxScreen(
                  onBack: _goHome,
                  active: _page == 3,
                  bottomClearance: DashboardGlassDock.scrollClearance,
                  onUnreadChanged: (count) {
                    if (mounted) setState(() => _unread = count);
                  },
                ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                child: Center(
                  child: DashboardGlassDock(
                    selectedIndex: selected,
                    unreadChats: _unreadChats,
                    unreadInbox: _unread,
                    onChat: () => _go(1),
                    onTracker: () => _go(2),
                    onInbox: () => _go(3),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dashboardPage(BuildContext context) {
    final c = context.dc;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          const ThemeToggleButton(),
          AppGlassAction.icon(
            icon: Icon(Icons.logout_rounded, color: c.danger),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: FutureBuilder<UserProfile>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CupertinoActivityIndicator(radius: 13, color: c.faint),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: DCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: c.dangerSoft,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.cloud_off_rounded,
                          size: 28,
                          color: c.danger,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Gagal terhubung ke server',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: c.ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        snapshot.error.toString(),
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: c.muted),
                      ),
                      const SizedBox(height: 18),
                      AppGlassAction.filledIcon(
                        onPressed: _retry,
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
          return RefreshIndicator(
            color: c.accent,
            backgroundColor: c.surface,
            onRefresh: () async {
              _retry();
              await _profileFuture;
            },
            child: _buildProfile(snapshot.data!),
          );
        },
      ),
    );
  }

  Widget _buildProfile(UserProfile p) {
    final c = context.dc;
    final photo = p.photoUrl ?? widget.user.photoURL;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        DashboardGlassDock.scrollClearance +
            MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        // ── Kartu profil ala Discord: banner + avatar menimpa banner ──
        DCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 128,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 84,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF5865F2), Color(0xFF0B6CF2)],
                        ),
                      ),
                      // Pola kotak-kotak: putih di dark mode, hitam di light mode
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: _GridPainter(
                          color: context.isDark ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 16,
                      top: 40,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: c.surface,
                          shape: BoxShape.circle,
                        ),
                        child: Stack(
                          children: [
                            CircleAvatar(
                              radius: 38,
                              backgroundColor: c.surfaceAlt,
                              backgroundImage: photo != null
                                  ? NetworkImage(photo)
                                  : const AssetImage(
                                      'assets/images/profile_biru.jpg',
                                    ) as ImageProvider,
                            ),
                            // Status online
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: c.success,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: c.surface,
                                    width: 4,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(right: 12, top: 94, child: _RoleChip(p.role)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.displayName,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: c.ink,
                        letterSpacing: -0.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      p.email,
                      style: TextStyle(fontSize: 14, color: c.muted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: AppGlassAction.filledIcon(
                        onPressed: () => _openProfile(p),
                        icon: const Icon(Icons.edit_rounded, size: 18),
                        label: const Text('Edit Profil'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(42),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ── Banner profil belum lengkap ──
        if (!p.isComplete) ...[
          const SizedBox(height: 12),
          DCard(
            onTap: () => _openProfile(p),
            color: c.warningSoft,
            borderColor: c.warning.withValues(alpha: 0.45),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(Icons.info_rounded, color: c.warning, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Lengkapi profil Anda',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: c.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'NIM dan Program Studi belum diisi',
                        style: TextStyle(fontSize: 12.5, color: c.muted),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: c.warning),
              ],
            ),
          ),
        ],

        const SizedBox(height: 20),
        SectionLabel(
          'Informasi Akun',
          trailing: GestureDetector(
            onTap: () => _openProfile(p),
            child: Text(
              'Ubah',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: c.accent,
              ),
            ),
          ),
        ),

        // ── Informasi akun (grouped list ala settings Discord) ──
        DCard(
          child: Column(
            children: [
              _infoRow(Icons.badge_rounded, 'NIM', p.nim),
              Divider(height: 1, indent: 52, color: c.border),
              _infoRow(Icons.school_rounded, 'Program Studi', p.prodi),
              Divider(height: 1, indent: 52, color: c.border),
              _infoRow(
                Icons.calendar_month_rounded,
                'Angkatan',
                p.angkatan?.toString(),
              ),
              Divider(height: 1, indent: 52, color: c.border),
              _infoRow(Icons.phone_rounded, 'No. HP', p.phone),
            ],
          ),
        ),

        const SizedBox(height: 20),
        const SectionLabel('Lanjutan'),

        // ── Info teknis FCM ──
        DCard(
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 2,
              ),
              childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              iconColor: c.muted,
              collapsedIconColor: c.faint,
              leading: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: c.surfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.key_rounded, size: 18, color: c.muted),
              ),
              title: Text(
                'Info teknis: FCM Token',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: c.ink,
                ),
              ),
              children: const [FcmTokenCard()],
            ),
          ),
        ),
      ],
    );
  }

  Widget _infoRow(IconData icon, String label, String? value) {
    final c = context.dc;
    final hasVal = value != null && value.trim().isNotEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: c.surfaceAlt,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 15, color: c.muted),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: c.ink,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              hasVal ? value : 'Belum diisi',
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 14,
                fontWeight: hasVal ? FontWeight.w600 : FontWeight.w400,
                color: hasVal ? c.muted : c.faint,
                fontStyle: hasVal ? FontStyle.normal : FontStyle.italic,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleChip extends StatelessWidget {
  final String role;
  const _RoleChip(this.role);

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.surfaceAlt,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            role.toUpperCase(),
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
              color: c.ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// Grid kotak-kotak tipis untuk banner profil.
class _GridPainter extends CustomPainter {
  final Color color;
  static const double cell = 16;

  _GridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.22)
      ..strokeWidth = 1;

    for (double x = 0; x <= size.width; x += cell) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += cell) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => old.color != color;
}
