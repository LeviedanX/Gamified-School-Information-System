// ignore_for_file: deprecated_member_use, unused_field, unused_element_parameter, unnecessary_import, use_build_context_synchronously, curly_braces_in_flow_control_structures

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/jadwal.dart';
import '../../models/guru.dart';
import '../../providers/data_provider.dart';

class JadwalFormScreen extends StatefulWidget {
  final Jadwal? jadwal;
  const JadwalFormScreen({super.key, this.jadwal});

  @override
  State<JadwalFormScreen> createState() => _JadwalFormScreenState();
}

class _JadwalFormScreenState extends State<JadwalFormScreen>
    with TickerProviderStateMixin {
  // --- LOGIC CONTROLLERS ---
  final _formKey = GlobalKey<FormState>();
  String? selectedJam;
  String? selectedKelas;
  String? selectedMapel;

  String? _selectedHari;
  String? _selectedGuruId;
  String? _selectedNamaGuru;

  final List<String> _hariList = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
  ];

  final List<String> _jamOptions = [
    '07:00',
    '08:00',
    '09:00',
    '10:00',
    '11:00',
    '12:00',
    '13:00',
    '14:00',
  ];

  final List<String> _kelasOptions = [
    'X A',
    'X B',
    'X C',
    'XI A',
    'XI B',
    'XI C',
    'XII A',
    'XII B',
    'XII C',
  ];

  final List<String> _mapelOptions = [
    'IPA',
    'IPS',
    'Math',
    'Social',
    'Religion',
  ];

  bool _isLoading = false;

  // --- UI/ANIMATION CONTROLLERS ---
  late AnimationController _entranceController;
  final Color _primaryNeon = const Color(0xFFd946ef); // Purple
  final Color _secondaryNeon = const Color(0xFF00e5ff); // Cyan
  final Color _bgVoid = const Color(0xFF05000a);

  @override
  void initState() {
    super.initState();
    // Logic Init Asli
    selectedJam = widget.jadwal?.jam;
    selectedMapel = widget.jadwal?.mataPelajaran;
    selectedKelas = widget.jadwal?.kelas;
    _selectedHari = widget.jadwal?.hari;
    _selectedGuruId = widget.jadwal?.guruId;
    _selectedNamaGuru = widget.jadwal?.namaGuru;

    // Animation Init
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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    // Validasi Tambahan UI
    if (_selectedHari == null || _selectedGuruId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.withOpacity(0.8),
          content: Text(
            'DATA_INVALID: Day and Teacher must be selected.',
            style: GoogleFonts.spaceMono(color: Colors.white),
          ),
        ),
      );
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() => _isLoading = true);

    final provider = context.read<DataProvider>();
    final jadwalBaru = Jadwal(
      id: widget.jadwal?.id ?? '',
      hari: _selectedHari!,
      jam: selectedJam!,
      mataPelajaran: selectedMapel!,
      kelas: selectedKelas!,
      guruId: _selectedGuruId!,
      namaGuru: _selectedNamaGuru ?? 'Guru',
    );

    try {
      if (widget.jadwal == null) {
        await provider.tambahJadwal(jadwalBaru);
      } else {
        await provider.editJadwal(jadwalBaru);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red.withOpacity(0.8),
            content: Text('SYSTEM ERROR: $e', style: GoogleFonts.spaceMono()),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<DataProvider>();
    final String title = widget.jadwal == null ? 'ADD' : 'EDIT';

    return Scaffold(
      backgroundColor: _bgVoid,
      // [UX FIX] 1. GestureDetector tutup keyboard
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          children: [
            // 1. Background Effects
            const Positioned.fill(child: _WarpStarField()),
            const Positioned.fill(child: _CrtOverlay()),

            // 2. Main Content
            Positioned.fill(
              child: SafeArea(
                child: FadeTransition(
                  opacity: _entranceController,
                  child: Center(
                    // [RESPONSIVE FIX] Batasi lebar di Desktop
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 600),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        physics: const BouncingScrollPhysics(),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildBackButton(context),
                              const SizedBox(height: 20),

                              // [RESPONSIVE FIX] FittedBox Header
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: _buildGlitchHeader(title),
                              ),

                              const SizedBox(height: 8),
                              Text(
                                "Time Settlement",
                                style: GoogleFonts.spaceMono(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 40),

                              // --- FORM CONTAINER ---
                              _buildHoloContainer(
                                child: Column(
                                  children: [
                                    // Dropdown Hari
                                    _buildCyberDropdown(
                                      value: _selectedHari,
                                      // [LOGIC FIX] Disable saat loading
                                      enabled: !_isLoading,
                                      items: _hariList.map((hari) {
                                        return DropdownMenuItem(
                                          value: hari,
                                          child: Text(hari),
                                        );
                                      }).toList(),
                                      label: 'D-DAY',
                                      icon: Icons.calendar_today_outlined,
                                      onChanged: (val) =>
                                          setState(() => _selectedHari = val),
                                    ),
                                    const SizedBox(height: 20),

                                    // Dropdown Jam
                                    _buildCyberDropdown(
                                      value: selectedJam,
                                      enabled: !_isLoading,
                                      items: _jamOptions.map((jam) {
                                        return DropdownMenuItem(
                                          value: jam,
                                          child: Text(jam),
                                        );
                                      }).toList(),
                                      label: 'TIME (HOUR)',
                                      icon: Icons.access_time,
                                      onChanged: (val) =>
                                          setState(() => selectedJam = val),
                                    ),
                                    const SizedBox(height: 20),

                                    // Dropdown Kelas
                                    _buildCyberDropdown(
                                      value: selectedKelas,
                                      enabled: !_isLoading,
                                      items: _kelasOptions.map((kelas) {
                                        return DropdownMenuItem(
                                          value: kelas,
                                          child: Text(kelas),
                                        );
                                      }).toList(),
                                      label: 'TARGET CLASS',
                                      icon: Icons.meeting_room_outlined,
                                      onChanged: (val) =>
                                          setState(() => selectedKelas = val),
                                    ),
                                    const SizedBox(height: 20),

                                    // Dropdown Mapel
                                    _buildCyberDropdown(
                                      value: selectedMapel,
                                      enabled: !_isLoading,
                                      items: _mapelOptions.map((mapel) {
                                        return DropdownMenuItem(
                                          value: mapel,
                                          child: Text(mapel),
                                        );
                                      }).toList(),
                                      label: 'SUBJECT',
                                      icon: Icons.book_outlined,
                                      onChanged: (val) =>
                                          setState(() => selectedMapel = val),
                                    ),
                                    const SizedBox(height: 20),

                                    // Dropdown Guru (Stream)
                                    StreamBuilder<List<Guru>>(
                                      stream: provider.listGuruStream,
                                      builder: (context, snapshot) {
                                        if (!snapshot.hasData) {
                                          return const LinearProgressIndicator();
                                        }
                                        final guruList = snapshot.data!;
                                        return _buildCyberDropdown(
                                          value: _selectedGuruId,
                                          label: 'TEACHER',
                                          icon:
                                              Icons.person_pin_circle_outlined,
                                          enabled: !_isLoading,
                                          items: guruList.map((guru) {
                                            return DropdownMenuItem(
                                              value: guru.id,
                                              child: Text(
                                                '${guru.nama} (${guru.mataPelajaran})',
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            );
                                          }).toList(),
                                          onChanged: (val) {
                                            final guru = guruList.firstWhere(
                                              (g) => g.id == val,
                                            );
                                            setState(() {
                                              _selectedGuruId = val;
                                              _selectedNamaGuru = guru.nama;
                                            });
                                          },
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 40),

                              // --- BUTTON ---
                              _CyberActionButton(
                                label: _isLoading
                                    ? 'PROCESSING...'
                                    : 'SAVE SCHEDULE',
                                isLoading: _isLoading,
                                onTap: _isLoading ? null : _save,
                                color: _secondaryNeon,
                              ),
                              const SizedBox(height: 50),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- UI COMPONENTS ---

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

  Widget _buildCyberDropdown({
    required String? value,
    required List<DropdownMenuItem<String>> items,
    required String label,
    required IconData icon,
    required Function(String?) onChanged,
    bool enabled = true, // [TAMBAHAN]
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
        DropdownButtonFormField<String>(
          value: value,
          items: items,
          // Logic disable dropdown: set onChanged ke null
          onChanged: enabled ? onChanged : null,
          icon: Icon(
            Icons.arrow_drop_down,
            color: enabled ? _secondaryNeon : Colors.grey,
          ),
          dropdownColor: const Color(0xFF14051E),
          style: GoogleFonts.outfit(
            color: enabled ? Colors.white : Colors.white38,
            fontSize: 16,
          ),
          decoration: _cyberInputDecoration(icon, null, enabled),
        ),
      ],
    );
  }

  InputDecoration _cyberInputDecoration(
    IconData icon,
    String? hint,
    bool enabled,
  ) {
    return InputDecoration(
      filled: true,
      fillColor: enabled
          ? Colors.black.withOpacity(0.3)
          : Colors.black.withOpacity(0.1),
      hintText: hint,
      hintStyle: GoogleFonts.spaceMono(color: Colors.white24, fontSize: 12),
      prefixIcon: Icon(
        icon,
        color: enabled ? Colors.white54 : Colors.white24,
        size: 20,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.05)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: _secondaryNeon, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.redAccent.withOpacity(0.5)),
      ),
      errorStyle: GoogleFonts.spaceMono(color: Colors.redAccent, fontSize: 10),
    );
  }
}

// ============================================================================
// --- HELPER WIDGETS (SAMA SEPERTI SEBELUMNYA) ---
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
    for (int i = 0; i < 200; i++) _stars.add(_Star());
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
