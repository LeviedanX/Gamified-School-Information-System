// ignore_for_file: deprecated_member_use, unused_field, unused_import, unnecessary_import

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../providers/data_provider.dart';

class GrafikScreen extends StatefulWidget {
  final String siswaId;
  const GrafikScreen({super.key, required this.siswaId});

  @override
  State<GrafikScreen> createState() => _GrafikScreenState();
}

class _GrafikScreenState extends State<GrafikScreen>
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
      duration: const Duration(milliseconds: 1500),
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
          // Background Effects
          const Positioned.fill(child: _WarpStarField()),
          const Positioned.fill(child: _CrtOverlay()),

          Positioned.fill(
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Logic Breakpoint Responsif
                  final bool isWideScreen = constraints.maxWidth > 800;

                  return Center(
                    child: ConstrainedBox(
                      // Batasi lebar maksimal agar tidak terlalu gepeng di monitor ultra-wide
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: Column(
                        children: [
                          _buildHeader(context, isWideScreen),
                          Expanded(
                            // ✅ STREAM UPDATED: Mengambil Data Rata-rata Semester (Map)
                            child: StreamBuilder<Map<String, double>>(
                              stream: prov.streamRataRataNilaiPerSemester(
                                widget.siswaId,
                              ),
                              builder: (context, snapshot) {
                                // 1. Loading State
                                if (!snapshot.hasData) {
                                  return Center(
                                    child: CircularProgressIndicator(
                                      color: _secondaryNeon,
                                    ),
                                  );
                                }

                                final dataMap = snapshot.data!;

                                // 2. Empty State
                                if (dataMap.isEmpty) {
                                  return Center(
                                    child: Text(
                                      'DATA NOT FOUND',
                                      style: GoogleFonts.spaceMono(
                                        color: Colors.white24,
                                        letterSpacing: 2,
                                        fontSize: isWideScreen ? 16 : 12,
                                      ),
                                    ),
                                  );
                                }

                                // 3. Data Processing (Map -> List Entry)
                                // Kita butuh index (0,1,2) untuk X-Axis FL Chart
                                final List<MapEntry<String, double>> dataList =
                                    dataMap.entries.toList();

                                // (Opsional) Sort berdasarkan nama semester jika perlu
                                // dataList.sort((a, b) => a.key.compareTo(b.key));

                                return FadeTransition(
                                  opacity: _entranceController,
                                  child: Padding(
                                    padding: EdgeInsets.all(
                                      isWideScreen ? 32.0 : 24.0,
                                    ),
                                    child: Column(
                                      children: [
                                        // Area Chart
                                        Expanded(
                                          child: Container(
                                            padding: const EdgeInsets.only(
                                              right: 20,
                                              left: 10,
                                              top: 20,
                                              bottom: 10,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(
                                                0xFF14051E,
                                              ).withOpacity(0.4),
                                              border: Border.all(
                                                color: _primaryNeon.withOpacity(
                                                  0.3,
                                                ),
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                            child: BarChart(
                                              _buildChartData(
                                                dataList,
                                                isWideScreen,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 20),
                                        // Footer Label
                                        Text(
                                          "RATA-RATA NILAI PER SEMESTER",
                                          style: GoogleFonts.spaceMono(
                                            color: Colors.grey,
                                            fontSize: isWideScreen ? 12 : 10,
                                            letterSpacing: 2,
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
            child: Icon(
              Icons.arrow_back_ios_new,
              color: _secondaryNeon,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _GlitchText(
                text: "STUDY ANALYTICS",
                style: GoogleFonts.outfit(
                  fontSize: isWideScreen ? 24 : 20,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              Text(
                "PROGRESS SEMESTER",
                style: GoogleFonts.spaceMono(
                  color: _primaryNeon,
                  fontSize: isWideScreen ? 12 : 10,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  BarChartData _buildChartData(
    List<MapEntry<String, double>> dataList,
    bool isWideScreen,
  ) {
    return BarChartData(
      alignment: BarChartAlignment.spaceAround,
      maxY: 100, // Skala nilai maksimal 0-100
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        getDrawingHorizontalLine: (value) =>
            FlLine(color: Colors.white.withOpacity(0.05), strokeWidth: 1),
      ),
      barTouchData: BarTouchData(
        enabled: true,
        touchTooltipData: BarTouchTooltipData(
          getTooltipColor: (group) => Colors.black.withOpacity(0.9),
          tooltipPadding: const EdgeInsets.all(12),
          tooltipMargin: 8,
          // Custom Tooltip Content
          getTooltipItem: (group, groupIndex, rod, rodIndex) {
            // Ambil nama lengkap semester dari dataList menggunakan index X
            final semesterName = dataList[group.x.toInt()].key;
            return BarTooltipItem(
              "$semesterName\n",
              GoogleFonts.spaceMono(
                color: Colors.white70,
                fontWeight: FontWeight.bold,
                fontSize: 10,
              ),
              children: [
                TextSpan(
                  text: "AVG: ${rod.toY.toStringAsFixed(2)}",
                  style: GoogleFonts.spaceMono(
                    color: _secondaryNeon,
                    fontWeight: FontWeight.bold,
                    fontSize: isWideScreen ? 14 : 12,
                  ),
                ),
              ],
            );
          },
        ),
      ),
      titlesData: FlTitlesData(
        show: true,
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            getTitlesWidget: (double value, TitleMeta meta) {
              final index = value.toInt();
              if (index < 0 || index >= dataList.length) return const Text('');

              // Logic Nama Semester
              String label = dataList[index].key.toUpperCase();

              // RESPONSIVE: Singkat label jika layar HP & teks terlalu panjang
              // "GANJIL 2024/2025" -> "GANJI..."
              if (!isWideScreen && label.length > 6) {
                label = "${label.substring(0, 5)}..";
              }

              return Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  label,
                  style: GoogleFonts.spaceMono(
                    color: Colors.white54,
                    fontSize: isWideScreen ? 10 : 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: isWideScreen ? 40 : 30,
            getTitlesWidget: (value, meta) => Text(
              value.toInt().toString(),
              style: GoogleFonts.spaceMono(
                color: Colors.white30,
                fontSize: isWideScreen ? 12 : 10,
              ),
            ),
          ),
        ),
      ),
      borderData: FlBorderData(show: false),
      barGroups: dataList.asMap().entries.map((entry) {
        final index = entry.key;
        final rataRata = entry.value.value;

        // Logic Warna: Biru/Cyan jika >= 75 (KKM), Merah/Oranye jika di bawah
        final isHigh = rataRata >= 75;

        return BarChartGroupData(
          x: index,
          barRods: [
            BarChartRodData(
              toY: rataRata,
              gradient: LinearGradient(
                colors: isHigh
                    ? [_secondaryNeon, Colors.blueAccent]
                    : [Colors.orange, Colors.redAccent],
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
              ),
              // RESPONSIVE: Batang lebih lebar di layar lebar
              width: isWideScreen ? 32 : 16,
              borderRadius: BorderRadius.circular(isWideScreen ? 4 : 2),
              backDrawRodData: BackgroundBarChartRodData(
                show: true,
                toY: 100,
                color: Colors.white.withOpacity(0.05),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }
}

// ============================================================================
// --- HELPER WIDGETS ---
// (Disertakan agar kode langsung jalan tanpa error "Undefined class")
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
