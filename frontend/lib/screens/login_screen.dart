import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_management_app/providers/auth_provider.dart';
import 'package:task_management_app/l10n/app_localizations.dart';
import 'package:task_management_app/utils/constants.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _orgController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  
  bool _isLoading = false;
  bool _isOtpSent = false;
  bool _firebaseBlocked = false; // true when Firebase blocks this device
  String _verificationId = '';

  // Known Firebase block error patterns
  static bool _isFirebaseBlockError(String error) {
    final e = error.toLowerCase();
    return e.contains('unusual') || e.contains('blocked') ||
        e.contains('too many') || e.contains('billing') ||
        e.contains('quota') || e.contains('app-not-authorized');
  }

  void _handleSendOtp() async {
    final l10n = AppLocalizations.of(context)!;
    String phone = _phoneController.text.trim();
    
    // 10-digit validation for India
    final phoneRegex = RegExp(r'^[0-9]{10}$');
    if (!phone.startsWith('+') && !phoneRegex.hasMatch(phone)) {
      _showError('Please enter a valid 10-digit phone number');
      return;
    }

    if (phone.isEmpty || _nameController.text.isEmpty) {
      _showError(l10n.enterPhoneName);
      return;
    }

    setState(() => _isLoading = true);
    
    final auth = Provider.of<AuthProvider>(context, listen: false);
    
    // For Development/India logic, formatting phone
    if (!phone.startsWith('+')) {
      phone = '+91$phone'; // Default for India
    }

    await auth.sendOTP(
      phone,
      onCodeSent: (verificationId) {
        setState(() {
          _verificationId = verificationId;
          _isOtpSent = true;
          _isLoading = false;
          _firebaseBlocked = false;
        });
        _showSuccess('${l10n.otpSentTo} $phone');
      },
      onError: (error) {
        setState(() {
          _isLoading = false;
          if (_isFirebaseBlockError(error)) {
            _firebaseBlocked = true;
            // Auto-suggest Super Admin bypass details
            if (_phoneController.text.isEmpty) _phoneController.text = '9999999999';
            if (_nameController.text.isEmpty) _nameController.text = 'Super Admin';
          }
        });
        
        String friendlyError = error;
        if (error.contains('app-not-authorized')) {
          friendlyError = 'App not authorized. Check SHA-1/SHA-256 in Firebase Console.';
        } else if (error.contains('invalid-phone-number')) {
          friendlyError = 'Invalid phone number format.';
        } else if (error.contains('quota-exceeded')) {
          friendlyError = 'SMS Quota exceeded. Use Dev Bypass.';
        }

        if (!_firebaseBlocked) {
          _showError(friendlyError);
        }
      },
    );
  }

  void _handleDevLogin() async {
    String phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      _showError('Please enter a phone number for bypass');
      return;
    }
    if (!phone.startsWith('+')) phone = '+91$phone';

    setState(() => _isLoading = true);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    
    try {
      final success = await auth.login(
        phone, 
        _nameController.text.isNotEmpty ? _nameController.text.trim() : 'Dev User', 
        organizationName: _orgController.text.isNotEmpty ? _orgController.text.trim() : null,
      );
      
      if (success) {
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/dashboard');
      } else {
        _showError('Dev login failed. Ensure the server is running and the user exists.');
      }
    } catch (e) {
      _showError('Connection error: Unable to reach the server at ${AppConstants.baseUrl}. Check your internet connection.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _handleVerifyOtp() async {
    final l10n = AppLocalizations.of(context)!;
    if (_otpController.text.length < 6) {
      _showError(l10n.validOtp);
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final success = await auth.verifyAndLogin(
        _verificationId,
        _otpController.text.trim(),
        _nameController.text.trim(),
        _orgController.text.isNotEmpty ? 'admin' : 'employee', // Simplified role logic
      );

      if (success) {
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/dashboard');
      } else {
        _showError('Login failed, please try again.');
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF00C853), Colors.white],
            stops: [0.0, 0.4],
          ),
        ),
        padding: const EdgeInsets.all(32),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 60),
              _buildLogo(),
              const SizedBox(height: 32),
              Text(
                l10n.appMarketingTitle,
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              Text(
                l10n.appMarketingSubtitle,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 48),
              if (!_isOtpSent) _buildDetailsForm(l10n) else _buildOtpForm(l10n),
              const SizedBox(height: 32),
              _buildSubmitButton(l10n),
              if (!_isOtpSent) ...[ 
                const SizedBox(height: 12),
                if (_firebaseBlocked) ...[
                  // Prominent warning when Firebase blocks the device
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      border: Border.all(color: Colors.orange.shade300),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 32),
                        const SizedBox(height: 8),
                        const Text(
                          'Firebase has temporarily blocked OTP from this device.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'This is a Firebase rate limit — not a backend error.\nUse the bypass below to continue testing.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _isLoading ? null : _handleDevLogin,
                            icon: const Icon(Icons.developer_mode),
                            label: const Text('USE DEV LOGIN INSTEAD'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  TextButton(
                    onPressed: _isLoading ? null : _handleDevLogin,
                    child: const Text('DEVELOPER BYPASS (SKIP FIREBASE)', style: TextStyle(color: Colors.blueGrey, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                  ),
                ],
              ],
              const SizedBox(height: 24),
              Text(
                _isOtpSent ? l10n.resendOtp : l10n.otpVerificationNote,
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
              if (_isOtpSent)
                TextButton(
                  onPressed: () => setState(() => _isOtpSent = false),
                  child: Text(l10n.changeDetails, style: const TextStyle(color: Color(0xFF00C853))),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 5)),
        ],
      ),
      child: const Icon(Icons.task_alt, size: 64, color: Color(0xFF00C853)),
    );
  }

  Widget _buildDetailsForm(AppLocalizations l10n) {
    return Column(
      children: [
        _buildTextField(_phoneController, l10n.phone, Icons.phone_outlined, keyboardType: TextInputType.phone),
        const SizedBox(height: 16),
        _buildTextField(_nameController, l10n.fullName, Icons.person_outline),
        const SizedBox(height: 16),
        _buildTextField(_orgController, l10n.companyNameOptional, Icons.business_outlined, 
          helperText: l10n.companyNote),
      ],
    );
  }

  Widget _buildOtpForm(AppLocalizations l10n) {
    return Column(
      children: [
        Text(
          l10n.otpInstruction,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 20),
        _buildTextField(_otpController, l10n.verificationCode, Icons.lock_outline, keyboardType: TextInputType.number),
      ],
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, 
    {TextInputType keyboardType = TextInputType.text, String? helperText}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        helperText: helperText,
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildSubmitButton(AppLocalizations l10n) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _isLoading ? null : (_isOtpSent ? _handleVerifyOtp : _handleSendOtp),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF00C853),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 4,
        ),
        child: _isLoading 
            ? const CircularProgressIndicator(color: Colors.white) 
            : Text(_isOtpSent ? l10n.verify.toUpperCase() : l10n.getStartedSmall, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
