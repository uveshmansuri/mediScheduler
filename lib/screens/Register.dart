import 'dart:convert';
import 'dart:math';
import 'package:clinic_app/models/user.dart';
import 'package:clinic_app/screens/OtpVerification.dart';
import 'package:clinic_app/services/Email_Service.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {

  TextEditingController emailController = TextEditingController();
  TextEditingController nameController = TextEditingController();
  TextEditingController mobileController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {

    // Responsive design with MediaQuery
    final logoSize = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.red.shade100,
                Colors.blueAccent.shade100,
                Colors.pinkAccent.shade100
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Logo
                  SizedBox(
                    height: logoSize/2,
                    child: Image.asset("assets/images/icon.png"),
                  ),
                  // Header
                  const Text(
                    "Welcome to \n MediScheduler",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Form Card
                  Card(
                    elevation: 10,
                    shadowColor: Colors.grey,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 30,bottom: 30,right: 20,left: 20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            const Text(
                              "Create Account",
                              style: TextStyle(
                                fontSize: 20,
                                color: Colors.black87,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Name Field
                            TextFormField(
                              controller: nameController,
                              decoration: const InputDecoration(
                                labelText: 'Full Name',
                                prefixIcon: Icon(Icons.person),
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) =>
                              (value == null || value.trim().isEmpty)
                                  ? 'Please enter your name'
                                  : null,
                            ),
                            const SizedBox(height: 16),

                            // Email Field
                            TextFormField(
                              controller: emailController,
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                prefixIcon: Icon(Icons.email),
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) =>
                              (value == null || value.isEmpty)
                                  ? 'Please enter your email'
                                  : (!RegExp(r'^[\w-.]+@([\w-]+\.)+[\w]{2,4}$')
                                  .hasMatch(value))
                                  ? 'Enter a valid email'
                                  : null,
                            ),
                            const SizedBox(height: 16),

                            // Mobile Field
                            TextFormField(
                              controller: mobileController,
                              decoration: const InputDecoration(
                                labelText: 'Mobile Number',
                                prefixIcon: Icon(Icons.phone),
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.phone,
                              validator: (value) =>
                              (value == null || value.isEmpty)
                                  ? 'Please enter your mobile number'
                                  : (!RegExp(r'^\d{10}$').hasMatch(value))
                                  ? 'Mobile number must be 10 digits'
                                  : null,
                            ),
                            const SizedBox(height: 24),

                            // Submit Button
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  elevation: 5,
                                  shadowColor: Colors.grey,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                onPressed: () async{
                                  String otpCode=emailService.generateOtp();
                                  if (_formKey.currentState!.validate()) {
                                    final res=await emailService.sendOtpEmail(
                                      userEmail: emailController.text,
                                      userName: nameController.text,
                                      otpCode: otpCode,
                                      ctx: context
                                    );
                                    if(res){
                                      verifyOtp(otpCode);
                                    }
                                  }
                                },
                                icon: const Icon(Icons.lock_open),
                                label: const Text(
                                  'Send OTP',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }


  void verifyOtp(String otpCode){
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context)=>OtpVerificationPage(
          otp: otpCode,
          user: UserModel(email: emailController.text, name: nameController.text, mobile: mobileController.text),
          fromLogin: false,
        ),
      ),
    );
  }
}