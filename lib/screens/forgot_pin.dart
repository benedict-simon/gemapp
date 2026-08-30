import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/pin_service.dart';

class ForgotPinScreen extends StatefulWidget {
  const ForgotPinScreen({super.key});

  @override
  State<ForgotPinScreen> createState() => _ForgotPinScreenState();
}

class _ForgotPinScreenState extends State<ForgotPinScreen> {
  int _step = 0;
  final _passwordController = TextEditingController();
  bool _passwordError = false;
  bool _obscurePassword = true;

  String _newPin = '';
  final _pinController = TextEditingController();
  bool _pinError = false;
  String _pinErrorText = '';

  static const _masterPassword = '122804';

  @override
  void dispose() {
    _passwordController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  void _checkPassword() {
    if (_passwordController.text == _masterPassword) {
      setState(() {
        _step = 1;
        _passwordError = false;
      });
    } else {
      setState(() => _passwordError = true);
    }
  }

  void _onPinChanged(String value) {
    setState(() => _pinError = false);
    if (value.length == 4) _handlePinStep();
  }

  void _handlePinStep() {
    if (_step == 1) {
      // SAVE NEW PIN
      setState(() {
        _newPin = _pinController.text;
        _step = 2;
      });
      _pinController.clear();
    } else {
      if (_pinController.text == _newPin) {
        // CONFIRM AND SAVE
        PinService.savePin(_pinController.text).then((_) {
          if (!mounted) return;
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => AlertDialog(
              title: const Text('PIN Updated'),
              content: const Text('Your new PIN has been saved.'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        });
      } else {
        // MISMATCH RESET
        setState(() {
          _pinError = true;
          _pinErrorText = 'PINs do not match. Try again.';
          _step = 1;
          _newPin = '';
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
            color: _pinError ? Colors.red : const Color(0xFFBBDEFB),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: _pinError ? Colors.red : const Color(0xFFBBDEFB),
            width: 2,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: _pinError ? Colors.red : const Color(0xFF1565C0),
            width: 2,
          ),
        ),
        filled: true,
        fillColor: const Color(0xFFF5F5F5),
      ),
      onChanged: _onPinChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1565C0),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Reset PIN',
            style:
                TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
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
              child: _step == 0 ? _buildPasswordStep() : _buildPinStep(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordStep() {
    return Column(
      children: [
        const Text(
          'Enter Password',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1565C0),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Enter the master password to reset your PIN.',
          style: TextStyle(fontSize: 12, color: Colors.black54),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        TextField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          decoration: InputDecoration(
            labelText: 'Password',
            border: const OutlineInputBorder(),
            errorText: _passwordError ? 'Incorrect password.' : null,
            suffixIcon: IconButton(
              icon: Icon(_obscurePassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined),
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
          onSubmitted: (_) => _checkPassword(),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _checkPassword,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1565C0),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Continue'),
          ),
        ),
      ],
    );
  }

  Widget _buildPinStep() {
    return Column(
      children: [
        Text(
          _step == 1 ? 'New PIN' : 'Confirm New PIN',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1565C0),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _step == 1 ? 'Enter your new 4-digit PIN.' : 'Re-enter your new PIN.',
          style: const TextStyle(fontSize: 12, color: Colors.black54),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),

        _buildPinField(),

        const SizedBox(height: 10),

        // ERROR TEXT
        AnimatedOpacity(
          opacity: _pinError ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          child: Text(
            _pinErrorText,
            style: const TextStyle(color: Colors.red, fontSize: 12),
          ),
        ),
      ],
    );
  }
}