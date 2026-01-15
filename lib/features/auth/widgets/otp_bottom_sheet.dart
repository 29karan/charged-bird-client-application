import 'package:flutter/material.dart';

class OtpBottomSheet extends StatefulWidget {
  const OtpBottomSheet({super.key});

  @override
  State<OtpBottomSheet> createState() => _OtpBottomSheetState();
}

class _OtpBottomSheetState extends State<OtpBottomSheet> {
  final TextEditingController _otpController = TextEditingController();
  bool _verifying = false;
  final int _otpLength = 6;

  void _onOtpChanged(String value) {
    if (value.length == 6) {
      _verifyOtp();
    }
  }

  void _verifyOtp() {
    setState(() {
      _verifying = true;
    });

    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;

      Navigator.pop(context);
      Navigator.pushReplacementNamed(context, '/personal-info');
    });
  }

  Widget _buildPinInput() {
    return TextField(
      controller: _otpController,
      keyboardType: TextInputType.number,
      maxLength: _otpLength,
      onChanged: _onOtpChanged,
      style: const TextStyle(letterSpacing: 32),
      decoration: InputDecoration(
        counterText: '',
        filled: true,
        fillColor: Theme.of(context).colorScheme.surface,
        hintText: '••••••',
        hintStyle: const TextStyle(letterSpacing: 32),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24,
        right: 24,
        top: 32,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Verify OTP',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          const Text('Enter the 6-digit code sent to you.'),
          const SizedBox(height: 24),
          AbsorbPointer(absorbing: _verifying, child: _buildPinInput()),
          const SizedBox(height: 16),

          _verifying
              ? const Center(child: CircularProgressIndicator())
              : Center(
                  child: TextButton(
                    onPressed: () {},
                    child: const Text('Resend OTP'),
                  ),
                ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
