import 'dart:async';

import 'package:clinic_app/models/user.dart';
import 'package:clinic_app/screens/Login.dart';
import 'package:clinic_app/screens/MainPage.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _shimmerAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _scaleAnimation = Tween<double>(begin: 0.7, end: 1.0)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));
    _shimmerAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeIn)
    );
    _controller.forward();

    Timer(Duration(seconds: 4), () {
      check();
    });
  }

  void check() async{
    final pref=await SharedPreferences.getInstance();
    bool isLogedin=pref.getBool("isLogedin") ?? false;

    if(isLogedin==true){

      String email = pref.getString("email")!;
      String name = pref.getString("name")!;
      String mobile = pref.getString("mobile")!;

      UserModel user=UserModel(email: email, name: name, mobile: mobile);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_)=>MainPage(
          userModel: user,
        ),),
      );
    }else{
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_)=>LoginPage(),),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Responsive design with MediaQuery
    final logoSize = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.red.shade100, Colors.blueAccent.shade100, Colors.pinkAccent.shade100],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: FadeTransition(
              opacity: _animation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.max,
                children: [
                  ScaleTransition(
                    scale: _scaleAnimation,
                    child: FadeTransition(
                      opacity: _animation,
                      child: Image.asset(
                        "assets/images/icon.png",
                        width: logoSize,
                        height: logoSize,
                      ),
                    ),
                  ),
                  AnimatedBuilder(
                    animation: _shimmerAnimation,
                    builder: (context, child) {
                      return Opacity(
                        opacity: _shimmerAnimation.value,
                        child: Text(
                          'Welcome to MediScheduler',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            shadows: [
                              Shadow(
                                blurRadius: 20,
                                color: Colors.blueAccent,
                                offset: Offset(2, 2),
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  SizedBox(height: 20,),

                  Container(
                    width: logoSize/1.5,
                    height: 7,
                    child: LinearProgressIndicator(
                      color:Colors.blueAccent.shade700,
                      backgroundColor: Colors.grey.shade400,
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
}