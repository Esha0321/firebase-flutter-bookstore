import 'dart:convert';
import 'package:http/http.dart' as http;

Future<void> sendOtpEmail({
  required String userEmail,
  required String userName,
  required String otp,
}) async {
  const serviceId = 'service_pi4d5kb';       
  const templateId = 'template_x9hrc49';     
  const userId = 'yLak9GQiywLPTQPwR';       

  final url = Uri.parse('https://api.emailjs.com/api/v1.0/email/send');
  final response = await http.post(
    url,
    headers: {
      'origin': 'http://localhost',
      'Content-Type': 'application/json',
    },
body: json.encode({
  'service_id': serviceId,
  'template_id': templateId,
  'user_id': userId,
  'template_params': {
    'to_email': userEmail, 
    'name': userName,
    'otp': otp,
  },
}),

  );

  if (response.statusCode == 200) {
    print(' OTP email sent to $userEmail');
  } else {
    print('Failed to send OTP: ${response.body}');
  }
}
