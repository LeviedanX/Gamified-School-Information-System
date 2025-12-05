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
import '../../models/siswa.dart';
import '../../providers/data_provider.dart';
import 'input_nilai_form.dart';

class InputNilaiListSiswa extends StatefulWidget {
  final Jadwal jadwal;
  const InputNilaiListSiswa({super.key, required this.jadwal});

  @override
  State<InputNilaiListSiswa> createState() => _InputNilaiListSiswaState();
}

class _InputNilaiListSiswaState extends State<InputNilaiListSiswa>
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
    final dataProv = context.read<DataProvider>();

    return Scaffold(
      backgroundColor: _bgVoid,
      appBar: null, // Custom Header
      body: Stack(
        children: [
          const Positioned.fill(child: _WarpStarField()),
          const Positioned.fill(child: _CrtOverlay()),

          Positioned.fill(
            child: SafeArea(
              // 1. Center & ConstrainedBox untuk membatasi lebar di layar besar
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Column(
                    children: [
                      // --- HEADER ---
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildBackButton(context),
                            const SizedBox(height: 20),
                            _buildGlitchHeader("DAFTAR SISWA"),
                            const SizedBox(height: 4),
                            Text(
                              "Kelas: ${widget.jadwal.kelas} & Mata Pelajaran: ${widget.jadwal.mataPelajaran}",
                              style: GoogleFonts.spaceMono(
                                color: _primaryNeon,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // --- RESPONSIVE LIST STREAM ---
                      Expanded(
                        child: StreamBuilder<List<Siswa>>(
                          stream: dataProv.streamSiswaPerKelas(
                            widget.jadwal.kelas,
                          ),
                          builder: (context, snapshot) {
                            if (snapshot.hasError) {
                              return Center(
                                child: Text(
                                  'SYSTEM ERROR: ${snapshot.error}',
                                  style: GoogleFonts.spaceMono(
                                    color: Colors.red,
                                  ),
                                ),
                              );
                            }
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return Center(
                                child: CircularProgressIndicator(
                                  color: _secondaryNeon,
                                ),
                              );
                            }

                            final list = snapshot.data ?? [];

                            if (list.isEmpty) {
                              return Center(
                                child: Text(
                                  'CAN NOT FIND ANY STUDENT DATA',
                                  style: GoogleFonts.spaceMono(
                                    color: Colors.white24,
                                    letterSpacing: 1,
                                  ),
                                ),
                              );
                            }

                            return FadeTransition(
                              opacity: _entranceController,
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  // 2. Menggunakan GridView responsive
                                  return GridView.builder(
                                    physics: const BouncingScrollPhysics(),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 10,
                                    ),
                                    // Smart Grid Delegate:
                                    // - maxCrossAxisExtent: Cards will be as wide as possible up to 500px.
                                    // - mainAxisExtent: Card height is locked at 90px.
                                    gridDelegate:
                                        const SliverGridDelegateWithMaxCrossAxisExtent(
                                          maxCrossAxisExtent: 500,
                                          mainAxisExtent: 90,
                                          crossAxisSpacing: 16,
                                          mainAxisSpacing: 16,
                                        ),
                                    itemCount: list.length,
                                    itemBuilder: (context, index) {
                                      final siswa = list[index];
                                      return _HoloStudentCard(
                                        siswa: siswa,
                                        primaryNeon: _primaryNeon,
                                        secondaryNeon: _secondaryNeon,
                                        onTap: () => _navigateWithTransition(
                                          InputNilaiForm(
                                            siswa: siswa,
                                            jadwal: widget.jadwal,
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ),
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
            "BACK",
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
          fontSize: 36,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          height: 1.0,
          letterSpacing: -1,
        ),
      ),
    );
  }
}

class _HoloStudentCard extends StatelessWidget {
  final Siswa siswa;
  final Color primaryNeon;
  final Color secondaryNeon;
  final VoidCallback onTap;

  const _HoloStudentCard({
    required this.siswa,
    required this.primaryNeon,
    required this.secondaryNeon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        // Padding disesuaikan sedikit agar muat rapi di Grid
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF14051E).withOpacity(0.5),
          border: Border(
            left: BorderSide(color: primaryNeon, width: 4),
            top: BorderSide(color: Colors.white.withOpacity(0.1)),
            right: BorderSide(color: Colors.white.withOpacity(0.1)),
            bottom: BorderSide(color: Colors.white.withOpacity(0.1)),
          ),
          boxShadow: [
            BoxShadow(
              color: primaryNeon.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(4, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Avatar / Initial
            Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: primaryNeon.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(color: primaryNeon.withOpacity(0.5)),
              ),
              child: Center(
                child: Text(
                  siswa.nama.isNotEmpty ? siswa.nama[0].toUpperCase() : "?",
                  style: GoogleFonts.spaceMono(
                    color: primaryNeon,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Content Info
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    siswa.nama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "NIS: ${siswa.nis}",
                    style: GoogleFonts.spaceMono(
                      color: Colors.grey,
                      fontSize: 10,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),

            // Action Icon
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: secondaryNeon.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: secondaryNeon.withOpacity(0.3)),
              ),
              child: Icon(Icons.input, color: secondaryNeon, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// --- HELPER WIDGETS (TIDAK DIUBAH) ---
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
