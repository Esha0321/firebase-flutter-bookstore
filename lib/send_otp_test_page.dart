import 'package:flutter/material.dart';
import 'email_service.dart';

class SendOtpTestPage extends StatefulWidget {
  const SendOtpTestPage({super.key});

  @override
  State<SendOtpTestPage> createState() => _SendOtpTestPageState();
}

class _SendOtpTestPageState extends State<SendOtpTestPage> {
  final emailController = TextEditingController();
  final nameController = TextEditingController();
  final otpController = TextEditingController();
  bool isLoading = false;

  Future<void> sendTestOtp() async {
    final email = emailController.text.trim();
    final name = nameController.text.trim();
    final otp = otpController.text.trim();

    if (email.isEmpty || name.isEmpty || otp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Email, Name aur OTP 6 digit daalein")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await sendOtpEmail(
        userEmail: email,
        userName: name,
        otp: otp,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(" OTP sent to $email")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(" Error: $e")),
      );
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Test OTP Email")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: "Email"),
            ),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Name"),
            ),
            TextField(
              controller: otpController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(labelText: "OTP (6 digits)"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: isLoading ? null : sendTestOtp,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Send Test OTP"),
            ),
          ],
        ),
      ),
    );
  }
}
