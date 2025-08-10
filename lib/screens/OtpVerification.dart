import 'package:clinic_app/models/user.dart';
import 'package:clinic_app/screens/MainPage.dart';
import 'package:clinic_app/services/Email_Service.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

class OtpVerificationPage extends StatefulWidget {
  String otp;
  final UserModel user;
  final bool fromLogin;

  OtpVerificationPage({super.key, required this.otp, required this.user, required this.fromLogin});

  @override
  State<OtpVerificationPage> createState() => _OtpVerificationPageState();
}

class _OtpVerificationPageState extends State<OtpVerificationPage> {
  late List<TextEditingController> _otpControllers;
  late Timer _timer;
  int _secondsRemaining = 300; // 5 minutes
  bool isExpired=false;

  @override
  void initState() {
    super.initState();
    _otpControllers = List.generate(4, (index) => TextEditingController());
    _startTimer();
  }

  @override
  void dispose() {
    _timer.cancel();
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining == 0) {
        timer.cancel();
        setState(() {
          isExpired=true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("OTP expired. Please request a new one.")),
        );
      } else {
        setState(() {
          _secondsRemaining--;
        });
      }
    });
  }

  String _formatTime(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$secs';
  }

  Widget _buildOtpBox(int index) {
    return SizedBox(
      width: 45,
      child: TextField(
        controller: _otpControllers[index],
        keyboardType: TextInputType.number,
        maxLength: 1,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        decoration: const InputDecoration(
          counterText: '',
          border: OutlineInputBorder(),
        ),
        onChanged: (value) {
          if (value.isNotEmpty && index < 3) {
            FocusScope.of(context).nextFocus();
          } else if (value.isEmpty && index > 0) {
            FocusScope.of(context).previousFocus();
          }
        },
      ),
    );
  }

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
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
              child: Column(
                children: [
                  SizedBox(
                    height: logoSize / 2,
                    child: Image.asset("assets/images/icon.png"),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Verify OTP",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // OTP Card
                  Card(
                    elevation: 6,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          const Text(
                            "Enter the 4-digit OTP sent to your email",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: List.generate(4, _buildOtpBox),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            "Time remaining: ${_formatTime(_secondsRemaining)}",
                            style: const TextStyle(color: Colors.red),
                          ),
                          isExpired?Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: (){

                                },
                                child: Text("Resend Otp"),
                              ),
                            ),
                          ):const SizedBox(
                            height: 20,
                          ),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: isExpired?null:_verifyOtp,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isExpired?Colors.grey:null,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                "Verify OTP",
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _verifyOtp() async {
    final enteredOtp = _otpControllers.map((c) => c.text).join();

    if (enteredOtp.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter all 4 digits")),
      );
      return;
    }

    if (_secondsRemaining == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("OTP has expired")),
      );
      return;
    }

    if (enteredOtp == widget.otp) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("OTP verified successfully!")),
      );

      if (!widget.fromLogin) {
        await _storeUserInHive(widget.user);
      }
      await _storeInPref(widget.user);

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => MainPage(userModel: widget.user,)),
          (route)=>false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid OTP")),
      );
    }
  }

  void _resendOtp() async{
    final newOtp=emailService.generateOtp();
    bool res = await emailService.sendOtpEmail(
      userEmail: widget.user.email,
      userName: widget.user.name,
      otpCode: newOtp,
      ctx: context
    );
    if(res){
      setState(() {
        widget.otp=newOtp;
        isExpired=false;
        _secondsRemaining=30;
        _startTimer();
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("New Otp is sent to your email"),),);
    }else{

    }

  }

  Future<void> _storeUserInHive(UserModel user) async {
    final userBox = Hive.box<UserModel>('users');

    if (!userBox.containsKey(user.email)) {
      await userBox.put(user.email, user);
    }
  }

  Future<void> _storeInPref(UserModel user) async{
    final pref= await SharedPreferences.getInstance();
    pref.setBool("isLogedin", true);
    pref.setString("email", user.email);
    pref.setString("name", user.name);
    pref.setString("mobile", user.mobile);
  }
}