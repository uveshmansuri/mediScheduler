import 'package:clinic_app/screens/OtpVerification.dart';
import 'package:clinic_app/screens/Register.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../models/user.dart';
import '../services/Email_Service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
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
                    height: logoSize / 2,
                    child: Image.asset("assets/images/icon.png"),
                  ),

                  // Header
                  const Text(
                    "Welcome Back to MediScheduler",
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
                      padding: const EdgeInsets.only(top: 30, bottom: 5, right: 20, left: 20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            const Text(
                              "Login",
                              style: TextStyle(
                                fontSize: 20,
                                color: Colors.black87,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Email Input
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

                            const SizedBox(height: 24),

                            // Login Button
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
                                onPressed: () {
                                  if (_formKey.currentState!.validate()) {
                                    loginUser(emailController.text);
                                  }
                                },
                                icon: const Icon(Icons.lock_outline,),
                                label: const Text(
                                  'Login via OTP',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                            ),

                            SizedBox(height: 10,),

                            TextButton(
                              onPressed: (){
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_)=>RegisterPage(),
                                  ),
                                );
                              },
                              child: Text(
                                "Click Here to Register",
                                style: TextStyle(
                                  fontSize: 15,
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

  void loginUser(String email) async {
    final userBox = Hive.box<UserModel>('users');

    final user = userBox.get(email);

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No user found with this email")),
      );
      return;
    }

    else{
      String otpCode=emailService.generateOtp();
      final res = await emailService.sendOtpEmail(
        userEmail: emailController.text,
        userName: user.name,
        otpCode: otpCode,
        ctx: context,
      );
      if(res){
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OtpVerificationPage(
              otp: otpCode,
              user: user,
              fromLogin: true,
            ),
          ),
        );
      }
    }
  }
}