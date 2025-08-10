import 'package:get/get.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'dart:convert';
import '../models/doctor.dart';
import '../models/symptom.dart';

class HomeController extends GetxController {
  var symptoms = <Symptom>[].obs;
  var doctors = <Doctor>[].obs;
  var selectedCategory = "Popular".obs;

  List<String> categories = [
    "All",
    "Popular",
    "Family Physician",
    "Pediatrician",
    "Cardiologist",
    "Dentist",
    "Orthopedics",
    "Ophthalmologist",
    "Dermatologist",
    "Gynecologist",
    "Endocrinologist",
  ];

  @override
  void onInit() {
    super.onInit();
    loadSymptoms();
    loadDoctors();
  }

  void loadSymptoms() async {
    final jsonString = await rootBundle.loadString('assets/data/symptoms.json');
    final List<dynamic> jsonResponse = json.decode(jsonString);
    final loadedSymptoms = jsonResponse.map((e) => Symptom.fromJson(e)).toList();
    symptoms.assignAll(loadedSymptoms);
  }

  void loadDoctors() async {
    final jsonString = await rootBundle.loadString('assets/data/doctors.json');
    final List<dynamic> jsonResponse = json.decode(jsonString);
    final loadedDocs = jsonResponse.map((e) => Doctor.fromJson(e)).toList();
    loadedDocs.sort((a, b) => b.yearExp.compareTo(a.yearExp));
    doctors.assignAll(loadedDocs);
  }

  List<Doctor> get filteredDoctors {
    if (selectedCategory.value == "All") {
      return doctors;
    } else if (selectedCategory.value == "Popular") {
      final topDocs = <String, Doctor>{};
      for (var doc in doctors) {
        if (!topDocs.containsKey(doc.specialization)) {
          topDocs[doc.specialization] = doc;
        }
      }
      return topDocs.values.toList();
    } else {
      return doctors
          .where((d) =>
      d.specialization.toLowerCase() ==
          selectedCategory.value.toLowerCase())
          .toList();
    }
  }
}