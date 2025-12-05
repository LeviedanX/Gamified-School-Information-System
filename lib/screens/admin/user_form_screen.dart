// ignore_for_file: deprecated_member_use, unused_field, unused_element_parameter, unnecessary_import, use_build_context_synchronously, curly_braces_in_flow_control_structures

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
import '../../models/siswa.dart';
import '../../models/guru.dart';

class UserFormScreen extends StatefulWidget {
  const UserFormScreen({super.key});

  @override
  State<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen>
    with TickerProviderStateMixin {
  // --- LOGIC CONTROLLERS ---
  final _formKey = GlobalKey<FormState>();

  // Controller Login
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  // Controller Siswa
  final _nisCtrl = TextEditingController();
  final _namaSiswaCtrl = TextEditingController();
  String? selectedKelas;
  String? selectedJurusan;

  // Dropdown options
  static const List<String> kelasOptions = [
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
  static const List<String> jurusanOptions = [
    'IPA',
    'IPS',
    'Math',
    'Social',
    'Religion',
  ];
  static const List<String> mapelOptions = [
    'IPA',
    'IPS',
    'Math',
    'Social',
    'Religion',
  ];
  static const int nameMaxLength = 60;
  static final RegExp _nameRegex =
      RegExp(r'^[a-zA-Z ]{1,' '$nameMaxLength' r'}$');

  // Controller Guru
  final _nipCtrl = TextEditingController();
  final _namaGuruCtrl = TextEditingController();
  String? _selectedMapelGuru;

  String _selectedRole = 'siswa';
  String? _selectedRefId;

  bool _isCreateNewProfile = false;
  bool _isLoading = false;

  // --- UI CONTROLLERS ---
  late AnimationController _entranceController;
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
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _nisCtrl.dispose();
    _namaSiswaCtrl.dispose();
    _nipCtrl.dispose();
    _namaGuruCtrl.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedRole != 'admin' &&
        !_isCreateNewProfile &&
        _selectedRefId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.withOpacity(0.8),
          content: Text(
            'DATA_MISSING: Select student/teacher data or enable new mode!',
            style: GoogleFonts.spaceMono(color: Colors.white),
          ),
        ),
      );
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() => _isLoading = true);

    final authProv = context.read<AuthProvider>();
    final dataProv = context.read<DataProvider>();
    String? finalRefId = _selectedRefId;

    try {
      // 1. Simpan Data Baru (Jika Mode Create New)
      if (_isCreateNewProfile && _selectedRole != 'admin') {
        if (_selectedRole == 'siswa') {
          finalRefId = await dataProv.tambahSiswa(
            Siswa(
              id: '',
              nis: _nisCtrl.text.trim(),
              nama: _namaSiswaCtrl.text.trim(),
              kelas: selectedKelas!,
              jurusan: selectedJurusan!,
            ),
          );
        } else if (_selectedRole == 'guru') {
          if (_selectedMapelGuru == null || _selectedMapelGuru!.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: Colors.red.withOpacity(0.8),
                content: Text(
                  'DATA_MISSING: Subject must be selected.',
                  style: GoogleFonts.spaceMono(color: Colors.white),
                ),
              ),
            );
            setState(() => _isLoading = false);
            return;
          }
          finalRefId = await dataProv.tambahGuru(
            Guru(
              id: '',
              nip: _nipCtrl.text.trim(),
              nama: _namaGuruCtrl.text.trim(),
              mataPelajaran: _selectedMapelGuru ?? '',
            ),
          );
        }
      }

      // 2. Register User Auth
      final success = await authProv.registerUser(
        _emailCtrl.text.trim(),
        _passCtrl.text.trim(),
        _selectedRole,
        finalRefId,
      );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: _secondaryNeon.withOpacity(0.8),
            content: Text(
              'Account created successfully.',
              style: GoogleFonts.spaceMono(color: Colors.black),
            ),
          ),
        );
        Navigator.pop(context);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text(
              'AUTH FAILED: ${authProv.errorMessage}',
              style: GoogleFonts.spaceMono(),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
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
    final dataProv = context.read<DataProvider>();

    return Scaffold(
      backgroundColor: _bgVoid,
      // [UX FIX] 1. Global Unfocus
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          children: [
            const Positioned.fill(child: _WarpStarField()),
            const Positioned.fill(child: _CrtOverlay()),

            Positioned.fill(
              child: SafeArea(
                child: FadeTransition(
                  opacity: _entranceController,
                  child: Center(
                    // [RESPONSIVE FIX] Batasi lebar form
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

                              // [RESPONSIVE FIX] Header aman
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: _buildGlitchHeader("REGISTRATION"),
                              ),

                              const SizedBox(height: 8),
                              Text(
                                "Create user account & profile.",
                                style: GoogleFonts.spaceMono(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 30),

                              // --- BAGIAN 1: PILIH PERAN ---
                              _buildHoloContainer(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildSectionTitle('1. SELECT USER TYPE'),
                                    const SizedBox(height: 15),
                                    _buildCyberDropdown(
                                      value: _selectedRole,
                                      // [LOGIC FIX] Disable saat loading
                                      enabled: !_isLoading,
                                      items: const [
                                        DropdownMenuItem(
                                          value: 'siswa',
                                          child: Text('STUDENT'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'guru',
                                          child: Text('TEACHER'),
                                        ),
                                      ],
                                      label: 'SELECT ROLE (USER TYPE)',
                                      icon: Icons.shield_outlined,
                                      onChanged: (val) {
                                        setState(() {
                                          _selectedRole = val!;
                                          _selectedRefId = null;
                                          if (_selectedRole == 'admin') {
                                            _isCreateNewProfile = false;
                                          }
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),

                              // --- BAGIAN 2: DATA PROFIL ---
                              if (_selectedRole != 'admin') ...[
                                _buildHoloContainer(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _buildSectionTitle('2. PROFILE'),
                                      const SizedBox(height: 15),

                                      // Toggle Switch
                                      _buildCyberToggle(),
                                      const SizedBox(height: 20),

                                      // Form Switcher
                                      AnimatedSwitcher(
                                        duration: const Duration(
                                          milliseconds: 300,
                                        ),
                                        child: !_isCreateNewProfile
                                            ? _buildDropdownPilihData(dataProv)
                                            : _buildFormInputBaru(),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 20),
                              ],

                              // --- BAGIAN 3: LOGIN ---
                              _buildHoloContainer(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildSectionTitle('3. LOGIN CREDENTIALS'),
                                    const SizedBox(height: 15),
                                    _buildCyberTextField(
                                      controller: _emailCtrl,
                                      label: 'EMAIL ACCESS',
                                      icon: Icons.alternate_email,
                                      hint: 'user@school.id',
                                      enabled: !_isLoading,
                                      validator: (v) =>
                                          v!.contains('@school.id')
                                          ? null
                                          : 'Invalid format',
                                    ),
                                    const SizedBox(height: 20),
                                    _buildCyberTextField(
                                      controller: _passCtrl,
                                      label: 'PASSWORD',
                                      icon: Icons.lock_outline,
                                      isObscure: true,
                                      hint: 'Min 8 characters',
                                      enabled: !_isLoading,
                                      validator: (v) =>
                                          v!.length < 8 ? 'Too short' : null,
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 40),

                              // --- BUTTON ---
                              _CyberActionButton(
                                label: _isLoading
                                    ? 'ENCRYPTING...'
                                    : 'INITIALIZE ACCOUNT',
                                isLoading: _isLoading,
                                onTap: _isLoading ? null : _submit,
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

  // --- WIDGET HELPERS ---

  Widget _buildDropdownPilihData(DataProvider prov) {
    // Stream Builder logic sama, hanya tambah parameter enabled
    if (_selectedRole == 'siswa') {
      return StreamBuilder<List<Siswa>>(
        stream: prov.listSiswaStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const LinearProgressIndicator();
          final list = snapshot.data!;
          if (list.isEmpty) return _emptyDataText();

          return _buildCyberDropdown(
            value: _selectedRefId,
            label: 'SELECT STUDENT',
            icon: Icons.person_search,
            enabled: !_isLoading,
            items: list
                .map(
                  (s) => DropdownMenuItem(
                    value: s.id,
                    child: Text(
                      '${s.nama} (${s.kelas})',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (val) => setState(() => _selectedRefId = val),
          );
        },
      );
    } else {
      return StreamBuilder<List<Guru>>(
        stream: prov.listGuruStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const LinearProgressIndicator();
          final list = snapshot.data!;
          if (list.isEmpty) return _emptyDataText();

          return _buildCyberDropdown(
            value: _selectedRefId,
            label: 'SELECT TEACHER',
            icon: Icons.person_search,
            enabled: !_isLoading,
            items: list
                .map(
                  (g) => DropdownMenuItem(
                    value: g.id,
                    child: Text(
                      '${g.nama} (${g.nip})',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (val) => setState(() => _selectedRefId = val),
          );
        },
      );
    }
  }

  Widget _emptyDataText() {
    return Text(
      "DATABASE EMPTY",
      style: GoogleFonts.spaceMono(color: Colors.white54),
    );
  }

  Widget _buildFormInputBaru() {
    if (_selectedRole == 'siswa') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "> INPUT NEW DATA:",
            style: GoogleFonts.spaceMono(color: _secondaryNeon, fontSize: 12),
          ),
          const SizedBox(height: 15),
          _buildCyberTextField(
            controller: _nisCtrl,
            label: 'NIS',
            icon: Icons.badge_outlined,
            enabled: !_isLoading,
            isNumber: true,
            maxLength: 22,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
              LengthLimitingTextInputFormatter(22),
            ],
            validator: (v) {
              final val = v?.trim() ?? '';
              if (val.isEmpty) return 'Wajib isi';
              if (!RegExp(r'^[0-9]{1,22}$').hasMatch(val)) {
                return 'Hanya angka (max 22)';
              }
              return null;
            },
          ),
          const SizedBox(height: 15),
          _buildCyberTextField(
            controller: _namaSiswaCtrl,
            label: 'NAME',
            icon: Icons.person_outline,
            enabled: !_isLoading,
            maxLength: nameMaxLength,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
              LengthLimitingTextInputFormatter(nameMaxLength),
            ],
            validator: (v) {
              final val = v?.trim() ?? '';
              if (val.isEmpty) return 'Should be answered';
              if (!_nameRegex.hasMatch(val)) {
                return 'Hanya huruf & spasi (max $nameMaxLength)';
              }
              return null;
            },
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: _buildCyberDropdown(
                  value: selectedKelas,
                  label: 'CLASS',
                  icon: Icons.class_outlined,
                  enabled: !_isLoading,
                  items: kelasOptions
                      .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                      .toList(),
                  onChanged: (val) => setState(() => selectedKelas = val),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildCyberDropdown(
                  value: selectedJurusan,
                  label: 'MAJOR',
                  icon: Icons.science_outlined,
                  enabled: !_isLoading,
                  items: jurusanOptions
                      .map((j) => DropdownMenuItem(value: j, child: Text(j)))
                      .toList(),
                  onChanged: (val) => setState(() => selectedJurusan = val),
                ),
              ),
            ],
          ),
        ],
      );
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "> INPUT NEW DATA:",
            style: GoogleFonts.spaceMono(color: _primaryNeon, fontSize: 12),
          ),
          const SizedBox(height: 15),
          _buildCyberTextField(
            controller: _nipCtrl,
            label: 'NIP',
            icon: Icons.badge_outlined,
            enabled: !_isLoading,
            isNumber: true,
            maxLength: 22,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
              LengthLimitingTextInputFormatter(22),
            ],
            validator: (v) {
              final val = v?.trim() ?? '';
              if (val.isEmpty) return 'Wajib isi';
              if (!RegExp(r'^[0-9]{1,22}$').hasMatch(val)) {
                return 'Hanya angka (max 22)';
              }
              return null;
            },
          ),
          const SizedBox(height: 15),
          _buildCyberTextField(
            controller: _namaGuruCtrl,
            label: 'NAME',
            icon: Icons.person_outline,
            enabled: !_isLoading,
            maxLength: nameMaxLength,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
              LengthLimitingTextInputFormatter(nameMaxLength),
            ],
            validator: (v) {
              final val = v?.trim() ?? '';
              if (val.isEmpty) return 'Wajib isi';
              if (!_nameRegex.hasMatch(val)) {
                return 'Hanya huruf & spasi (max $nameMaxLength)';
              }
              return null;
            },
          ),
          const SizedBox(height: 15),
          _buildCyberDropdown(
            value: _selectedMapelGuru,
            label: 'SPESIALIZE AT',
            icon: Icons.book_outlined,
            enabled: !_isLoading,
            items: mapelOptions
                .map(
                  (j) => DropdownMenuItem<String>(
                    value: j,
                    child: Text(j),
                  ),
                )
                .toList(),
            onChanged: (val) => setState(() => _selectedMapelGuru = val),
          ),
        ],
      );
    }
  }

  // --- STYLING WIDGETS ---

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.spaceMono(
        color: Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: 14,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildCyberToggle() {
    return Container(
      height: 45,
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              // [LOGIC FIX] Disable toggle saat loading
              onTap: _isLoading
                  ? null
                  : () => setState(() {
                      _isCreateNewProfile = false;
                      _selectedRefId = null;
                    }),
              child: Container(
                decoration: BoxDecoration(
                  color: !_isCreateNewProfile
                      ? _secondaryNeon.withOpacity(0.2)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(7),
                  border: !_isCreateNewProfile
                      ? Border.all(color: _secondaryNeon)
                      : null,
                ),
                child: Center(
                  child: Text(
                    "SELECT EXISTING DATA",
                    style: GoogleFonts.spaceMono(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: !_isCreateNewProfile ? Colors.white : Colors.grey,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: _isLoading
                  ? null
                  : () => setState(() => _isCreateNewProfile = true),
              child: Container(
                decoration: BoxDecoration(
                  color: _isCreateNewProfile
                      ? _primaryNeon.withOpacity(0.2)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(7),
                  border: _isCreateNewProfile
                      ? Border.all(color: _primaryNeon)
                      : null,
                ),
                child: Center(
                  child: Text(
                    "CREATE NEW DATA",
                    style: GoogleFonts.spaceMono(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: _isCreateNewProfile ? Colors.white : Colors.grey,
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
      padding: const EdgeInsets.all(20),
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
    bool isObscure = false,
    bool enabled = true, // [TAMBAHAN]
    String? Function(String?)? validator,
    bool isNumber = false,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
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
          enabled: enabled, // [IMPLEMENTASI]
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          maxLengthEnforcement: MaxLengthEnforcement.enforced,
          style: GoogleFonts.outfit(
            color: enabled ? Colors.white : Colors.white38,
            fontSize: 16,
          ),
          cursorColor: _secondaryNeon,
          validator: validator,
          obscureText: isObscure,
          decoration: _cyberInputDecoration(icon, hint, enabled),
        ),
      ],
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
          onChanged: enabled ? onChanged : null,
          icon: Icon(
            Icons.arrow_drop_down,
            color: enabled ? _secondaryNeon : Colors.grey,
          ),
          dropdownColor: const Color(0xFF14051E),
          isExpanded: true,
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
// --- HELPER WIDGETS (COPY PASTE DARI SEBELUMNYA) ---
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
