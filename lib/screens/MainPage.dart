import 'package:clinic_app/models/user.dart';
import 'package:clinic_app/screens/AllAppointments.dart';
import 'package:clinic_app/screens/HomeScreen.dart';
import 'package:flutter/material.dart';

class MainPage extends StatefulWidget {
  final UserModel userModel;
  const MainPage({super.key, required this.userModel});
  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int selectedIndex = 0;
  List pages =[];

  @override
  void initState() {
    pages =[
      HomeScreen(user: widget.userModel,),
      AllAppointmentsScreen(),
    ];
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: selectedIndex == 0 ? Colors.white : Color(0xFFF4F8FF),
      bottomNavigationBar: BottomNavigationBar(
        elevation: 0,
        backgroundColor: Colors.white,
        unselectedItemColor: Colors.black26,
        selectedItemColor: Colors.blue,
        type: BottomNavigationBarType.fixed,
        currentIndex: selectedIndex,
        onTap: (value) {
          setState(() {
            selectedIndex = value;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month),
            label: "Schedule",
          ),
        ],
      ),
      body: pages[selectedIndex],
    );
  }
}