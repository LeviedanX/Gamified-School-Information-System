// ignore_for_file: deprecated_member_use, use_build_context_synchronously, curly_braces_in_flow_control_structures

import 'dart:async';
import 'dart:io'; // For exit(0) on desktop
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart'; // For kIsWeb
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // For SystemNavigator
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
// [IMPORTANT] Import SettingsProvider
import '../../providers/settings_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

enum ViewState { booting, menu, settings, input, success, blackout }

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  // --- LOGIC AUTH ---
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isObscure = true;

  // [FIX] LOCAL SETTINGS VARIABLES HAVE BEEN REMOVED HERE
  // We now purely rely on SettingsProvider

  // --- VISUAL STATE ---
  ViewState _currentView = ViewState.booting;

  // Animation Controllers
  late AnimationController _starController;
  late AnimationController _colorCycleController;
  late AnimationController _crtTurnOnController;
  late Animation<double> _crtScaleY;
  late Animation<double> _crtOpacity;

  final List<_Star> _stars = [];
  double _warpSpeed = 2.0;
  double _targetWarpSpeed = 2.0;

  // Boot Log Vars
  final List<String> _bootLogs = [];
  final List<String> _allLogs = [
    "Loading kernel module...",
    "Synchronizing interface...",
    "Connecting to database...",
    "Encrypting user data...",
    "Checking system integrity...",
    "Optimizing memory...",
    "System ready.",
  ];
  double _bootProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _initAnimations();

    // [PERSISTENCE LOGIC]
    // Reading the last saved settings in SettingsProvider when opening
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final settings = context.read<SettingsProvider>();

      // Check directly to provider
      if (settings.enableBootSequence) {
        _startBootSequence();
      } else {
        // Skip boot sequence if setting was turned off by user previously
        setState(() => _currentView = ViewState.menu);
        _crtTurnOnController.forward();
      }
    });
  }

  void _initAnimations() {
    _starController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
    _colorCycleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    _crtTurnOnController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _crtScaleY = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.005, end: 0.005), weight: 20),
      TweenSequenceItem(
        tween: Tween(
          begin: 0.005,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeOutQuart)),
        weight: 80,
      ),
    ]).animate(_crtTurnOnController);

    _crtOpacity = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _crtTurnOnController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeIn),
      ),
    );

    for (int i = 0; i < 150; i++) {
      _stars.add(_Star());
    }
  }

  Future<void> _startBootSequence() async {
    setState(() {
      _currentView = ViewState.booting;
      _bootLogs.clear();
      _bootProgress = 0.0;
    });

    Timer.periodic(const Duration(milliseconds: 40), (timer) {
      if (!mounted) return timer.cancel();
      setState(() {
        _bootProgress += 0.015;
        if (_bootProgress >= 1.0) {
          _bootProgress = 1.0;
          timer.cancel();
        }
      });
    });

    for (var log in _allLogs) {
      await Future.delayed(
        Duration(milliseconds: math.Random().nextInt(200) + 50),
      );
      if (!mounted) return;
      setState(() => _bootLogs.insert(0, "> $log"));
    }
    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) {
      setState(() => _currentView = ViewState.menu);
      _crtTurnOnController.forward();
    }
  }

  Future<void> _handleLogin(AuthProvider authProvider) async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _currentView = ViewState.success);
    _targetWarpSpeed = 80.0; // Warp effect on success

    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _currentView = ViewState.blackout);
    await Future.delayed(const Duration(milliseconds: 1200));

    final success = await authProvider.login(
      _emailController.text.trim(),
      _passController.text.trim(),
    );

    if (!success && mounted) {
      setState(() {
        _currentView = ViewState.input;
        _targetWarpSpeed = 2.0;
        _crtTurnOnController.reset();
        _crtTurnOnController.forward();
      });
    }
  }

  void _showExitConfirmation(Color primary) {
    showDialog(
      context: context,
      builder: (ctx) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            padding: const EdgeInsets.all(1),
            decoration: BoxDecoration(
              border: Border.all(color: primary.withOpacity(0.5)),
              boxShadow: [
                BoxShadow(color: primary.withOpacity(0.2), blurRadius: 30),
              ],
            ),
            child: Container(
              color: const Color(0xFF05000a).withOpacity(0.95),
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.power_settings_new, color: primary, size: 40),
                  const SizedBox(height: 16),
                  Text(
                    "CONFIRMATION",
                    style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Do you want to exit the application?",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.spaceMono(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text(
                            "CANCEL",
                            style: GoogleFonts.spaceMono(color: Colors.grey),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red[900],
                          ),
                          onPressed: () {
                            Navigator.pop(ctx); // Close dialog first
                            if (kIsWeb) {
                              SystemNavigator.pop();
                            } else if (Platform.isAndroid || Platform.isIOS)
                              SystemNavigator.pop();
                            else
                              exit(0);
                          },
                          child: Text(
                            "EXIT",
                            style: GoogleFonts.spaceMono(color: Colors.white),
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

  @override
  void dispose() {
    _starController.dispose();
    _colorCycleController.dispose();
    _crtTurnOnController.dispose();
    _emailController.dispose();
    _passController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    // [IMPORTANT] Fetching data from SettingsProvider for UI
    // Using watch() so UI rebuilds automatically when switch is changed
    final settings = context.watch<SettingsProvider>();

    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return AnimatedBuilder(
      animation: Listenable.merge([
        _starController,
        _colorCycleController,
        _crtTurnOnController,
      ]),
      builder: (context, child) {
        final double hue = (_colorCycleController.value * 360);
        final Color primaryColor = HSVColor.fromAHSV(
          1.0,
          hue,
          0.85,
          0.9,
        ).toColor();
        final Color secondaryColor = HSVColor.fromAHSV(
          1.0,
          (hue + 180) % 360,
          0.85,
          0.9,
        ).toColor();
        _warpSpeed += (_targetWarpSpeed - _warpSpeed) * 0.05;

        return Scaffold(
          backgroundColor: const Color(0xFF050505),
          resizeToAvoidBottomInset: false,
          body: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // 1. BACKGROUND: Star Warp (Connected to SettingsProvider)
                if (settings.enableStarWarp)
                  CustomPaint(
                    painter: _StarWarpPainter(
                      stars: _stars,
                      speed: _warpSpeed,
                      color: _currentView == ViewState.success
                          ? Color.lerp(primaryColor, Colors.white, 0.3)!
                          : (_currentView == ViewState.booting
                                ? Colors.grey.shade800
                                : primaryColor),
                    ),
                  ),

                // 2. EFFECT: CRT Layers (Connected to SettingsProvider)
                if (settings.enableCrtEffect) ...[
                  const _VignetteLayer(),
                  const _ScanlinesLayer(),
                ],

                // 3. CONTENT MANAGER
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 600),
                  child: _buildContent(
                    primaryColor,
                    secondaryColor,
                    authProvider,
                    bottomInset,
                  ),
                ),

                // 4. OVERLAY: Success
                IgnorePointer(
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 800),
                    opacity: _currentView == ViewState.success ? 1.0 : 0.0,
                    child: _buildSuccessOverlay(primaryColor),
                  ),
                ),

                // 5. OVERLAY: Blackout
                IgnorePointer(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 1200),
                    curve: Curves.easeInOut,
                    color: _currentView == ViewState.blackout
                        ? Colors.black
                        : Colors.black.withOpacity(0.0),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildContent(
    Color primary,
    Color secondary,
    AuthProvider auth,
    double bottomInset,
  ) {
    switch (_currentView) {
      case ViewState.booting:
        return _buildBootScreen(primary);
      case ViewState.menu:
        return _wrapCrtEffect(_buildMainMenu(primary, secondary));
      case ViewState.settings:
        return _wrapCrtEffect(_buildSettingsPanel(primary, secondary));
      case ViewState.input:
        return _wrapCrtEffect(
          _buildLoginForm(primary, secondary, auth, bottomInset),
        );
      case ViewState.success:
      case ViewState.blackout:
        return const SizedBox.shrink();
    }
  }

  Widget _wrapCrtEffect(Widget child) {
    return Transform(
      transform: Matrix4.identity()..scale(1.0, _crtScaleY.value),
      alignment: Alignment.center,
      child: Opacity(opacity: _crtOpacity.value, child: child),
    );
  }

  Widget _buildMainMenu(Color primary, Color secondary) {
    return Center(
      child: SingleChildScrollView(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 350),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.school, size: 80, color: primary),
              const SizedBox(height: 16),
              Text(
                "S.I.S",
                style: GoogleFonts.outfit(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
              Text(
                "MAIN MENU",
                style: GoogleFonts.spaceMono(
                  fontSize: 10,
                  color: primary,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 60),
              _buildCyberMenuButton("LOGIN", primary, () {
                _targetWarpSpeed = 10.0;
                setState(() => _currentView = ViewState.input);
              }),
              const SizedBox(height: 24),
              _buildCyberMenuButton(
                "SETTINGS",
                Colors.white,
                () => setState(() => _currentView = ViewState.settings),
                isOutline: true,
              ),
              const SizedBox(height: 24),
              _buildCyberMenuButton(
                "EXIT",
                Colors.redAccent,
                () => _showExitConfirmation(primary),
                isOutline: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsPanel(Color primary, Color secondary) {
    // [IMPORTANT] Get provider instance to change values
    final settings = context.watch<SettingsProvider>();

    return Center(
      child: SingleChildScrollView(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: const Color(0xFF05000a).withOpacity(0.9),
            border: Border.all(color: primary.withOpacity(0.3)),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.8), blurRadius: 50),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "SYSTEM CONFIGURATION",
                style: GoogleFonts.spaceMono(
                  color: primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  letterSpacing: 2,
                ),
              ),
              const Divider(color: Colors.white24, height: 30),

              // [FIX] Switch now directly connected to Provider
              // This makes the data saved permanently
              _buildSwitchItem(
                "BOOT SEQUENCE",
                settings.enableBootSequence,
                (val) => settings.toggleBootSequence(val),
                primary,
              ),
              _buildSwitchItem(
                "CRT EFFECT",
                settings.enableCrtEffect,
                (val) => settings.toggleCrtEffect(val),
                primary,
              ),
              _buildSwitchItem(
                "STAR ANIMATION",
                settings.enableStarWarp,
                (val) => settings.toggleStarWarp(val),
                primary,
              ),

              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () =>
                      setState(() => _currentView = ViewState.menu),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white10,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                  ),
                  child: Text(
                    "BACK TO MENU",
                    style: GoogleFonts.spaceMono(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchItem(
    String title,
    bool value,
    Function(bool) onChanged,
    Color activeColor,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: GoogleFonts.spaceMono(color: Colors.white70, fontSize: 12),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: activeColor,
            inactiveTrackColor: Colors.grey.shade900,
          ),
        ],
      ),
    );
  }

  Widget _buildLoginForm(
    Color primary,
    Color secondary,
    AuthProvider auth,
    double bottomInset,
  ) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: 16 + bottomInset,
        ),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: const Color(0xFF050505).withOpacity(0.9),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.8), blurRadius: 50),
            ],
          ),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () =>
                            setState(() => _currentView = ViewState.menu),
                        icon: const Icon(
                          Icons.arrow_back,
                          color: Colors.white54,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        "USER LOGIN",
                        style: GoogleFonts.spaceMono(
                          color: primary,
                          letterSpacing: 2,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildTechInput(
                    "EMAIL (example: example@school.id)",
                    _emailController,
                    false,
                    primary,
                  ),
                  const SizedBox(height: 20),
                  _buildTechInput("PASSWORD", _passController, true, secondary),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: auth.errorMessage != null
                        ? Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Text(
                              auth.errorMessage!,
                              style: const TextStyle(color: Colors.red),
                            ),
                          )
                        : const SizedBox(),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      padding: const EdgeInsets.symmetric(vertical: 22),
                    ),
                    onPressed: auth.isLoading ? null : () => _handleLogin(auth),
                    child: auth.isLoading
                        ? const CircularProgressIndicator()
                        : Text(
                            "LOGIN",
                            style: GoogleFonts.spaceMono(
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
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
  }

  // --- WIDGET HELPERS (Visual) ---

  Widget _buildCyberMenuButton(
    String text,
    Color color,
    VoidCallback onTap, {
    bool isOutline = false,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        color: isOutline ? Colors.transparent : color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.5), width: 1),
        boxShadow: isOutline
            ? []
            : [
                BoxShadow(
                  color: color.withOpacity(0.2),
                  blurRadius: 15,
                  spreadRadius: -2,
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          hoverColor: color.withOpacity(0.1),
          splashColor: color.withOpacity(0.3),
          child: Center(
            child: Text(
              text,
              style: GoogleFonts.spaceMono(
                color: isOutline ? color : Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 3,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBootScreen(Color primary) {
    return Center(
      child: SingleChildScrollView(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500),
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  "SCHOOL INFORMATION SYSTEM",
                  style: GoogleFonts.spaceMono(
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -2,
                  ),
                ),
              ),
              Text(
                "SYSTEM INITIALIZATION...",
                style: GoogleFonts.spaceMono(
                  color: primary,
                  letterSpacing: 4,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              Container(
                height: 150,
                constraints: const BoxConstraints(maxWidth: 400),
                child: ListView.builder(
                  reverse: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _bootLogs.length,
                  itemBuilder: (context, index) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      _bootLogs[index],
                      style: GoogleFonts.spaceMono(
                        color: index == 0 ? primary : primary.withOpacity(0.5),
                        fontSize: 12,
                        fontWeight: index == 0
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                constraints: const BoxConstraints(maxWidth: 300),
                height: 4,
                color: Colors.grey.shade900,
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: _bootProgress,
                  child: Container(
                    decoration: BoxDecoration(
                      color: primary,
                      boxShadow: [
                        BoxShadow(
                          color: primary,
                          blurRadius: 10,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTechInput(
    String label,
    TextEditingController controller,
    bool isPass,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.spaceMono(
            fontSize: 10,
            color: Colors.grey.shade500,
            letterSpacing: 2,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: isPass && _isObscure,
          style: GoogleFonts.spaceMono(color: Colors.white, fontSize: 14),
          cursorColor: color,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.black.withOpacity(0.3),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide(color: color.withOpacity(0.7), width: 1),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 20,
            ),
            suffixIcon: isPass
                ? IconButton(
                    icon: Icon(
                      _isObscure ? Icons.visibility : Icons.visibility_off,
                      color: Colors.grey.shade700,
                      size: 18,
                    ),
                    onPressed: () => setState(() => _isObscure = !_isObscure),
                  )
                : null,
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessOverlay(Color primary) {
    return Container(
      color: Colors.transparent,
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    "WELCOME!",
                    style: GoogleFonts.outfit(
                      fontSize: 56,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      shadows: [
                        Shadow(color: primary.withOpacity(0.6), blurRadius: 60),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "CONNECTING TO USER PORTAL...",
                textAlign: TextAlign.center,
                style: GoogleFonts.spaceMono(
                  color: primary,
                  letterSpacing: 4,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- HELPERS CLASSES (Paint & Layers) ---

class _ScanlinesLayer extends StatelessWidget {
  const _ScanlinesLayer();
  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.5, 0.5],
            colors: [Colors.transparent, Colors.black.withOpacity(0.2)],
            tileMode: TileMode.repeated,
          ),
        ),
        transform: Matrix4.diagonal3Values(1, 0.5, 1),
      ),
    );
  }
}

class _VignetteLayer extends StatelessWidget {
  const _VignetteLayer();
  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [Colors.transparent, Colors.black.withOpacity(0.9)],
          ),
        ),
      ),
    );
  }
}

class _Star {
  double x = 0, y = 0, z = 0;
  _Star() {
    reset(true);
  }
  void reset(bool randomZ) {
    x = (math.Random().nextDouble() * 2 - 1) * 1000;
    y = (math.Random().nextDouble() * 2 - 1) * 1000;
    z = randomZ ? math.Random().nextDouble() * 1000 : 1000;
  }
}

class _StarWarpPainter extends CustomPainter {
  final List<_Star> stars;
  final double speed;
  final Color color;

  _StarWarpPainter({
    required this.stars,
    required this.speed,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final center = Offset(size.width / 2, size.height / 2);

    for (var star in stars) {
      star.z -= speed;
      if (star.z <= 1) star.reset(false);

      double k = 128.0 / star.z;
      double px = star.x * k + center.dx;
      double py = star.y * k + center.dy;

      if (px >= 0 && px <= size.width && py >= 0 && py <= size.height) {
        double depthAlpha = (1 - star.z / 1000).clamp(0.0, 1.0);
        double speedDimmer = (1.0 - (speed / 200)).clamp(0.3, 1.0);
        paint.color = color.withOpacity(depthAlpha * speedDimmer);
        double sizePoint = (1 - star.z / 1000) * 3;

        if (speed > 20) {
          double prevK = 128.0 / (star.z + speed * 1.5);
          canvas.drawLine(
            Offset(px, py),
            Offset(star.x * prevK + center.dx, star.y * prevK + center.dy),
            paint..strokeWidth = sizePoint * 0.5,
          );
        } else {
          canvas.drawCircle(Offset(px, py), sizePoint, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StarWarpPainter old) => true;
}
