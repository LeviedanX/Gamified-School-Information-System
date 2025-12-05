// ignore_for_file: deprecated_member_use, unused_field, unused_element_parameter, unnecessary_import, unused_import

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/jadwal.dart';
import '../../providers/data_provider.dart';
import 'jadwal_form_screen.dart';

class JadwalListScreen extends StatefulWidget {
  const JadwalListScreen({super.key});

  @override
  State<JadwalListScreen> createState() => _JadwalListScreenState();
}

class _JadwalListScreenState extends State<JadwalListScreen>
    with TickerProviderStateMixin {
  late AnimationController _entranceController;

  final Color _primaryNeon = const Color(0xFFd946ef);
  final Color _secondaryNeon = const Color(0xFF00e5ff);
  final Color _bgVoid = const Color(0xFF05000a);

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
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
                begin: 0.95,
                end: 1.0,
              ).chain(CurveTween(curve: Curves.easeOutExpo)).animate(animation),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<DataProvider>();

    return Scaffold(
      backgroundColor: _bgVoid,
      appBar: null, // Custom Header
      floatingActionButton: FloatingActionButton(
        backgroundColor: _bgVoid,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: _secondaryNeon, width: 2),
        ),
        onPressed: () => _navigateWithTransition(const JadwalFormScreen()),
        child: Icon(Icons.add, color: _secondaryNeon),
      ),
      body: Stack(
        children: [
          // Background Effects
          const Positioned.fill(child: _WarpStarField()),
          const Positioned.fill(child: _CrtOverlay()),

          Positioned.fill(
            child: Center(
              // [RESPONSIVE FIX 1] Batasi lebar konten di layar besar
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    // [RESPONSIVE FIX 2] Header dalam Sliver agar scrollable
                    SliverSafeArea(
                      bottom: false,
                      sliver: SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildBackButton(context),
                              const SizedBox(height: 20),
                              _buildGlitchHeader("DATA SCHEDULES"),
                              const SizedBox(height: 4),
                              Text(
                                "DETAILS SCHEDULE",
                                style: GoogleFonts.spaceMono(
                                  color: _primaryNeon,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2,
                                ),
                              ),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // --- LIST STREAM (SLIVER VERSION) ---
                    StreamBuilder<List<Jadwal>>(
                      stream: provider.listJadwalStream,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          // [RESPONSIVE FIX 3] SliverFillRemaining untuk Center content
                          return SliverFillRemaining(
                            child: Center(
                              child: Text(
                                'SYSTEM ERROR: ${snapshot.error}',
                                style: GoogleFonts.spaceMono(color: Colors.red),
                              ),
                            ),
                          );
                        }
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return SliverFillRemaining(
                            child: Center(
                              child: CircularProgressIndicator(
                                color: _secondaryNeon,
                              ),
                            ),
                          );
                        }

                        final list = snapshot.data ?? [];

                        if (list.isEmpty) {
                          return SliverFillRemaining(
                            child: Center(
                              child: Text(
                                'EMPTY DATA',
                                style: GoogleFonts.spaceMono(
                                  color: Colors.white24,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          );
                        }

                        // [RESPONSIVE FIX 4] Adaptive Grid Layout
                        // Mobile: 1 Kolom, Tablet/Desktop: 2+ Kolom
                        return SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                          sliver: SliverGrid(
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: 500, // Lebar max kartu
                                  mainAxisExtent: 130, // Tinggi kartu fix
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                ),
                            delegate: SliverChildBuilderDelegate((
                              context,
                              index,
                            ) {
                              final jadwal = list[index];
                              return FadeTransition(
                                opacity: _entranceController,
                                child: _HoloJadwalCard(
                                  jadwal: jadwal,
                                  primaryNeon: _primaryNeon,
                                  secondaryNeon: _secondaryNeon,
                                  onTap: () => _navigateWithTransition(
                                    JadwalFormScreen(jadwal: jadwal),
                                  ),
                                  onDelete: () {
                                    provider.hapusJadwal(jadwal.id);
                                    HapticFeedback.heavyImpact();
                                  },
                                ),
                              );
                            }, childCount: list.length),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackButton(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.arrow_back_ios_new_rounded,
            color: _secondaryNeon,
            size: 16,
          ),
          const SizedBox(width: 8),
          Text(
            "DASHBOARD",
            style: GoogleFonts.spaceMono(
              color: _secondaryNeon,
              fontSize: 12,
              letterSpacing: 2,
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
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(bounds),
      child: Text(
        text,
        style: GoogleFonts.outfit(
          fontSize: 42,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          height: 1.0,
          letterSpacing: -1,
        ),
      ),
    );
  }
}

class _HoloJadwalCard extends StatelessWidget {
  final Jadwal jadwal;
  final Color primaryNeon;
  final Color secondaryNeon;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _HoloJadwalCard({
    required this.jadwal,
    required this.primaryNeon,
    required this.secondaryNeon,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF14051E).withOpacity(0.5),
          border: Border(
            left: BorderSide(color: secondaryNeon, width: 4),
            top: BorderSide(color: Colors.white.withOpacity(0.1)),
            right: BorderSide(color: Colors.white.withOpacity(0.1)),
            bottom: BorderSide(color: Colors.white.withOpacity(0.1)),
          ),
          boxShadow: [
            BoxShadow(
              color: secondaryNeon.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(4, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Day Circle
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: secondaryNeon.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(color: secondaryNeon.withOpacity(0.5)),
              ),
              child: Center(
                child: Text(
                  jadwal.hari.isNotEmpty
                      ? jadwal.hari.substring(0, 3).toUpperCase()
                      : "?",
                  style: GoogleFonts.spaceMono(
                    color: secondaryNeon,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Content Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    jadwal.mataPelajaran,
                    style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      _buildTag("${jadwal.jam} WIB", Colors.white),
                      _buildTag(jadwal.kelas, primaryNeon),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Guru: ${jadwal.namaGuru}",
                    style: GoogleFonts.spaceMono(
                      color: Colors.grey,
                      fontSize: 10,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: color.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(4),
        color: color.withOpacity(0.1),
      ),
      child: Text(
        text,
        style: GoogleFonts.spaceMono(color: color, fontSize: 10),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

// ============================================================================
// --- HELPER WIDGETS (SAMA) ---
// ============================================================================

class _WarpStarField extends StatefulWidget {
  const _WarpStarField();
  @override
  State<_WarpStarField> createState() => _WarpStarFieldState();
}

class _WarpStarFieldState extends State<_WarpStarField>
    with SingleTickerProviderStateMixin {
  late Ticker _ticker;
  final List<_Star> _stars = [];
  @override
  void initState() {
    super.initState();
    for (int i = 0; i < 200; i++) {
      _stars.add(_Star());
    }
    _ticker = createTicker((elapsed) {
      setState(() {
        for (var star in _stars) {
          star.z -= 0.5;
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
