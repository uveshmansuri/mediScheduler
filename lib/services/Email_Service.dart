import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class emailService{

  static Future<bool> sendOtpEmail({
    required String userEmail,
    required String userName,
    required String otpCode,
    required BuildContext ctx,
  }) async {
    const serviceId = 'service_0o75jjk';
    const templateId = 'template_1owkw7d';
    const userId = 'gNHBMGoVBZxyfWvF0';


    final url = Uri.parse('https://api.emailjs.com/api/v1.0/email/send');

    try{
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'service_id': serviceId,
          'template_id': templateId,
          'user_id': userId,
          'template_params': {
            'name': userName,
            'otp': otpCode,
            'to_email': userEmail,
          }
        }),
      );
      if(response.statusCode==200){
        return true;
      }else{
        ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(response.body,),),);
        return false;
      }
    }
    catch(ex){
      return false;
    }
  }

  static String generateOtp() {
    final Random random = Random();
    String otp = '';
    for (int i = 0; i < 4; i++) {
      otp += random.nextInt(10).toString(); // generates a digit from 0 to 9
    }
    return otp;
  }

  static Future<bool> sendAppointmentConfirmationEmail({
    required String patientName,
    required String doctorName,
    required String specialty,
    required String appointmentDate,
    required String appointmentTime,
    required String clinicName,
    required String clinicAddress,
    required String instructions,
    required String platformName,
    required String email,
  }) async {
    const serviceId = 'service_0o75jjk';
    const templateId = 'template_722t5z7';
    const userId = 'gNHBMGoVBZxyfWvF0';

    final url = Uri.parse('https://api.emailjs.com/api/v1.0/email/send');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        "service_id": serviceId,
        "template_id": templateId,
        "user_id": userId,
        "template_params": {
          "patient_name": patientName,
          "doctor_name": doctorName,
          "specialty": specialty,
          "appointment_date": appointmentDate,
          "appointment_time": appointmentTime,
          "clinic_name": clinicName,
          "clinic_address": clinicAddress,
          "instructions": instructions,
          "platform_name": platformName,
          "send_email": email,
        },
      }),
    );

    if (response.statusCode == 200) {
      print("Email sent successfully!");
      return true;
    } else {
      print("Failed to send email: ${response.statusCode} - ${response.body}");
      return false;
    }
  }
}