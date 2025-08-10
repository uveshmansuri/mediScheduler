import 'package:hive/hive.dart';

import 'doctor.dart';
part 'user.g.dart';

@HiveType(typeId: 0)
class UserModel {
  @HiveField(0)
  String email;

  @HiveField(1)
  String name;

  @HiveField(2)
  String mobile;

  UserModel({
    required this.email,
    required this.name,
    required this.mobile,
  });
}


@HiveType(typeId: 1)
class AppointmentBooking {
  @HiveField(0)
  String patientName;

  @HiveField(1)
  String patientGender;

  @HiveField(2)
  String patientAge;

  @HiveField(3)
  Doctor doctor;

  @HiveField(4)
  String bookingDate;

  @HiveField(5)
  bool paid;

  AppointmentBooking({
    required this.patientName,
    required this.patientGender,
    required this.patientAge,
    required this.doctor,
    required this.bookingDate,
    required this.paid,
  });
}