import 'package:flutter/material.dart';
import '../colors.dart';
import '../services/auth_service.dart';
import '../services/role_management_service.dart';
import '../widgets/loading_widget.dart';

class OtpPage extends StatefulWidget {
  final String email;
  final VoidCallback? onLoginStateChanged;

  const OtpPage({
    super.key,
    required this.email,
    this.onLoginStateChanged,
  });

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  final TextEditingController otpController = TextEditingController();
  bool loading = false;
  String? error;
  String? success;

  @override
  void dispose() {
    otpController.dispose();
    super.dispose();
  }

  void handleVerifyOTP() async {
    if (otpController.text.trim().isEmpty) {
      setState(() {
        error = "Please enter the OTP.";
      });
      return;
    }

    setState(() {
      loading = true;
      error = null;
    });

    showAppLoadingDialog(context);

    final result = await AuthService.verifyOtp(
      widget.email,
      otpController.text.trim(),
    );

    Navigator.pop(context);
    setState(() {
      loading = false;
    });

    if (result) {
      setState(() {
        success = "OTP verified successfully!";
      });

      // Navigate to appropriate dashboard based on user role after 1 second
      Future.delayed(const Duration(seconds: 1), () {
        // Navigate to appropriate dashboard based on user role
        RoleManagementService.navigateToAppropriateDashboard(
          context: context,
          onLoginStateChanged: widget.onLoginStateChanged ?? () {},
        );
      });
    } else {
      setState(() {
        error = "Invalid OTP. Please try again.";
      });
    }
  }

  void resendOTP() async {
    setState(() {
      loading = true;
      error = null;
    });

    showAppLoadingDialog(context);

    final result = await AuthService.sendOtp(widget.email);

    Navigator.pop(context);
    setState(() {
      loading = false;
    });

    if (result) {
      setState(() {
        success = "OTP resent successfully!";
      });
    } else {
      setState(() {
        error = "Failed to resend OTP. Please try again.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.light,
      appBar: AppBar(
        title: const Text(
          'Verify OTP',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.dark,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // OTP Icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Image.asset(
                    'assets/images/logo.png',
                    width: 40,
                    height: 40,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      // Fallback to icon if logo is not found
                      return const Icon(
                        Icons.security,
                        size: 40,
                        color: AppColors.primary,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),

                // Title
                const Text(
                  'Verify Your Email',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),

                // Subtitle
                Text(
                  'We sent a verification code to\n${widget.email}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 32),

                // OTP Input Field
                TextField(
                  controller: otpController,
                  decoration: InputDecoration(
                    labelText: 'Enter OTP',
                    hintText: '123456',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon:
                        const Icon(Icons.lock, color: AppColors.primary),
                  ),
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                ),
                const SizedBox(height: 24),

                // Error Message
                if (error != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error, color: Colors.red[600], size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            error!,
                            style: TextStyle(color: Colors.red[700]),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Success Message
                if (success != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle,
                            color: Colors.green[600], size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            success!,
                            style: TextStyle(color: Colors.green[700]),
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 24),

                // Verify Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: loading ? null : handleVerifyOTP,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: loading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text(
                            'Verify OTP',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
                const SizedBox(height: 16),

                // Resend OTP Button
                TextButton(
                  onPressed: loading ? null : resendOTP,
                  child: const Text(
                    "Didn't receive the code? Resend",
                    style: TextStyle(color: AppColors.primary),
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
