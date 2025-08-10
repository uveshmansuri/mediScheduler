import 'package:clinic_app/Controllers/HomeController.dart';
import 'package:clinic_app/screens/Splash.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/doctor.dart';
import 'models/user.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  Hive.registerAdapter(UserModelAdapter());
  Hive.registerAdapter(AppointmentBookingAdapter());
  Hive.registerAdapter(DoctorAdapter());

  await Hive.openBox<UserModel>('users');
  await Hive.openBox<AppointmentBooking>('bookings');
  await Hive.openBox<DoctorAdapter>("doctor");

  Get.put(HomeController());
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'MediScheduler',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: Splash(),
    );
  }
}