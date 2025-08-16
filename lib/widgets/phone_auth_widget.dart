import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart'; 

class PhoneAuthWidget extends StatefulWidget {
  final TextEditingController phoneController;
  final void Function(String)? onVerified;
  final void Function(String)? onCodeSent;
  final bool autoVerifyTestNumbers; 

  const PhoneAuthWidget({
    super.key,
    required this.phoneController,
    this.onVerified,
    this.onCodeSent,
    this.autoVerifyTestNumbers = false,
  });

  @override
  State<PhoneAuthWidget> createState() => _PhoneAuthWidgetState();
}

class _PhoneAuthWidgetState extends State<PhoneAuthWidget> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TextEditingController _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String? _verificationId;
  bool _otpSent = false;
  bool _isLoading = false;
  bool _isResend = false;
  int? _resendToken;
  bool _autoVerificationAttempted = false;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _sendOTP() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _autoVerificationAttempted = false;
    });

    try {
      String phone = widget.phoneController.text.trim();
      if (!phone.startsWith('+')) {
        phone = '+91$phone'; 
      }

      await _auth.verifyPhoneNumber(
        phoneNumber: phone,
        verificationCompleted: _onVerificationCompleted,
        verificationFailed: _onVerificationFailed,
        codeSent: _onCodeSent,
        codeAutoRetrievalTimeout: _onCodeAutoRetrievalTimeout,
        forceResendingToken: _isResend ? _resendToken : null,
        timeout: const Duration(seconds: 120),
      );
    } catch (e) {
      _onVerificationFailed(FirebaseAuthException(
        code: 'operation-failed',
        message: e.toString(),
      ));
    }
  }

  void _onVerificationCompleted(PhoneAuthCredential credential) async {
    if (_autoVerificationAttempted) return;
    _autoVerificationAttempted = true;

    try {
      await _auth.signInWithCredential(credential);
      if (mounted) {
        widget.onVerified?.call(widget.phoneController.text.trim());
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Auto-verified successfully!")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Auto-verify failed: ${e.toString()}")),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onVerificationFailed(FirebaseAuthException e) {
    debugPrint("Firebase Auth Error: ${e.code} - ${e.message}");
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_getFriendlyError(e))),
      );
      setState(() => _isLoading = false);
    }
  }

  String _getFriendlyError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-phone-number':
        return 'Invalid phone number format';
      case 'too-many-requests':
        return 'Too many attempts. Try again later';
      case 'quota-exceeded':
        return 'SMS quota exceeded. Contact support';
      default:
        return 'Failed to send OTP: ${e.message ?? 'Unknown error'}';
    }
  }

  void _onCodeSent(String verificationId, int? resendToken) {
    debugPrint("Code sent. Verification ID: $verificationId");
    if (mounted) {
      setState(() {
        _verificationId = verificationId;
        _otpSent = true;
        _isLoading = false;
        _isResend = resendToken != null;
        _resendToken = resendToken;
      });

      widget.onCodeSent?.call(verificationId);

      // Auto-fill test OTP in development
      if (widget.autoVerifyTestNumbers && 
          widget.phoneController.text == "1234567890") {
        _otpController.text = "123456";
        Future.delayed(const Duration(milliseconds: 500), _verifyOTP);
      }
    }
  }

  void _onCodeAutoRetrievalTimeout(String verificationId) {
    debugPrint("Auto-retrieval timeout");
    _verificationId = verificationId;
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _verifyOTP() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: _otpController.text.trim(),
      );

      await _auth.signInWithCredential(credential);
      if (mounted) {
        widget.onVerified?.call(widget.phoneController.text.trim());
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Phone number verified!")),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("OTP Error: ${e.message ?? 'Invalid code'}")),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Phone Number Field
          TextFormField(
            controller: widget.phoneController,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            decoration: InputDecoration(
              labelText: "Phone Number",
              hintText: "Enter 10-digit number",
              prefix: const Padding(
                padding: EdgeInsets.only(right: 4.0),
                child: Text("+91 "),
              ),
              suffixIcon: _isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(12.0),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : IconButton(
                      icon: Icon(_otpSent ? Icons.refresh : Icons.send),
                      onPressed: _sendOTP,
                    ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Enter phone number';
              if (value.length != 10) return 'Must be 10 digits';
              return null;
            },
          ),

          // OTP Field (shown after code is sent)
          if (_otpSent) ...[
            const SizedBox(height: 20),
            TextFormField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              decoration: InputDecoration(
                labelText: "OTP Code",
                hintText: "Enter 6-digit code",
                suffixIcon: IconButton(
                  icon: const Icon(Icons.check),
                  onPressed: _verifyOTP,
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) return 'Enter OTP';
                if (value.length != 6) return 'Must be 6 digits';
                return null;
              },
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _verifyOTP,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text("VERIFY OTP"),
              ),
            ),
          ],
        ],
      ),
    );
  }
}