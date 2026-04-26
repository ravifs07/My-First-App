import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../main.dart';
import '../providers/store.dart';
import '../models/models.dart';
import 'home_screen.dart';

enum PinPhase { setup1, setup2, unlock, changeOld, changeNew1, changeNew2 }

class LockScreen extends StatefulWidget {
  final bool isChangingPin;
  const LockScreen({super.key, this.isChangingPin = false});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> with SingleTickerProviderStateMixin {
  String _pinBuf = '';
  String _pinTemp = '';
  PinPhase _phase = PinPhase.unlock;
  String _errorMsg = '';
  late AppSettings _settings;
  late AnimationController _shakeCtrl;
  late Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 400),
    );
    _shakeAnim = Tween<double>(begin: 0, end: 12).animate(
      CurvedAnimation(parent: _shakeCtrl, curve: Curves.elasticIn),
    );
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    await Store.init();
    _settings = Store.getSettings();
    setState(() {
      _phase = _settings.pinSet ? PinPhase.unlock : PinPhase.setup1;
    });
  }

  @override
  void dispose() {
    _shakeCtrl.dispose();
    super.dispose();
  }

  String get _subtitle {
    switch (_phase) {
      case PinPhase.setup1:    return 'Naya PIN banao (4 number)';
      case PinPhase.setup2:    return 'PIN confirm karo — dobara daalo';
      case PinPhase.changeOld: return 'Purana PIN daalo';
      case PinPhase.changeNew1:return 'Naya PIN banao';
      case PinPhase.changeNew2:return 'Naya PIN confirm karo';
      case PinPhase.unlock:    return 'PIN daalo app kholne ke liye';
    }
  }

  String get _hint {
    if (_phase == PinPhase.setup1) return 'Pehli baar PIN set karo — yaad rakhna zaroori hai!';
    if (_phase == PinPhase.setup2) return 'Same PIN dobara daalo.';
    return '';
  }

  void _pinKey(String k) {
    HapticFeedback.lightImpact();
    if (k == 'del') {
      if (_pinBuf.isNotEmpty) setState(() { _pinBuf = _pinBuf.substring(0, _pinBuf.length - 1); _errorMsg = ''; });
      return;
    }
    if (_pinBuf.length >= 4) return;
    setState(() { _pinBuf += k; _errorMsg = ''; });
    if (_pinBuf.length == 4) {
      Future.delayed(const Duration(milliseconds: 180), _processPin);
    }
  }

  Future<void> _processPin() async {
    switch (_phase) {
      case PinPhase.setup1:
        setState(() { _pinTemp = _pinBuf; _pinBuf = ''; _phase = PinPhase.setup2; });
        break;

      case PinPhase.setup2:
        if (_pinBuf == _pinTemp) {
          _settings.pin = _pinBuf;
          _settings.pinSet = true;
          _settings.pinFails = 0;
          await Store.saveSettings(_settings);
          _unlock();
        } else {
          _shake('PIN match nahi hua! Phir try karo');
          setState(() { _phase = PinPhase.setup1; });
        }
        break;

      case PinPhase.changeOld:
        if (_pinBuf == _settings.pin) {
          setState(() { _pinBuf = ''; _phase = PinPhase.changeNew1; _errorMsg = ''; });
        } else {
          _shake('Galat PIN!');
        }
        break;

      case PinPhase.changeNew1:
        setState(() { _pinTemp = _pinBuf; _pinBuf = ''; _phase = PinPhase.changeNew2; });
        break;

      case PinPhase.changeNew2:
        if (_pinBuf == _pinTemp) {
          _settings.pin = _pinBuf;
          await Store.saveSettings(_settings);
          _unlock();
        } else {
          _shake('PIN match nahi hua!');
          setState(() { _phase = PinPhase.changeNew1; });
        }
        break;

      case PinPhase.unlock:
        final now = DateTime.now().millisecondsSinceEpoch;
        if (now < _settings.lockUntil) {
          final sec = ((_settings.lockUntil - now) / 1000).ceil();
          _shake('Ruko — ${sec}s baad try karo');
          return;
        }
        if (_pinBuf == _settings.pin) {
          _settings.pinFails = 0;
          _settings.lockUntil = 0;
          await Store.saveSettings(_settings);
          _unlock();
        } else {
          _settings.pinFails = (_settings.pinFails) + 1;
          if (_settings.pinFails >= 5) {
            _settings.lockUntil = DateTime.now().millisecondsSinceEpoch + 30000;
            _shake('Bahut galat tries! 30 second ruko');
          } else {
            final left = 5 - _settings.pinFails;
            _shake('Galat PIN! $left try baki');
          }
          await Store.saveSettings(_settings);
        }
        break;
    }
  }

  void _shake(String msg) {
    HapticFeedback.heavyImpact();
    _shakeCtrl.forward(from: 0);
    setState(() { _pinBuf = ''; _errorMsg = msg; });
  }

  void _unlock() {
    if (widget.isChangingPin) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  // Logo
                  Container(
                    width: 80, height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.accent2.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.accent.withOpacity(0.3)),
                    ),
                    child: const Center(child: Text('🔐', style: TextStyle(fontSize: 38))),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'MERA APP',
                    style: TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w900,
                      color: AppColors.accent, letterSpacing: 3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(_subtitle, style: const TextStyle(fontSize: 14, color: AppColors.muted)),
                  const SizedBox(height: 4),
                  if (_hint.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(_hint, textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 11, color: AppColors.muted, height: 1.5)),
                    ),
                  const SizedBox(height: 10),

                  // Error message
                  SizedBox(
                    height: 22,
                    child: Text(_errorMsg,
                      style: const TextStyle(color: AppColors.red, fontSize: 13, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 8),

                  // PIN dots
                  AnimatedBuilder(
                    animation: _shakeAnim,
                    builder: (_, child) => Transform.translate(
                      offset: Offset(_shakeCtrl.isAnimating
                          ? (_shakeCtrl.value % 2 == 0 ? _shakeAnim.value : -_shakeAnim.value)
                          : 0, 0),
                      child: child,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(4, (i) {
                        final filled = i < _pinBuf.length;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                          width: 16, height: 16,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: filled ? AppColors.accent : Colors.transparent,
                            border: Border.all(
                              color: filled ? AppColors.accent : AppColors.muted,
                              width: 2,
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Keypad
                  _buildKeypad(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKeypad() {
    final keys = [
      ['1', '', '2', 'ABC', '3', 'DEF'],
      ['4', 'GHI', '5', 'JKL', '6', 'MNO'],
      ['7', 'PQRS', '8', 'TUV', '9', 'WXYZ'],
      ['', '', '0', '', 'del', ''],
    ];

    return Column(
      children: keys.map((row) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int i = 0; i < row.length; i += 2) ...[
                _buildKey(row[i], row[i + 1]),
                if (i < row.length - 2) const SizedBox(width: 20),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildKey(String num, String sub) {
    if (num.isEmpty && sub.isEmpty) return const SizedBox(width: 74, height: 74);

    final isDel = num == 'del';

    return GestureDetector(
      onTap: () => _pinKey(isDel ? 'del' : num),
      child: Container(
        width: 74, height: 74,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDel ? Colors.transparent : AppColors.card,
          border: isDel ? null : Border.all(color: AppColors.border),
        ),
        child: Center(
          child: isDel
              ? const Icon(Icons.backspace_outlined, color: AppColors.muted, size: 22)
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(num, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500, color: AppColors.text)),
                    if (sub.isNotEmpty)
                      Text(sub, style: const TextStyle(fontSize: 8, color: AppColors.muted, letterSpacing: 1)),
                  ],
                ),
        ),
      ),
    );
  }
}
