// ignore_for_file: deprecated_member_use, unused_field, unused_element_parameter, unused_import, unnecessary_import

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../models/pengumuman.dart';
import '../../providers/data_provider.dart';

class PengumumanViewScreen extends StatefulWidget {
  const PengumumanViewScreen({super.key});

  @override
  State<PengumumanViewScreen> createState() => _PengumumanViewScreenState();
}

class _PengumumanViewScreenState extends State<PengumumanViewScreen>
    with TickerProviderStateMixin {
  late AnimationController _entranceController;

  // Theme Colors
  final Color _primaryNeon = const Color(0xFFd946ef);
  final Color _secondaryNeon = const Color(0xFF00e5ff);
  final Color _bgVoid = const Color(0xFF05000a);

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.read<DataProvider>();

    return Scaffold(
      backgroundColor: _bgVoid,
      body: Stack(
        children: [
          // FX Layers
          const Positioned.fill(child: _WarpStarField()),
          const Positioned.fill(child: _CrtOverlay()),

          Positioned.fill(
            child: Center(
              // [RESPONSIVE FIX 1] Limit content width (Desktop Friendly)
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    // [RESPONSIVE FIX 2] Header in Sliver & Safe Area
                    SliverSafeArea(
                      bottom: false,
                      sliver: SliverToBoxAdapter(child: _buildHeader(context)),
                    ),

                    // --- CONTENT STREAM (SLIVER) ---
                    StreamBuilder<List<Pengumuman>>(
                      stream: prov.listPengumumanStream,
                      builder: (context, snapshot) {
                        // Loading State
                        if (!snapshot.hasData) {
                          return SliverFillRemaining(
                            child: Center(
                              child: CircularProgressIndicator(
                                color: _secondaryNeon,
                              ),
                            ),
                          );
                        }

                        final list = snapshot.data ?? [];

                        // Empty State
                        if (list.isEmpty) {
                          return SliverFillRemaining(
                            child: Center(
                              child: Text(
                                'EMPTY DATA',
                                style: GoogleFonts.spaceMono(
                                  color: Colors.white24,
                                  letterSpacing: 2,
                                ),
                              ),
                            ),
                          );
                        }

                        // [RESPONSIVE FIX 3] Adaptive Grid
                        // Phone: 1 Column, Tablet/PC: 2 Columns (Max width 600px per item)
                        return SliverPadding(
                          padding: const EdgeInsets.all(16),
                          sliver: SliverGrid(
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: 600,
                                  mainAxisExtent:
                                      180, // Fixed card height for neatness
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                ),
                            delegate: SliverChildBuilderDelegate((
                              context,
                              index,
                            ) {
                              final p = list[index];
                              return FadeTransition(
                                opacity: _entranceController,
                                child: _HoloAnnouncementCard(
                                  pengumuman: p,
                                  primaryNeon: _primaryNeon,
                                  secondaryNeon: _secondaryNeon,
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

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      decoration: BoxDecoration(
        color: _bgVoid.withOpacity(0.8),
        border: Border(
          bottom: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Icon(
              Icons.arrow_back_ios_new,
              color: _secondaryNeon,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // [RESPONSIVE FIX 4] FittedBox so title doesn't overflow on small phones
                FittedBox(
                  alignment: Alignment.centerLeft,
                  fit: BoxFit.scaleDown,
                  child: _GlitchText(
                    text: "BULETIN",
                    style: GoogleFonts.outfit(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
                Text(
                  "ANNOUNCEMENTS & UPDATES",
                  style: GoogleFonts.spaceMono(
                    color: _primaryNeon,
                    fontSize: 10,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HoloAnnouncementCard extends StatelessWidget {
  final Pengumuman pengumuman;
  final Color primaryNeon;
  final Color secondaryNeon;

  const _HoloAnnouncementCard({
    required this.pengumuman,
    required this.primaryNeon,
    required this.secondaryNeon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // Margin removed because it's already handled by SliverPadding
      decoration: BoxDecoration(
        color: const Color(0xFF14051E).withOpacity(0.5),
        border: Border(
          left: BorderSide(color: secondaryNeon, width: 3),
          top: BorderSide(color: Colors.white.withOpacity(0.1)),
          right: BorderSide(color: Colors.white.withOpacity(0.1)),
          bottom: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        boxShadow: [
          BoxShadow(
            color: secondaryNeon.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(4, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: primaryNeon.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.campaign_outlined,
                    color: primaryNeon,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pengumuman.judul,
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        DateFormat(
                          'dd MMM yyyy | HH:mm',
                        ).format(pengumuman.tanggal),
                        style: GoogleFonts.spaceMono(
                          color: Colors.grey,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            Divider(color: Colors.white.withOpacity(0.1), height: 24),

            // Body
            Expanded(
              // Fills the remaining card space
              child: Text(
                pengumuman.isi,
                style: GoogleFonts.spaceMono(
                  color: Colors.white70,
                  fontSize: 12,
                  height: 1.5,
                ),
                maxLines: 3, // Limit lines for neat grid
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// --- HELPER WIDGETS (SAME AS BEFORE) ---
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
