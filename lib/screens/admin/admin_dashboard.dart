// ignore_for_file: deprecated_member_use, unused_field, unused_element_parameter, unused_import, use_build_context_synchronously

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
// [IMPORTANT] Import SettingsProvider
import '../../providers/settings_provider.dart';

import 'user_form_screen.dart';
import 'siswa_list_screen.dart';
import 'guru_list_screen.dart';
import 'jadwal_list_screen.dart';
import 'pengumuman_list_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with TickerProviderStateMixin {
  // --- CONTROLLERS ---
  late AnimationController _bootController;
  late AnimationController _uiEntranceController;

  // --- STATE VARS ---
  bool _isBooting = true;
  final List<String> _terminalLogs = [];
  double _loadingProgress = 0.0;

  // --- CONSTANTS ---
  final Color _primaryNeon = const Color(0xFFd946ef);
  final Color _secondaryNeon = const Color(0xFF00e5ff);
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

  Future<void> _runBootSequence() async {
    // Reset state if needed
    setState(() {
      _loadingProgress = 0.0;
      _terminalLogs.clear();
    });

    final logs = [
      "SYSTEM STARTING...",
      "LOADING DATABASE MODULE...",
      "DATA ENCRYPTION ACTIVE...",
      "SYNCHRONIZING STUDENT DATA...",
      "CHECKING FOR UPDATES...",
      "ACCESS GRANTED.",
      "WELCOME, ADMIN.",
    ];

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

    for (String log in logs) {
      await Future.delayed(
        Duration(milliseconds: math.Random().nextInt(300) + 200),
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

  void _navigateWithTransition(BuildContext context, Widget page) {
    HapticFeedback.mediumImpact();
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(
                begin: 0.8,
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

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final user = auth.user;

    // [MODIFICATION] Read Settings so UI updates in real-time
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      backgroundColor: _bgVoid,
      body: Stack(
        children: [
          // [MODIFICATION] Conditional Star Warp
          if (settings.enableStarWarp)
            const Positioned.fill(child: _WarpStarField()),

          // [MODIFICATION] Conditional CRT Effect
          if (settings.enableCrtEffect)
            const Positioned.fill(child: _CrtOverlay()),

          // [MODIFICATION] Conditional Boot Screen
          // Only appears if booting AND setting is active
          if (_isBooting && settings.enableBootSequence)
            Positioned.fill(child: _buildBootScreen()),

          if (!_isBooting)
            Positioned.fill(
              child: FadeTransition(
                opacity: _uiEntranceController,
                child: RefreshIndicator(
                  onRefresh: () async {
                    await Future.delayed(const Duration(seconds: 1));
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
                          // [RESPONSIVE] SliverSafeArea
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
                                    _buildGlitchHeader("ADMIN"),
                                    const SizedBox(height: 8),

                                    // [RESPONSIVE] LayoutBuilder Title
                                    LayoutBuilder(
                                      builder: (context, constraints) {
                                        if (constraints.maxWidth < 400) {
                                          return Text(
                                            "ADMIN SYSTEM\nCONTROL DASHBOARD",
                                            style: GoogleFonts.spaceMono(
                                              color: _secondaryNeon,
                                              fontSize: 12,
                                              letterSpacing: 3,
                                              height: 1.5,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          );
                                        } else {
                                          return FittedBox(
                                            alignment: Alignment.centerLeft,
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              "ADMIN SYSTEM CONTROL DASHBOARD",
                                              style: GoogleFonts.spaceMono(
                                                color: _secondaryNeon,
                                                fontSize: 10,
                                                letterSpacing: 3,
                                              ),
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                    const SizedBox(height: 30),
                                    _buildGlassUserCard(
                                      user?.email ?? "UNKNOWN_USER",
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // [RESPONSIVE] Grid
                          SliverPadding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            sliver: SliverGrid(
                              gridDelegate:
                                  const SliverGridDelegateWithMaxCrossAxisExtent(
                                    maxCrossAxisExtent: 400,
                                    childAspectRatio: 2.4,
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
                                  onTap: () => _navigateWithTransition(
                                    context,
                                    item['page'],
                                  ),
                                );
                              }, childCount: _buildMenuItems(context).length),
                            ),
                          ),

                          // Footer
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.all(30),
                              child: Column(
                                children: [
                                  const Divider(color: Colors.white10),
                                  const SizedBox(height: 20),
                                  _CyberLogoutButton(
                                    onTap: () =>
                                        _showShutdownModal(context, auth),
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    "School Academy Information System 2025",
                                    style: GoogleFonts.spaceMono(
                                      color: Colors.white24,
                                      fontSize: 10,
                                    ),
                                  ),
                                  const SizedBox(height: 50),
                                ],
                              ),
                            ),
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

  // --- WIDGETS BUILDER ---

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
              text: "ADMIN LOGIN",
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
          fontSize: 36,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          height: 1.0,
        ),
      ),
    );
  }

  Widget _buildGlassUserCard(String email) {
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
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: _primaryNeon.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _primaryNeon),
            ),
            child: Icon(Icons.person_4_rounded, color: _primaryNeon),
          ),
          const SizedBox(width: 15),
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const Spacer(),
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: const Color(0xFF00ff41),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00ff41).withOpacity(0.6),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _buildMenuItems(BuildContext context) {
    return [
      {
        'icon': Icons.people_outline,
        'label': 'STUDENT DATA',
        'code': 'STUDENTS',
        'color': _secondaryNeon,
        'page': const SiswaListScreen(),
      },
      {
        'icon': Icons.school_outlined,
        'label': 'TEACHER DATA',
        'code': 'TEACHERS',
        'color': _primaryNeon,
        'page': const GuruListScreen(),
      },
      {
        'icon': Icons.calendar_month_outlined,
        'label': 'SCHEDULE',
        'code': 'SCHEDULES',
        'color': const Color(0xFFF5AF19),
        'page': const JadwalListScreen(),
      },
      {
        'icon': Icons.campaign_outlined,
        'label': 'ANNOUNCEMENT',
        'code': 'ANNOUNCEMENTS',
        'color': const Color(0xFFFF416C),
        'page': const PengumumanListScreen(),
      },
      {
        'icon': Icons.vpn_key,
        'label': 'CREATE ACCOUNT',
        'code': 'ACCESS',
        'color': Colors.teal,
        'page': const UserFormScreen(),
      },
    ];
  }

  void _showShutdownModal(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(1),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.redAccent.withOpacity(0.5)),
              boxShadow: [
                BoxShadow(
                  color: Colors.redAccent.withOpacity(0.2),
                  blurRadius: 50,
                ),
              ],
            ),
            child: Container(
              color: const Color(0xFF0a0505).withOpacity(0.95),
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.redAccent,
                    size: 40,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "NOTIFICATION",
                    style: GoogleFonts.spaceMono(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Still want to logout?",
                    style: GoogleFonts.spaceMono(
                      color: Colors.redAccent,
                      fontSize: 10,
                      letterSpacing: 3,
                    ),
                  ),
                  const SizedBox(height: 30),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.grey),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: const RoundedRectangleBorder(),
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
                          onPressed: () {
                            Navigator.pop(ctx);
                            auth.logout();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red[900],
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: const RoundedRectangleBorder(),
                          ),
                          child: Text(
                            "LOGOUT",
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
      ),
    );
  }
}

// --- MODIFICATION: HOLO MENU CARD TO MAKE CONTENT FLEXIBLE ---
class _HoloMenuCard extends StatefulWidget {
  final Map<String, dynamic> item;
  final VoidCallback onTap;

  const _HoloMenuCard({super.key, required this.item, required this.onTap});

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
                      vertical: 8,
                      horizontal: 12, // [FIX] Add horizontal padding
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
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
                            size: 28,
                            color: color,
                          ),
                        ),
                        const SizedBox(height: 10),

                        // [RESPONSIVE FIX 5] Flexible & MaxLines
                        // So long text goes to the next line or ellipsis
                        Flexible(
                          child: Text(
                            widget.item['label'],
                            textAlign: TextAlign.center,
                            style: GoogleFonts.outfit(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              letterSpacing: 0.5,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black26,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: Text(
                            widget.item['code'] ?? 'SYS',
                            style: GoogleFonts.spaceMono(
                              color: Colors.white60,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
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

// --- SUPPORTING PARTICLES ---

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
  final double _speed = 2.0;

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
          if (star.z <= 0) {
            star.reset();
          }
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
  Widget build(BuildContext context) {
    return CustomPaint(painter: _WarpPainter(_stars), child: Container());
  }
}

class _Star {
  double x = 0;
  double y = 0;
  double z = 0;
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
      final radius = scale * 2.5;
      final opacity = scale;
      if (x > 0 && x < size.width && y > 0 && y < size.height) {
        final paint = Paint()
          ..color = const Color(
            0xFFd946ef,
          ).withOpacity(opacity.clamp(0.0, 1.0));
        canvas.drawCircle(Offset(x, y), radius, paint);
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

class _CyberLogoutButton extends StatefulWidget {
  final VoidCallback onTap;

  const _CyberLogoutButton({required this.onTap});

  @override
  State<_CyberLogoutButton> createState() => _CyberLogoutButtonState();
}

class _CyberLogoutButtonState extends State<_CyberLogoutButton>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _pressController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(_pressController);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _pressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
          final glowOpacity = 0.2 + (_pulseController.value * 0.3);
          final glowRadius = 10.0 + (_pulseController.value * 10.0);

          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.redAccent.withOpacity(0.5 + (glowOpacity / 2)),
                ),
                borderRadius: BorderRadius.circular(4),
                gradient: LinearGradient(
                  colors: [
                    Colors.redAccent.withOpacity(0.1),
                    Colors.transparent,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.redAccent.withOpacity(glowOpacity),
                    blurRadius: glowRadius,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.power_settings_new,
                      color: Colors.redAccent,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      "LOGOUT",
                      style: GoogleFonts.spaceMono(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                        shadows: [
                          Shadow(
                            color: Colors.redAccent.withOpacity(
                              _pulseController.value,
                            ),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
