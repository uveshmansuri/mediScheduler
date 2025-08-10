import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<void> saveAppointments(List<Map<String, dynamic>> appts) async {
    await _prefs.setString('appointments', jsonEncode(appts));
  }

  List<Map<String, dynamic>> loadAppointments() {
    final data = _prefs.getString('appointments');
    if (data == null) return [];
    return List<Map<String, dynamic>>.from(jsonDecode(data));
  }
}
