// ignore_for_file: deprecated_member_use, unused_field, unused_import, unnecessary_import

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/siswa.dart';
import '../../models/nilai.dart';
import '../../providers/data_provider.dart';
import '../../services/pdf_service.dart';

class RaporScreen extends StatefulWidget {
  final Siswa siswa;
  const RaporScreen({super.key, required this.siswa});

  @override
  State<RaporScreen> createState() => _RaporScreenState();
}

class _RaporScreenState extends State<RaporScreen>
    with TickerProviderStateMixin {
  late AnimationController _entranceController;

  // --- THEME CONSTANTS ---
  final Color _primaryNeon = const Color(0xFFd946ef);
  final Color _secondaryNeon = const Color(0xFF00e5ff);
  final Color _bgVoid = const Color(0xFF05000a);

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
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
          // 1. Background Layers
          const Positioned.fill(child: _WarpStarField()),
          const Positioned.fill(child: _CrtOverlay()),

          // 2. Main Content
          Positioned.fill(
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Breakpoint logic
                  final bool isWideScreen = constraints.maxWidth > 800;
                  final double contentWidth = isWideScreen
                      ? 1200
                      : constraints.maxWidth;

                  return Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: contentWidth),
                      child: Column(
                        children: [
                          // HEADER
                          _buildHeader(context, isWideScreen),

                          // BODY (Table)
                          Expanded(
                            child: StreamBuilder<List<Nilai>>(
                              stream: prov.streamNilaiSiswa(widget.siswa.id),
                              builder: (context, snapshot) {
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
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.folder_off,
                                          size: 48,
                                          color: Colors.white24,
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          'ACADEMIC DATA NOT AVAILABLE',
                                          style: GoogleFonts.spaceMono(
                                            color: Colors.white24,
                                            letterSpacing: 2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }

                                return FadeTransition(
                                  opacity: _entranceController,
                                  child: Padding(
                                    padding: EdgeInsets.all(
                                      isWideScreen ? 32.0 : 16.0,
                                    ),
                                    child: Column(
                                      children: [
                                        // --- TABLE GLASS CONTAINER ---
                                        Expanded(
                                          child: Container(
                                            width: double.infinity,
                                            decoration: BoxDecoration(
                                              color: const Color(
                                                0xFF14051E,
                                              ).withOpacity(0.6),
                                              border: Border.all(
                                                color: _secondaryNeon
                                                    .withOpacity(0.3),
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: _secondaryNeon
                                                      .withOpacity(0.05),
                                                  blurRadius: 20,
                                                ),
                                              ],
                                            ),
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              child: LayoutBuilder(
                                                builder: (ctx, boxConstraints) {
                                                  // RESPONSIVE TABLE LOGIC:
                                                  // Calculate column spacing based on container width
                                                  // So the table fills the container width (doesn't stick to the left)
                                                  double availableWidth =
                                                      boxConstraints.maxWidth;
                                                  // We have 6 columns. Assume min width per column ~80-100
                                                  // Formula: (TotalWidth - Padding) / NumberOfColumns divider
                                                  double dynamicSpacing =
                                                      (availableWidth - 600) /
                                                      6;
                                                  if (dynamicSpacing < 20) {
                                                    dynamicSpacing =
                                                        20; // Min spacing
                                                  }

                                                  return SingleChildScrollView(
                                                    scrollDirection:
                                                        Axis.vertical,
                                                    physics:
                                                        const BouncingScrollPhysics(),
                                                    child: SingleChildScrollView(
                                                      scrollDirection:
                                                          Axis.horizontal,
                                                      physics:
                                                          const BouncingScrollPhysics(),
                                                      child: ConstrainedBox(
                                                        // Force minimum table width equal to container width
                                                        constraints:
                                                            BoxConstraints(
                                                              minWidth:
                                                                  availableWidth,
                                                            ),
                                                        child: DataTable(
                                                          columnSpacing:
                                                              dynamicSpacing,
                                                          horizontalMargin: 24,
                                                          headingRowHeight: 60,
                                                          dataRowHeight: 60,
                                                          headingRowColor:
                                                              MaterialStateProperty.all(
                                                                _secondaryNeon
                                                                    .withOpacity(
                                                                      0.1,
                                                                    ),
                                                              ),
                                                          dividerThickness: 0.5,
                                                          // COLUMNS
                                                          columns:
                                                              _buildColumns(
                                                                isWideScreen,
                                                              ),
                                                          // ROWS
                                                          rows: list
                                                              .map(
                                                                (
                                                                  n,
                                                                ) => _buildRow(
                                                                  n,
                                                                  isWideScreen,
                                                                ),
                                                              )
                                                              .toList(),
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                          ),
                                        ),

                                        const SizedBox(height: 24),

                                        // --- PDF BUTTON ---
                                        SizedBox(
                                          width: isWideScreen
                                              ? 400
                                              : double.infinity,
                                          child: _CyberActionButton(
                                            label: "EKSPOR DATA (PDF)",
                                            icon: Icons.picture_as_pdf_outlined,
                                            color: Colors.redAccent,
                                            onTap: () {
                                              HapticFeedback.heavyImpact();
                                              PdfService().generateRapor(
                                                widget.siswa,
                                                list,
                                              );
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- HEADER ---
  Widget _buildHeader(BuildContext context, bool isWideScreen) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isWideScreen ? 32 : 24,
        vertical: 20,
      ),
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
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.arrow_back_ios_new,
                color: _secondaryNeon,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _GlitchText(
                text: "STUDENT REPORT",
                style: GoogleFonts.outfit(
                  fontSize: isWideScreen ? 28 : 20,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              Text(
                widget.siswa.nama.toUpperCase(),
                style: GoogleFonts.spaceMono(
                  color: _primaryNeon,
                  fontSize: isWideScreen ? 14 : 10,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- COLUMNS ---
  List<DataColumn> _buildColumns(bool isWideScreen) {
    final style = GoogleFonts.outfit(
      color: _secondaryNeon,
      fontWeight: FontWeight.bold,
      fontSize: isWideScreen ? 14 : 12,
      letterSpacing: 1,
    );

    // Helper untuk membuat header Center
    DataColumn centerCol(String label) {
      return DataColumn(
        label: Expanded(
          child: Text(label, style: style, textAlign: TextAlign.center),
        ),
      );
    }

    return [
      DataColumn(label: Text('SUBJECT', style: style)), // Align Left (Default)
      centerCol('ASSIGNMENT'),
      centerCol('MIDTERM'),
      centerCol('FINAL'),
      centerCol('FINAL SCORE'),
      centerCol('GRADE'),
    ];
  }

  // --- ROWS ---
  DataRow _buildRow(Nilai n, bool isWideScreen) {
    final textStyle = GoogleFonts.spaceMono(
      color: Colors.white.withOpacity(0.9),
      fontSize: isWideScreen ? 14 : 12,
    );

    // Helper untuk cell center
    DataCell centerCell(Widget child) {
      return DataCell(Center(child: child));
    }

    return DataRow(
      cells: [
        // Mapel (Left Align)
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              n.mapel.toUpperCase(),
              style: textStyle.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
        // Nilai (Center Align)
        centerCell(Text(n.tugas.toString(), style: textStyle)),
        centerCell(Text(n.uts.toString(), style: textStyle)),
        centerCell(Text(n.uas.toString(), style: textStyle)),
        centerCell(
          Text(
            n.nilaiAkhir.toStringAsFixed(1),
            style: textStyle.copyWith(
              color: _secondaryNeon,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        // Predikat Badge (Center Align)
        centerCell(
          Container(
            width: 40,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _getGradeColor(n.predikat).withOpacity(0.2),
              border: Border.all(color: _getGradeColor(n.predikat), width: 1),
              borderRadius: BorderRadius.circular(6),
              boxShadow: [
                BoxShadow(
                  color: _getGradeColor(n.predikat).withOpacity(0.2),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Text(
              n.predikat,
              style: GoogleFonts.outfit(
                color: _getGradeColor(n.predikat),
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Color _getGradeColor(String grade) {
    if (grade == 'A') return const Color(0xFF00e5ff); // Cyan
    if (grade == 'B') return const Color(0xFFd946ef); // Purple
    if (grade == 'C') return const Color(0xFFF5AF19); // Orange
    return Colors.redAccent;
  }
}

// ============================================================================
// --- SHARED WIDGETS (Copy from Admin/Student Dashboard if not available) ---
// ============================================================================

class _CyberActionButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  final Color color;

  const _CyberActionButton({
    required this.label,
    this.icon,
    required this.onTap,
    required this.color,
  });

  @override
  State<_CyberActionButton> createState() => _CyberActionButtonState();
}

class _CyberActionButtonState extends State<_CyberActionButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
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
        animation: _pressController,
        builder: (context, child) => Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: widget.color.withOpacity(0.2),
              border: Border.all(color: widget.color),
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: widget.color.withOpacity(0.3),
                  blurRadius: 15,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, color: Colors.white, size: 20),
                  const SizedBox(width: 10),
                ],
                Text(
                  widget.label,
                  style: GoogleFonts.spaceMono(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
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
