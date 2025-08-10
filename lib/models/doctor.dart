import 'package:hive/hive.dart';

part 'doctor.g.dart';

@HiveType(typeId: 2)
class Doctor {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final String image;

  @HiveField(2)
  final int yearExp;

  @HiveField(3)
  final String clinicName;

  @HiveField(4)
  final String clinicLocation;

  @HiveField(5)
  final List<String> days;

  @HiveField(6)
  final String timings;

  @HiveField(7)
  final String specialization;

  @HiveField(8)
  final double clinicCharge;

  @HiveField(9)
  final String mobile;

  Doctor({
    required this.name,
    required this.image,
    required this.yearExp,
    required this.clinicName,
    required this.clinicLocation,
    required this.days,
    required this.timings,
    required this.specialization,
    required this.clinicCharge,
    required this.mobile,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      name: json['name'],
      image: json['image'],
      yearExp: json['year_exp'],
      clinicName: json['clinic_name'],
      clinicLocation: json['clinic_location'],
      days: List<String>.from(json['days']),
      timings: json['timings'],
      specialization: json['specialization'],
      clinicCharge: (json['clinic_charge'] as num).toDouble(),
      mobile: json['mobile'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'image': image,
      'year_exp': yearExp,
      'clinic_name': clinicName,
      'clinic_location': clinicLocation,
      'days': days,
      'timings': timings,
      'specialization': specialization,
      'clinic_charge': clinicCharge,
      'mobile': mobile,
    };
  }
}



//Female Doctors:
//"image": "https://img.freepik.com/free-photo/portrait-3d-female-doctor_23-2151107332.jpg"
//"image": "https://img.freepik.com/free-photo/portrait-3d-female-doctor_23-2151107240.jpg"
//"image": "https://img.freepik.com/premium-photo/female-doctor-with-glasses-stethoscope-her-neck_772720-9027.jpg"
//"image": "https://img.freepik.com/premium-photo/expressive-young-doctor-looking-camera-office_1079721-1650.jpg"
//"image": "https://img.freepik.com/free-photo/portrait-3d-female-doctor_23-2151107248.jpg"
//"image": "https://img.freepik.com/free-photo/portrait-3d-male-doctor_23-2151106862.jpg",
//"image": "https://img.freepik.com/premium-photo/3d-render-cartoon-character-caucasian-woman-doctor-wears-glasses-uniform-medical-clip-art-isolated-blue-violet-background-health-care-consultation-medical-science_1254992-230290.jpg"
//"image": "https://img.freepik.com/premium-photo/illustration-beautiful-female-doctor-wearing-stethoscope-white-background-4_976128-54.jpg"
//"image": "https://img.freepik.com/premium-vector/pixar-studios-style-features-image-happy-young-malay-woman-student-doctor_992397-20644.jpg"
//"image": "https://img.freepik.com/premium-photo/photo-young-professional-geneticist_1077802-128535.jpg"
//"image": "https://img.freepik.com/premium-photo/professional-grace-vector-illustration-beautiful-young-lady-doctor_1106493-27723.jpg"
//"image": "https://img.freepik.com/premium-photo/doctor-image-background_630796-541.jpg"


//Male Doctors:
//"image": "https://img.freepik.com/free-photo/portrait-3d-male-doctor_23-2151107221.jpg"
//"image": "https://img.freepik.com/free-photo/portrait-3d-male-doctor_23-2151107311.jpg"
//"image": "https://img.freepik.com/free-photo/portrait-3d-male-doctor_23-2151107407.jpg"
//"image": "https://img.freepik.com/free-photo/portrait-3d-male-doctor_23-2151106734.jpg"
//"image": "https://img.freepik.com/free-photo/portrait-3d-male-doctor_23-2151107519.jpg"
//"image": "https://img.freepik.com/free-photo/portrait-3d-male-doctor_23-2151107212.jpg"
//"image": "https://img.freepik.com/premium-photo/man-with-stethoscope-his-neck-is-shown_644690-102005.jpg"
//"image": "https://img.freepik.com/premium-photo/folkinspired-flat-style-illustration_1106493-543897.jpg"
//"image": "https://img.freepik.com/premium-photo/medical-authority-3d-portrait-male-doctor_1106493-71207.jpg"
//"image": "https://img.freepik.com/premium-photo/cartoon-man-with-stethoscope-hospital-generative-ai_974533-29496.jpg"
//"image": "https://img.freepik.com/premium-photo/cute-cartoon-boy-with-doctor-cloth-3d-character-clear-white-backgroung_862994-73091.jpg"
