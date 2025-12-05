// ignore_for_file: deprecated_member_use, unused_field, unused_element_parameter, unnecessary_import, use_build_context_synchronously

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/pengumuman.dart';
import '../../providers/data_provider.dart';
import '../../services/notification_service.dart';

class PengumumanFormScreen extends StatefulWidget {
  const PengumumanFormScreen({super.key});

  @override
  State<PengumumanFormScreen> createState() => _PengumumanFormScreenState();
}

class _PengumumanFormScreenState extends State<PengumumanFormScreen>
    with TickerProviderStateMixin {
  // --- LOGIC CONTROLLERS ---
  final _formKey = GlobalKey<FormState>();
  final _judulCtrl = TextEditingController();
  final _isiCtrl = TextEditingController();
  bool _isLoading = false;

  // --- UI/ANIMATION CONTROLLERS ---
  late AnimationController _entranceController;
  final Color _primaryNeon = const Color(0xFFd946ef); // Purple
  final Color _secondaryNeon = const Color(0xFF00e5ff); // Cyan
  final Color _bgVoid = const Color(0xFF05000a);

  @override
  void initState() {
    super.initState();
    // Init Animation
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();
  }

  @override
  void dispose() {
    _judulCtrl.dispose();
    _isiCtrl.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    HapticFeedback.mediumImpact();
    setState(() => _isLoading = true);

    final p = Pengumuman(
      id: '',
      judul: _judulCtrl.text.trim(),
      isi: _isiCtrl.text.trim(),
      tanggal: DateTime.now(),
    );

    try {
      // 1. Simpan ke Database/Provider
      await context.read<DataProvider>().tambahPengumuman(p);

      // 2. Trigger Notifikasi
      await NotificationService().showNotification(
        id: 0,
        title: 'UPDATE SYSTEM: PENGUMUMAN BARU',
        body: p.judul,
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: _secondaryNeon.withOpacity(0.8),
            content: Text(
              'DATA TRANSMITTED: Pengumuman Terbit',
              style: GoogleFonts.spaceMono(color: Colors.black),
            ),
          ),
        );
      }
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
                    // [RESPONSIVE] ConstrainedBox max 600px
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
                                child: _buildGlitchHeader("ANNOUNCE...."),
                              ),

                              const SizedBox(height: 8),
                              Text(
                                "Important Broadcast.",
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
                                    // Input Judul
                                    _buildCyberTextField(
                                      controller: _judulCtrl,
                                      label: 'TITLE',
                                      icon: Icons.title,
                                      hint: 'Insert headline...',
                                      maxLength: 50,
                                      // [LOGIC FIX] Disable saat loading
                                      enabled: !_isLoading,
                                      validator: (v) {
                                        if (v!.isEmpty) {
                                          return 'Title should be answered';
                                        }
                                        if (v.length > 50) {
                                          return 'Title max 50 characters';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 20),

                                    // Input Isi
                                    _buildCyberTextField(
                                      controller: _isiCtrl,
                                      label: 'INFORMATION',
                                      icon: Icons.notes,
                                      hint: 'Detail announcement here...',
                                      maxLines: 5,
                                      maxLength: 255,
                                      enabled: !_isLoading,
                                      validator: (v) {
                                        if (v!.isEmpty) return 'Should answer';
                                        if (v.length > 255) {
                                          return 'Information max 255 characters';
                                        }
                                        return null;
                                      },
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 40),

                              // --- BUTTON ---
                              _CyberActionButton(
                                label: _isLoading
                                    ? 'TRANSMITTING...'
                                    : 'SUBMITTING',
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

  Widget _buildCyberTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    int maxLines = 1,
    int? maxLength,
    bool enabled = true, // [TAMBAHAN]
    String? Function(String?)? validator,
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
          maxLines: maxLines,
          maxLength: maxLength,
          enabled: enabled, // [IMPLEMENTASI]
          style: GoogleFonts.outfit(
            color: enabled ? Colors.white : Colors.white38,
            fontSize: 16,
          ),
          cursorColor: _secondaryNeon,
          validator: validator,
          decoration: _cyberInputDecoration(icon, hint, enabled),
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
      prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
      alignLabelWithHint: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
      ),
      disabledBorder: OutlineInputBorder(
        // [STYLE DISABLED]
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
// --- HELPER WIDGETS (VISUAL EFFECTS) ---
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
