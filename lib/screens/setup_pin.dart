import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/pin_service.dart';
import 'shell.dart';

class SetupPinScreen extends StatefulWidget {
  const SetupPinScreen({super.key});

  @override
  State<SetupPinScreen> createState() => _SetupPinScreenState();
}

class _SetupPinScreenState extends State<SetupPinScreen> {
  int _step = 0;
  String _firstPin = '';
  final _pinController = TextEditingController();
  bool _hasError = false;
  String _errorText = '';

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() => _hasError = false);
    if (value.length == 4) _handleSubmit();
  }

  void _handleSubmit() {
    if (_step == 0) {
      // SAVE FIRST PIN
      setState(() {
        _firstPin = _pinController.text;
        _step = 1;
      });
      _pinController.clear();
    } else {
      if (_pinController.text == _firstPin) {
        // SAVE AND ENTER
        PinService.savePin(_pinController.text).then((_) {
          PinService.updateLastActive();
          if (!mounted) return;
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const AppShellWrapper()),
          );
        });
      } else {
        // MISMATCH RESET
        setState(() {
          _hasError = true;
          _errorText = 'PINs do not match. Try again.';
          _step = 0;
          _firstPin = '';
        });
        _pinController.clear();
      }
    }
  }

  Widget _buildPinField() {
    return TextField(
      controller: _pinController,
      keyboardType: TextInputType.number,
      obscureText: true,
      maxLength: 4,
      textAlign: TextAlign.center,
      autofocus: true,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: const TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        letterSpacing: 12,
        color: Color(0xFF1565C0),
      ),
      decoration: InputDecoration(
        counterText: '',
        contentPadding:
            const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: _hasError ? Colors.red : const Color(0xFFBBDEFB),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: _hasError ? Colors.red : const Color(0xFFBBDEFB),
            width: 2,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: _hasError ? Colors.red : const Color(0xFF1565C0),
            width: 2,
          ),
        ),
        filled: true,
        fillColor: const Color(0xFFF5F5F5),
      ),
      onChanged: _onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1565C0),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // APP ICON
                Container(
                  width: 100,
                  height: 100,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(18),
                  child: Image.asset('icon.png', fit: BoxFit.contain),
                ),
                const SizedBox(height: 20),

                const Text(
                  'WELCOME TO GEMAPP',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),

                // STEP SUBTITLE
                Text(
                  _step == 0
                      ? 'Create a 4-digit PIN to secure your app.'
                      : 'Confirm your PIN.',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 36),

                // PIN CARD
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 28, vertical: 32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        _step == 0 ? 'Create PIN' : 'Confirm PIN',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1565C0),
                        ),
                      ),
                      const SizedBox(height: 20),

                      _buildPinField(),

                      const SizedBox(height: 10),

                      // ERROR TEXT
                      AnimatedOpacity(
                        opacity: _hasError ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        child: Text(
                          _errorText,
                          style: const TextStyle(
                              color: Colors.red, fontSize: 12),
                        ),
                      ),
                    ],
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