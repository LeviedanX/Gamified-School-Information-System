// ignore_for_file: deprecated_member_use, unused_field, unused_element_parameter, unnecessary_import, use_build_context_synchronously

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/data_provider.dart';
// [IMPORTANT] Import SettingsProvider
import '../../providers/settings_provider.dart';

import '../../models/siswa.dart';
import '../../models/jadwal.dart';
import 'rapor_screen.dart';
import 'grafik_screen.dart';
import '../common/pengumuman_view_screen.dart';

class SiswaDashboard extends StatefulWidget {
  const SiswaDashboard({super.key});

  @override
  State<SiswaDashboard> createState() => _SiswaDashboardState();
}

class _SiswaDashboardState extends State<SiswaDashboard>
    with TickerProviderStateMixin {
  // --- CONTROLLERS ---
  late AnimationController _bootController;
  late AnimationController _uiEntranceController;

  // --- STATE VARS ---
  Siswa? _siswa;
  bool _isBooting = true;
  final List<String> _terminalLogs = [];
  double _loadingProgress = 0.0;

  // --- CONSTANTS ---
  final Color _primaryNeon = const Color(0xFFd946ef); // Purple
  final Color _secondaryNeon = const Color(0xFF00e5ff); // Cyan
  final Color _bgVoid = const Color(0xFF05000a);

  @override
  void initState() {
    super.initState();
    _bootController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _uiEntranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Load User Data (Independent from animation)
    _loadSiswaProfile();

    // [MODIFICATION] Check Settings Provider before running Boot Sequence
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final settings = context.read<SettingsProvider>();

      if (settings.enableBootSequence) {
        _runBootSequence();
      } else {
        // If Boot Sequence is disabled, directly enter the UI
        if (mounted) {
          setState(() => _isBooting = false);
          _uiEntranceController.forward();
        }
      }
    });
  }

  @override
  void dispose() {
    _bootController.dispose();
    _uiEntranceController.dispose();
    super.dispose();
  }

  Future<void> _loadSiswaProfile() async {
    final auth = context.read<AuthProvider>();
    final prov = context.read<DataProvider>();

    if (auth.user?.refId != null) {
      final s = await prov.getSiswaProfile(auth.user!.refId!);
      if (mounted) setState(() => _siswa = s);
    }
  }

  Future<void> _runBootSequence() async {
    // Reset state
    setState(() {
      _loadingProgress = 0.0;
      _terminalLogs.clear();
    });

    final logs = [
      "STUDENT PROTOCOL INITIALIZATION...",
      "CONNECTING TO SCHOOL DATABASE...",
      "VERIFYING USER ID...",
      "LOADING ACADEMIC DATA...",
      "SYNCHRONIZING SCHEDULE...",
      "ACCESS GRANTED.",
      "HAPPY LEARNING.",
    ];

    Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (mounted) {
        setState(() {
          _loadingProgress += 0.025; // Slightly faster
          if (_loadingProgress >= 1.0) {
            _loadingProgress = 1.0;
            timer.cancel();
          }
        });
      } else {
        timer.cancel();
      }
    });

    for (String log in logs) {
      await Future.delayed(
        Duration(milliseconds: math.Random().nextInt(200) + 100),
      );
      if (mounted) {
        setState(() {
          _terminalLogs.insert(0, "> $log");
        });
        HapticFeedback.lightImpact();
      }
    }

    await Future.delayed(const Duration(milliseconds: 600));
    if (mounted) {
      setState(() {
        _isBooting = false;
      });
      _uiEntranceController.forward();
    }
  }

  void _navigateWithTransition(Widget page) {
    HapticFeedback.mediumImpact();
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(
                begin: 0.9,
                end: 1.0,
              ).chain(CurveTween(curve: Curves.easeOutExpo)).animate(animation),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  void _showLogoutModal(AuthProvider auth) {
    showDialog(
      context: context,
      builder: (ctx) => _CyberDialog(
        title: "NOTICE",
        content: "Still want to logout?",
        confirmText: "LOGOUT",
        onConfirm: () {
          Navigator.pop(ctx);
          auth.logout();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final prov = context.read<DataProvider>();
    final userEmail = auth.user?.email ?? "UNKNOWN STUDENT";

    // [MODIFICATION] Read Settings so UI updates in real-time
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      backgroundColor: _bgVoid,
      body: Stack(
        children: [
          // 1. Background Layers (Conditional)
          if (settings.enableStarWarp)
            const Positioned.fill(child: _WarpStarField()),

          if (settings.enableCrtEffect)
            const Positioned.fill(child: _CrtOverlay()),

          // 2. Boot Screen (Conditional)
          if (_isBooting && settings.enableBootSequence)
            Positioned.fill(child: _buildBootScreen()),

          // 3. Main Content
          if (!_isBooting)
            Positioned.fill(
              child: FadeTransition(
                opacity: _uiEntranceController,
                child: RefreshIndicator(
                  onRefresh: () async {
                    await _loadSiswaProfile();
                    HapticFeedback.mediumImpact();
                  },
                  color: _secondaryNeon,
                  backgroundColor: _bgVoid,
                  child: Center(
                    // [RESPONSIVE] ConstrainedBox for Desktop
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: CustomScrollView(
                        physics: const BouncingScrollPhysics(),
                        slivers: [
                          // Header
                          SliverSafeArea(
                            bottom: false,
                            sliver: SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  20,
                                  24,
                                  20,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildGlitchHeader("STUDENT"),
                                    const SizedBox(height: 8),
                                    Text(
                                      "ACADEMIC & LEARNING PORTAL",
                                      style: GoogleFonts.spaceMono(
                                        color: _secondaryNeon,
                                        fontSize: 12,
                                        letterSpacing: 3,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 30),

                                    // Profil Card
                                    if (_siswa != null)
                                      _buildGlassProfileCard(
                                        _siswa!,
                                        userEmail,
                                        auth,
                                      )
                                    else
                                      _buildLoadingCard(),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // --- MENU GRID ---
                          SliverPadding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            sliver: SliverGrid(
                              gridDelegate:
                                  const SliverGridDelegateWithMaxCrossAxisExtent(
                                    maxCrossAxisExtent: 400, // Ideal card width
                                    childAspectRatio:
                                        2.4, // Card width:height ratio
                                    crossAxisSpacing: 16,
                                    mainAxisSpacing: 16,
                                  ),
                              delegate: SliverChildBuilderDelegate((
                                context,
                                index,
                              ) {
                                final items = _buildMenuItems(context);
                                final item = items[index];
                                return _HoloMenuCard(
                                  item: item,
                                  onTap: () {
                                    if (_siswa == null) return;
                                    _navigateWithTransition(item['page']);
                                  },
                                );
                              }, childCount: _buildMenuItems(context).length),
                            ),
                          ),

                          // --- HEADER JADWAL ---
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                24,
                                40,
                                24,
                                16,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.calendar_month_outlined,
                                    color: Colors.white54,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    "LESSON SCHEDULE",
                                    style: GoogleFonts.spaceMono(
                                      color: Colors.white54,
                                      fontSize: 12,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // --- JADWAL STREAM ---
                          if (_siswa == null)
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: _primaryNeon,
                                ),
                              ),
                            )
                          else
                            StreamBuilder<List<Jadwal>>(
                              stream: prov.streamJadwalSiswa(_siswa!.kelas),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return SliverToBoxAdapter(
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        color: _secondaryNeon,
                                      ),
                                    ),
                                  );
                                }

                                final list = snapshot.data ?? [];
                                if (list.isEmpty) {
                                  return SliverToBoxAdapter(
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 24,
                                      ),
                                      padding: const EdgeInsets.all(30),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: Colors.white10,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Center(
                                        child: Text(
                                          "NO SCHEDULE",
                                          style: GoogleFonts.spaceMono(
                                            color: Colors.white30,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }

                                return SliverPadding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                  ),
                                  sliver: SliverGrid(
                                    gridDelegate:
                                        const SliverGridDelegateWithMaxCrossAxisExtent(
                                          maxCrossAxisExtent:
                                              500, // Ideal card width
                                          childAspectRatio:
                                              2.5, // Card width:height ratio
                                          crossAxisSpacing: 16,
                                          mainAxisSpacing: 16,
                                        ),
                                    delegate: SliverChildBuilderDelegate((
                                      context,
                                      index,
                                    ) {
                                      return _HoloJadwalCard(
                                        jadwal: list[index],
                                        primaryNeon: _primaryNeon,
                                        secondaryNeon: _secondaryNeon,
                                      );
                                    }, childCount: list.length),
                                  ),
                                );
                              },
                            ),

                          // Footer Padding
                          const SliverToBoxAdapter(
                            child: SizedBox(height: 100),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // --- DATA BUILDERS ---

  List<Map<String, dynamic>> _buildMenuItems(BuildContext context) {
    return [
      {
        'icon': Icons.assignment_outlined,
        'label': 'VIEW REPORT',
        'code': 'ACADEMIC',
        'color': _secondaryNeon,
        'page': _siswa != null ? RaporScreen(siswa: _siswa!) : Container(),
      },
      {
        'icon': Icons.bar_chart_rounded,
        'label': 'SCORE GRAPH',
        'code': 'ANALYTICS',
        'color': _primaryNeon,
        'page': _siswa != null
            ? GrafikScreen(siswaId: _siswa!.id)
            : Container(),
      },
      {
        'icon': Icons.campaign_outlined,
        'label': 'ANNOUNCEMENT',
        'code': 'ATTENTION',
        'color': const Color(0xFFF5AF19),
        'page': const PengumumanViewScreen(),
      },
    ];
  }

  // --- WIDGET BUILDERS ---

  Widget _buildBootScreen() {
    return Container(
      color: _bgVoid,
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: _GlitchText(
              text: "STUDENT LOGIN",
              style: GoogleFonts.spaceMono(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: -2,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              "INITIALIZING...",
              style: GoogleFonts.spaceMono(
                color: _primaryNeon,
                fontSize: 12,
                letterSpacing: 5,
              ),
            ),
          ),
          const SizedBox(height: 50),
          SizedBox(
            height: 150,
            child: ListView.builder(
              reverse: true,
              itemCount: _terminalLogs.length,
              itemBuilder: (ctx, i) => Text(
                _terminalLogs[i],
                style: GoogleFonts.spaceMono(
                  color: _secondaryNeon.withOpacity(0.8),
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            height: 4,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(2),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: _loadingProgress,
              child: Container(
                decoration: BoxDecoration(
                  color: _primaryNeon,
                  boxShadow: [BoxShadow(color: _primaryNeon, blurRadius: 10)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlitchHeader(String text) {
    return ShaderMask(
      shaderCallback: (bounds) => LinearGradient(
        colors: [Colors.white, _secondaryNeon],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(bounds),
      child: Text(
        text,
        style: GoogleFonts.outfit(
          fontSize: 42,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          height: 1.0,
        ),
      ),
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildGlassProfileCard(Siswa s, String email, AuthProvider auth) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF14051E).withOpacity(0.6),
        border: Border.all(color: _primaryNeon.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _primaryNeon.withOpacity(0.05),
            blurRadius: 20,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: _primaryNeon.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _primaryNeon),
            ),
            child: Icon(Icons.person_outline, color: _primaryNeon, size: 30),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.nama.toUpperCase(),
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  "${s.kelas} | ${s.jurusan}",
                  style: GoogleFonts.spaceMono(
                    color: _secondaryNeon,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: GoogleFonts.spaceMono(
                    color: Colors.grey,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          _CyberIconButton(
            icon: Icons.power_settings_new,
            color: Colors.redAccent,
            onTap: () => _showLogoutModal(auth),
          ),
        ],
      ),
    );
  }
}

// --- WIDGET: HOLO MENU CARD (Interactive) ---
class _HoloMenuCard extends StatefulWidget {
  final Map<String, dynamic> item;
  final VoidCallback onTap;

  const _HoloMenuCard({required this.item, required this.onTap});

  @override
  State<_HoloMenuCard> createState() => _HoloMenuCardState();
}

class _HoloMenuCardState extends State<_HoloMenuCard>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _pressController;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnim = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurveTween(curve: Curves.easeInOut).animate(_pressController));
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _pressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.item['color'] as Color;

    return GestureDetector(
      onTapDown: (_) => _pressController.forward(),
      onTapUp: (_) {
        _pressController.reverse();
        widget.onTap();
      },
      onTapCancel: () => _pressController.reverse(),
      child: AnimatedBuilder(
        animation: Listenable.merge([_pulseController, _pressController]),
        builder: (context, child) {
          final double pulseVal = _pulseController.value;
          final double borderOpacity = 0.3 + (pulseVal * 0.5);
          final double glowOpacity = 0.1 + (pulseVal * 0.3);
          final double glowRadius = 10.0 + (pulseVal * 20.0);

          return Transform.scale(
            scale: _scaleAnim.value,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF14051E).withOpacity(0.7),
                border: Border.all(
                  color: color.withOpacity(borderOpacity.clamp(0.0, 1.0)),
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(glowOpacity.clamp(0.0, 1.0)),
                    blurRadius: glowRadius,
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: color.withOpacity(0.1),
                            boxShadow: [
                              BoxShadow(
                                color: color.withOpacity(0.2),
                                blurRadius: 10,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: Icon(
                            widget.item['icon'],
                            size: 24,
                            color: color,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                widget.item['label'],
                                style: GoogleFonts.outfit(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                widget.item['code'],
                                style: GoogleFonts.spaceMono(
                                  color: Colors.white38,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.white24,
                          size: 14,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// --- WIDGET: HOLO SCHEDULE CARD ---
class _HoloJadwalCard extends StatelessWidget {
  final Jadwal jadwal;
  final Color primaryNeon;
  final Color secondaryNeon;

  const _HoloJadwalCard({
    required this.jadwal,
    required this.primaryNeon,
    required this.secondaryNeon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF14051E).withOpacity(0.4),
        border: Border(
          left: BorderSide(color: secondaryNeon, width: 4),
          top: BorderSide(color: Colors.white.withOpacity(0.05)),
          right: BorderSide(color: Colors.white.withOpacity(0.05)),
          bottom: BorderSide(color: Colors.white.withOpacity(0.05)),
        ),
        boxShadow: [
          BoxShadow(
            color: secondaryNeon.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                jadwal.mataPelajaran,
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: secondaryNeon.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: secondaryNeon.withOpacity(0.3)),
                ),
                child: Text(
                  jadwal.hari.toUpperCase(),
                  style: GoogleFonts.spaceMono(
                    color: secondaryNeon,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),

          Row(
            children: [
              Icon(Icons.person, size: 14, color: Colors.grey),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  jadwal.namaGuru,
                  style: GoogleFonts.spaceMono(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          Row(
            children: [
              Icon(Icons.access_time, size: 14, color: primaryNeon),
              const SizedBox(width: 6),
              Text(
                jadwal.jam,
                style: GoogleFonts.spaceMono(color: primaryNeon, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// --- HELPER WIDGETS (PARTICLES & EFFECTS) ---
// ============================================================================

class _CyberIconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CyberIconButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        overlayColor: MaterialStateProperty.all(color.withOpacity(0.2)),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withOpacity(0.5)),
            boxShadow: [
              BoxShadow(color: color.withOpacity(0.1), blurRadius: 4),
            ],
          ),
          child: Icon(icon, color: color, size: 20),
        ),
      ),
    );
  }
}

class _CyberDialog extends StatelessWidget {
  final String title;
  final String content;
  final String confirmText;
  final VoidCallback onConfirm;

  const _CyberDialog({
    required this.title,
    required this.content,
    required this.confirmText,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFd946ef).withOpacity(0.5)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFd946ef).withOpacity(0.2),
                blurRadius: 30,
              ),
            ],
          ),
          child: Container(
            color: const Color(0xFF05000a).withOpacity(0.95),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  content,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.spaceMono(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.grey),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(
                          "CANCEL",
                          style: GoogleFonts.spaceMono(color: Colors.grey),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: onConfirm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFd946ef),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(
                          confirmText,
                          style: GoogleFonts.spaceMono(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WarpStarField extends StatefulWidget {
  const _WarpStarField();
  @override
  State<_WarpStarField> createState() => _WarpStarFieldState();
}

class _WarpStarFieldState extends State<_WarpStarField>
    with SingleTickerProviderStateMixin {
  late Ticker _ticker;
  final List<_Star> _stars = [];
  final int _count = 300;
  final double _speed = 1.5;

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < _count; i++) {
      _stars.add(_Star());
    }
    _ticker = createTicker((elapsed) {
      setState(() {
        for (var star in _stars) {
          star.z -= _speed;
          if (star.z <= 0) star.reset();
        }
      });
    });
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _WarpPainter(_stars), child: Container());
}

class _Star {
  double x = 0, y = 0, z = 0;
  _Star() {
    reset(randomZ: true);
  }
  void reset({bool randomZ = false}) {
    x = (math.Random().nextDouble() * 2 - 1) * 1000;
    y = (math.Random().nextDouble() * 2 - 1) * 1000;
    z = randomZ ? math.Random().nextDouble() * 1000 : 1000;
  }
}

class _WarpPainter extends CustomPainter {
  final List<_Star> stars;
  _WarpPainter(this.stars);
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    for (var star in stars) {
      final x = cx + (star.x / star.z) * size.width;
      final y = cy + (star.y / star.z) * size.width;
      final scale = (1 - star.z / 1000);
      if (x > 0 && x < size.width && y > 0 && y < size.height) {
        final paint = Paint()
          ..color = const Color(0xFFd946ef).withOpacity(scale.clamp(0.0, 1.0));
        canvas.drawCircle(Offset(x, y), scale * 2.0, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _CrtOverlay extends StatelessWidget {
  const _CrtOverlay();
  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.1),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.5, 1.0],
                tileMode: TileMode.repeated,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  Colors.transparent,
                  const Color(0xFF05000a).withOpacity(0.8),
                ],
                stops: const [0.6, 1.0],
                radius: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlitchText extends StatelessWidget {
  final String text;
  final TextStyle style;
  const _GlitchText({required this.text, required this.style});
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Transform.translate(
          offset: const Offset(-2, 0),
          child: Text(
            text,
            style: style.copyWith(
              color: const Color(0xFF00e5ff).withOpacity(0.7),
            ),
          ),
        ),
        Transform.translate(
          offset: const Offset(2, 0),
          child: Text(
            text,
            style: style.copyWith(
              color: const Color(0xFFd946ef).withOpacity(0.7),
            ),
          ),
        ),
        Text(text, style: style),
      ],
    );
  }
}
