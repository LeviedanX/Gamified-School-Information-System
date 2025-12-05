// ignore_for_file: deprecated_member_use, unused_field, unused_element_parameter, unnecessary_import, use_build_context_synchronously

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/siswa.dart';
import '../../models/jadwal.dart';
import '../../models/nilai.dart';
import '../../providers/data_provider.dart';

class InputNilaiForm extends StatefulWidget {
  final Siswa siswa;
  final Jadwal jadwal;
  const InputNilaiForm({super.key, required this.siswa, required this.jadwal});

  @override
  State<InputNilaiForm> createState() => _InputNilaiFormState();
}

class _InputNilaiFormState extends State<InputNilaiForm>
    with TickerProviderStateMixin {
  // --- LOGIC CONTROLLERS ---
  final _semesterCtrl = TextEditingController();
  final _tugasCtrl = TextEditingController();
  final _utsCtrl = TextEditingController();
  final _uasCtrl = TextEditingController();

  String? _existingId;
  double _nilaiAkhir = 0;
  String _predikat = '-';
  bool _isLoading = true;

  // --- UI/ANIMATION CONTROLLERS ---
  late AnimationController _entranceController;
  final Color _primaryNeon = const Color(0xFFd946ef); // Purple
  final Color _secondaryNeon = const Color(0xFF00e5ff); // Cyan
  final Color _bgVoid = const Color(0xFF05000a);

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();
    _loadData();
  }

  @override
  void dispose() {
    _semesterCtrl.dispose();
    _tugasCtrl.dispose();
    _utsCtrl.dispose();
    _uasCtrl.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  void _loadData() async {
    final provider = context.read<DataProvider>();
    final nilai = await provider.ambilNilaiSiswa(
      widget.siswa.id,
      widget.jadwal.mataPelajaran,
    );

    if (nilai != null) {
      _existingId = nilai.id;
      _semesterCtrl.text = nilai.semester;
      _tugasCtrl.text = nilai.tugas.toString();
      _utsCtrl.text = nilai.uts.toString();
      _uasCtrl.text = nilai.uas.toString();
      _hitung();
    } else {
      _semesterCtrl.text = "Ganjil 2024/2025";
    }
    if (mounted) setState(() => _isLoading = false);
  }

  void _hitung() {
    double t = double.tryParse(_tugasCtrl.text) ?? 0;
    double uts = double.tryParse(_utsCtrl.text) ?? 0;
    double uas = double.tryParse(_uasCtrl.text) ?? 0;

    setState(() {
      _nilaiAkhir = Nilai.hitungAkhir(t, uts, uas);
      _predikat = Nilai.konversiPredikat(_nilaiAkhir);
    });
  }

  Future<void> _simpan() async {
    setState(() => _isLoading = true);
    HapticFeedback.mediumImpact();

    final provider = context.read<DataProvider>();

    final nilaiObj = Nilai(
      id: _existingId ?? '',
      siswaId: widget.siswa.id,
      guruId: widget.jadwal.guruId,
      mapel: widget.jadwal.mataPelajaran,
      semester: _semesterCtrl.text.isEmpty ? 'Ganjil 2024' : _semesterCtrl.text,
      tugas: double.tryParse(_tugasCtrl.text) ?? 0,
      uts: double.tryParse(_utsCtrl.text) ?? 0,
      uas: double.tryParse(_uasCtrl.text) ?? 0,
      nilaiAkhir: _nilaiAkhir,
      predikat: _predikat,
    );

    try {
      await provider.simpanNilai(nilaiObj);
      if (mounted) {
        setState(() => _isLoading = false);
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: _secondaryNeon.withOpacity(0.8),
            content: Text(
              'DATA SAVED: Nilai Updated Successfully',
              style: GoogleFonts.spaceMono(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('ERROR: $e', style: GoogleFonts.spaceMono())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgVoid,
      body: Stack(
        children: [
          // 1. Background Effects
          const Positioned.fill(child: _WarpStarField()),
          const Positioned.fill(child: _CrtOverlay()),

          // 2. Main Content
          Positioned.fill(
            child: SafeArea(
              child: FadeTransition(
                opacity: _entranceController,
                child: _isLoading
                    ? Center(
                        child: CircularProgressIndicator(color: _secondaryNeon),
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          // Breakpoint logic
                          final bool isWideScreen = constraints.maxWidth > 800;

                          return Center(
                            child: ConstrainedBox(
                              // Max width ditingkatkan agar muat layout side-by-side
                              constraints: BoxConstraints(
                                maxWidth: isWideScreen ? 1100 : 600,
                              ),
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.all(24),
                                physics: const BouncingScrollPhysics(),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildHeaderSection(context),
                                    const SizedBox(height: 40),

                                    // Responsive Layout Switching
                                    if (isWideScreen)
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(child: _buildScoreSection()),
                                          const SizedBox(width: 40),
                                          Expanded(child: _buildFormSection()),
                                        ],
                                      )
                                    else
                                      Column(
                                        children: [
                                          _buildScoreSection(),
                                          const SizedBox(height: 30),
                                          _buildFormSection(),
                                        ],
                                      ),

                                    const SizedBox(height: 50),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- EXTRACTED WIDGET BUILDERS FOR RESPONSIVENESS ---

  Widget _buildHeaderSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBackButton(context),
        const SizedBox(height: 20),
        _buildGlitchHeader("INPUT NILAI"),
        const SizedBox(height: 8),
        Text(
          "Student: ${widget.siswa.nama} | Subject: ${widget.jadwal.mataPelajaran}",
          style: GoogleFonts.spaceMono(
            color: _secondaryNeon,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildScoreSection() {
    return _buildHoloContainer(
      child: Column(
        children: [
          Text(
            "KALKULASI NILAI AKHIR",
            style: GoogleFonts.spaceMono(
              color: Colors.grey,
              fontSize: 10,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _nilaiAkhir.toStringAsFixed(1),
                style: GoogleFonts.outfit(
                  fontSize: 56,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  height: 1,
                  shadows: [
                    BoxShadow(
                      color: _primaryNeon.withOpacity(0.8),
                      blurRadius: 20,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getPredikatColor(_predikat).withOpacity(0.2),
                    border: Border.all(color: _getPredikatColor(_predikat)),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    "GRADE: $_predikat",
                    style: GoogleFonts.spaceMono(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _getPredikatColor(_predikat),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFormSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildCyberTextField(
          controller: _semesterCtrl,
          label: 'SEMESTER',
          icon: Icons.calendar_today_outlined,
          // Tidak perlu onChanged untuk hitung nilai
        ),
        const SizedBox(height: 16),

        Text(
          "BOBOT PENILAIAN",
          style: GoogleFonts.spaceMono(
            color: Colors.white54,
            fontSize: 12,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildCyberTextField(
                controller: _tugasCtrl,
                label: 'TUGAS (30%)',
                icon: Icons.assignment_outlined,
                onChanged: (_) => _hitung(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildCyberTextField(
                controller: _utsCtrl,
                label: 'UTS (30%)',
                icon: Icons.edit_note,
                onChanged: (_) => _hitung(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildCyberTextField(
          controller: _uasCtrl,
          label: 'UAS (40%)',
          icon: Icons.school_outlined,
          onChanged: (_) => _hitung(),
        ),
        const SizedBox(height: 40),
        _CyberActionButton(
          label: _isLoading ? 'UPLOADING...' : 'SAVE TO DB',
          isLoading: _isLoading,
          onTap: _isLoading ? null : _simpan,
          color: _secondaryNeon,
        ),
      ],
    );
  }

  Color _getPredikatColor(String p) {
    if (p == 'A') return const Color(0xFF00e5ff); // Cyan
    if (p == 'B') return const Color(0xFFd946ef); // Purple
    if (p == 'C') return Colors.orangeAccent;
    if (p == 'D') return Colors.redAccent;
    return Colors.grey;
  }

  // --- UI COMPONENTS (ASLI - TIDAK DIUBAH) ---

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
        colors: [Colors.white, _primaryNeon],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(bounds),
      child: _GlitchText(
        text: text,
        style: GoogleFonts.outfit(
          fontSize: 32,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          height: 1.0,
        ),
      ),
    );
  }

  Widget _buildHoloContainer({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF14051E).withOpacity(0.6),
        border: Border.all(color: _primaryNeon.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: _primaryNeon.withOpacity(0.05), blurRadius: 20),
        ],
      ),
      child: child,
    );
  }

  Widget _buildCyberTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.spaceMono(
            color: _secondaryNeon.withOpacity(0.8),
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          onChanged: onChanged,
          style: GoogleFonts.outfit(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          cursorColor: _secondaryNeon,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.black.withOpacity(0.3),
            prefixIcon: Icon(icon, color: Colors.white54, size: 20),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 16,
              horizontal: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: _secondaryNeon, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// --- HELPER WIDGETS (ASLI - TIDAK DIUBAH) ---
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

class _CyberActionButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final bool isLoading;
  final Color color;
  const _CyberActionButton({
    required this.label,
    this.onTap,
    this.isLoading = false,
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
      onTapDown: widget.onTap != null
          ? (_) => _pressController.forward()
          : null,
      onTapUp: widget.onTap != null
          ? (_) {
              _pressController.reverse();
              widget.onTap!();
            }
          : null,
      onTapCancel: () => _pressController.reverse(),
      child: AnimatedBuilder(
        animation: _pressController,
        builder: (context, child) => Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: BoxDecoration(
              color: widget.onTap == null
                  ? Colors.grey.withOpacity(0.1)
                  : widget.color.withOpacity(0.1),
              border: Border.all(
                color: widget.onTap == null ? Colors.grey : widget.color,
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(4),
              boxShadow: widget.onTap == null
                  ? []
                  : [
                      BoxShadow(
                        color: widget.color.withOpacity(0.3),
                        blurRadius: 15,
                        spreadRadius: 1,
                      ),
                    ],
            ),
            child: Center(
              child: widget.isLoading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: widget.color,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      widget.label,
                      style: GoogleFonts.spaceMono(
                        color: widget.onTap == null
                            ? Colors.grey
                            : Colors.white,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                        fontSize: 14,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
