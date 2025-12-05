// ignore_for_file: deprecated_member_use, unused_field, unused_element_parameter, unnecessary_import, use_build_context_synchronously, unused_import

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

import '../../models/jadwal.dart';
import 'input_nilai_list_siswa.dart';
import '../common/pengumuman_view_screen.dart';

class GuruDashboard extends StatefulWidget {
  const GuruDashboard({super.key});

  @override
  State<GuruDashboard> createState() => _GuruDashboardState();
}

class _GuruDashboardState extends State<GuruDashboard>
    with TickerProviderStateMixin {
  // --- CONTROLLERS ---
  late AnimationController _bootController;
  late AnimationController _uiEntranceController;

  // --- STATE VARS ---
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

  // --- BOOT SEQUENCE LOGIC ---
  Future<void> _runBootSequence() async {
    // Reset state
    setState(() {
      _loadingProgress = 0.0;
      _terminalLogs.clear();
    });

    final logs = [
      "TEACHER PROTOCOL INITIALIZATION...",
      "CONNECTING TO ACADEMIC DATABASE...",
      "LOADING SCHEDULE MODULE...",
      "SYNCHRONIZING CLASS DATA...",
      "ENCRYPTING STUDENT GRADES...",
      "ACCESS GRANTED.",
      "HAPPY TEACHING.",
    ];

    // Progress Bar Simulation
    Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (mounted) {
        setState(() {
          _loadingProgress += 0.02;
          if (_loadingProgress >= 1.0) {
            _loadingProgress = 1.0;
            timer.cancel();
          }
        });
      } else {
        timer.cancel();
      }
    });

    // Terminal Text Simulation
    for (String log in logs) {
      await Future.delayed(
        Duration(milliseconds: math.Random().nextInt(250) + 150),
      );
      if (mounted) {
        setState(() {
          _terminalLogs.insert(0, "> $log");
        });
        HapticFeedback.lightImpact();
      }
    }

    await Future.delayed(const Duration(milliseconds: 800));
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
        title: "NOTIFICATION",
        content: "Are you sure you want to logout?",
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
    final dataProv = context.read<DataProvider>();
    final guruId = auth.user?.refId;
    final userEmail = auth.user?.email ?? "TEACHER_UNKNOWN";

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

          // 2. Boot Screen Overlay (Conditional)
          if (_isBooting && settings.enableBootSequence)
            Positioned.fill(child: _buildBootScreen()),

          // 3. Main Content (Fade In after boot)
          if (!_isBooting)
            Positioned.fill(
              child: FadeTransition(
                opacity: _uiEntranceController,
                child: Center(
                  // [RESPONSIVE] Limit maximum width for neat desktop display
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1200),
                    child: CustomScrollView(
                      physics: const BouncingScrollPhysics(),
                      slivers: [
                        // [RESPONSIVE] Header Safe Area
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
                                  _buildGlitchHeader("TEACHER"),
                                  const SizedBox(height: 8),

                                  // [RESPONSIVE] Adaptive title (Wrap on mobile, Single Line on PC)
                                  LayoutBuilder(
                                    builder: (context, constraints) {
                                      if (constraints.maxWidth < 450) {
                                        return Text(
                                          "CLASS MANAGEMENT\n& STUDENT ASSESSMENT",
                                          style: GoogleFonts.spaceMono(
                                            color: _secondaryNeon,
                                            fontSize: 12,
                                            letterSpacing: 3,
                                            height: 1.5,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        );
                                      } else {
                                        return Text(
                                          "CLASS MANAGEMENT & STUDENT ASSESSMENT",
                                          style: GoogleFonts.spaceMono(
                                            color: _secondaryNeon,
                                            fontSize: 12,
                                            letterSpacing: 3,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        );
                                      }
                                    },
                                  ),

                                  const SizedBox(height: 30),
                                  // Info Card & Actions
                                  _buildGlassUserBar(userEmail, auth),
                                ],
                              ),
                            ),
                          ),
                        ),

                        // --- DATA STREAM ---
                        if (guruId == null)
                          SliverFillRemaining(
                            child: Center(
                              child: _GlitchText(
                                text: "ACCESS DENIED: ID NULL",
                                style: GoogleFonts.spaceMono(
                                  color: Colors.red,
                                  fontSize: 18,
                                  letterSpacing: 2,
                                ),
                              ),
                            ),
                          )
                        else
                          StreamBuilder<List<Jadwal>>(
                            stream: dataProv.streamJadwalGuru(guruId),
                            builder: (context, snapshot) {
                              // Loading State
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return SliverFillRemaining(
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: _primaryNeon,
                                    ),
                                  ),
                                );
                              }

                              final list = snapshot.data ?? [];

                              // Empty State
                              if (list.isEmpty) {
                                return SliverFillRemaining(
                                  child: Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.folder_off_outlined,
                                          color: Colors.white24,
                                          size: 64,
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          "NO DATA",
                                          style: GoogleFonts.spaceMono(
                                            color: Colors.white24,
                                            fontSize: 16,
                                            letterSpacing: 4,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }

                              // [RESPONSIVE] Grid Content
                              return SliverPadding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                ),
                                sliver: SliverGrid(
                                  gridDelegate:
                                      const SliverGridDelegateWithMaxCrossAxisExtent(
                                        maxCrossAxisExtent:
                                            400, // Ideal card width
                                        childAspectRatio:
                                            2.2, // Card width:height ratio
                                        crossAxisSpacing: 16,
                                        mainAxisSpacing: 16,
                                      ),
                                  delegate: SliverChildBuilderDelegate((
                                    context,
                                    index,
                                  ) {
                                    final jadwal = list[index];
                                    return _HoloClassCard(
                                      jadwal: jadwal,
                                      primaryNeon: _primaryNeon,
                                      secondaryNeon: _secondaryNeon,
                                      onTap: () => _navigateWithTransition(
                                        InputNilaiListSiswa(jadwal: jadwal),
                                      ),
                                    );
                                  }, childCount: list.length),
                                ),
                              );
                            },
                          ),

                        // Footer Padding
                        const SliverToBoxAdapter(child: SizedBox(height: 100)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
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
              text: "TEACHER LOGIN",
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

  Widget _buildGlassUserBar(String email, AuthProvider auth) {
    return Container(
      padding: const EdgeInsets.all(16),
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
          // Avatar Box
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: _primaryNeon.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _primaryNeon.withOpacity(0.5)),
            ),
            child: Icon(Icons.person_outline, color: _primaryNeon),
          ),
          const SizedBox(width: 15),

          // User Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "LOGGED IN AS",
                  style: GoogleFonts.spaceMono(
                    color: Colors.grey,
                    fontSize: 10,
                  ),
                ),
                Text(
                  email,
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // Buttons
          Row(
            children: [
              _CyberIconButton(
                icon: Icons.notifications_outlined,
                color: const Color(0xFFF5AF19),
                onTap: () =>
                    _navigateWithTransition(const PengumumanViewScreen()),
              ),
              const SizedBox(width: 8),
              _CyberIconButton(
                icon: Icons.power_settings_new,
                color: Colors.redAccent,
                onTap: () => _showLogoutModal(auth),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// --- WIDGET: HOLO CLASS CARD (UPDATED ANIMATED) ---
class _HoloClassCard extends StatefulWidget {
  final Jadwal jadwal;
  final Color primaryNeon;
  final Color secondaryNeon;
  final VoidCallback onTap;

  const _HoloClassCard({
    required this.jadwal,
    required this.primaryNeon,
    required this.secondaryNeon,
    required this.onTap,
  });

  @override
  State<_HoloClassCard> createState() => _HoloClassCardState();
}

class _HoloClassCardState extends State<_HoloClassCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnim;

  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.95).animate(_animController);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => _animController.forward(),
        onTapUp: (_) {
          _animController.reverse();
          widget.onTap();
        },
        onTapCancel: () => _animController.reverse(),
        child: AnimatedBuilder(
          animation: _animController,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnim.value,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF14051E).withOpacity(0.7),
                  border: Border(
                    left: BorderSide(color: widget.secondaryNeon, width: 4),
                    top: BorderSide(
                      color: _isHovered
                          ? widget.secondaryNeon.withOpacity(0.5)
                          : Colors.white.withOpacity(0.1),
                    ),
                    right: BorderSide(
                      color: _isHovered
                          ? widget.secondaryNeon.withOpacity(0.5)
                          : Colors.white.withOpacity(0.1),
                    ),
                    bottom: BorderSide(
                      color: _isHovered
                          ? widget.secondaryNeon.withOpacity(0.5)
                          : Colors.white.withOpacity(0.1),
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: widget.secondaryNeon.withOpacity(
                        _isHovered ? 0.2 : 0.05,
                      ),
                      blurRadius: _isHovered ? 20 : 15,
                      offset: const Offset(4, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Top Row: Icon & Day
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: widget.secondaryNeon.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(
                            Icons.class_outlined,
                            color: widget.secondaryNeon,
                            size: 20,
                          ),
                        ),
                        _buildTag(
                          widget.jadwal.hari.toUpperCase(),
                          Colors.white54,
                        ),
                      ],
                    ),

                    // Middle: Subject
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.jadwal.mataPelajaran,
                          style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            height: 1.1,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "CLASS: ${widget.jadwal.kelas}",
                          style: GoogleFonts.spaceMono(
                            color: widget.primaryNeon,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),

                    // Bottom: Time & Arrow
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              color: Colors.white38,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              widget.jadwal.jam,
                              style: GoogleFonts.spaceMono(
                                color: Colors.white54,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                        Icon(
                          Icons.arrow_forward,
                          color: _isHovered
                              ? widget.secondaryNeon
                              : Colors.white24,
                          size: 18,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: color.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(4),
        color: Colors.black26,
      ),
      child: Text(
        text,
        style: GoogleFonts.spaceMono(color: color, fontSize: 10),
      ),
    );
  }
}

// ============================================================================
// --- HELPER WIDGETS (SAME AS ADMIN) ---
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
          padding: const EdgeInsets.all(1), // Border width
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

// --- VISUAL EFFECTS HELPERS ---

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
  final double _speed = 1.5; // Slightly slower than admin to relax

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
