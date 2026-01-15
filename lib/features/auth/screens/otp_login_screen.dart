import 'dart:async';
import 'package:flutter/material.dart';
import '../widgets/otp_bottom_sheet.dart';
import '../widgets/social_auth_row.dart';

class PhoneAuthScreen extends StatefulWidget {
  const PhoneAuthScreen({super.key});

  @override
  State<PhoneAuthScreen> createState() => _PhoneAuthScreenState();
}

class _PhoneAuthScreenState extends State<PhoneAuthScreen> {
  final TextEditingController _phoneController = TextEditingController();
  Timer? _debounce;
  bool _otpTriggered = false;
  bool _isSendingOtp = false;
  bool _isPhoneValid = false;

  void _onPhoneChanged(String value) {
    _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 700), () {
      final valid = _isValidPhone(value);

      if (valid && !_otpTriggered) {
        setState(() {
          _isPhoneValid = true;
          _isSendingOtp = true;
        });
        _otpTriggered = true;

        Future.delayed(const Duration(seconds: 2), () {
          if (!mounted) return;
          setState(() {
            _isSendingOtp = false;
          });
        });
        _showOtpSheet();
      }
    });
  }

  bool _isValidPhone(String phone) {
    return phone.length == 10 && RegExp(r'^[0-9]+$').hasMatch(phone);
  }

  void _showOtpSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const OtpBottomSheet(),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Image.asset('assets/images/logo.png', height: 196)),
              SizedBox(height: 32),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text('+91'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      onChanged: _onPhoneChanged,
                      enabled: !_isSendingOtp,
                      decoration: InputDecoration(
                        hintText: 'Phone number',
                        filled: true,
                        fillColor: Theme.of(context).colorScheme.surface,
                        suffixIcon: _isSendingOtp
                            ? const Padding(
                                padding: EdgeInsets.all(12),
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              )
                            : _isPhoneValid
                            ? const Icon(
                                Icons.check_circle,
                                color: Colors.green,
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              const SocialAuthRow(),
              const Spacer(),
              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/password-login');
                  },
                  child: const Text('Use email / password instead'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
