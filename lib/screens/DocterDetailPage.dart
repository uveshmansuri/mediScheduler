import 'package:cached_network_image/cached_network_image.dart';
import 'package:clinic_app/screens/BookAppointmentPage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:clinic_app/models/doctor.dart';
import 'package:url_launcher/url_launcher.dart';

class Doctor_Detail extends StatelessWidget {
  final Doctor doctor;
  Doctor_Detail({super.key, required this.doctor});

  MaterialColor selectedColor=Colors.cyan;

  @override
  Widget build(BuildContext context) {
    final Map<String, MaterialColor> specializationColors = {
      'Orthopedics': Colors.blueGrey,
      'Dermatologist': Colors.purple,
      'Pediatrician': Colors.blue,
      'Gynecologist': Colors.pink,
      'Family Physician': Colors.indigo,
      'Dentist': Colors.teal,
      'Cardiologist': Colors.red,
      'Endocrinologist': Colors.deepOrange,
      'Ophthalmologist': Colors.green,
    };

    selectedColor = specializationColors[doctor.specialization] ?? Colors.cyan;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
          child: Container(
            color: selectedColor.shade400,
            child: Column(
              children: [
                // Top Header
                Padding(
                  padding: const EdgeInsets.only(left: 10,right: 20, top: 10,),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                      ),
                      GestureDetector(
                        // onTap: () => launch("tel:${doctor.mobile}"),
                        onTap: () => call_doctor(context, selectedColor.shade400),
                        child: const Icon(Icons.phone, color: Colors.white),
                      ),
                    ],
                  ),
                ),

                // Profile
                Hero(
                  tag: doctor.image,
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.white.withOpacity(0.3),
                    backgroundImage: CachedNetworkImageProvider(doctor.image),
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  "Dr. ${doctor.name}",
                  style: TextStyle(
                    fontSize: 24,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
                Text(
                  doctor.specialization,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                    fontStyle: FontStyle.italic,
                  ),
                ),

                const SizedBox(height: 20),

                // Scrollable info
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.only(top: 20,),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                    ),

                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "About Doctor",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Colors.black87,
                            ),
                          ),

                          const SizedBox(height: 10),
                          Text(
                            "Dr. ${doctor.name} has over ${doctor.yearExp} years of experience as a ${doctor.specialization}.",
                            style: const TextStyle(height: 1.5, color: Colors.black87),
                            textAlign: TextAlign.justify,
                          ),

                          const SizedBox(height: 25),

                          _sections("Clinic Info", doctor.clinicName, doctor.clinicLocation, Icons.medical_services),

                          const SizedBox(height: 25),

                          _sections("Contect No", "${doctor.mobile}", null, Icons.phone,),

                          const SizedBox(height: 25),

                          _sections("Available Timings", doctor.days.join(', '), doctor.timings, Icons.access_time),

                          const SizedBox(height: 25),

                          _sections("Clinic Charges", "${doctor.clinicCharge}", null, Icons.attach_money),

                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ),
                ),

                Container(
                  width: double.infinity,
                  padding: EdgeInsets.only(bottom:10),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                  ),
                  child: Center(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context)=>BookAppointmentScreen(
                              doctor: doctor, color: selectedColor,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.event_available,color: Colors.white,size: 30,),
                      label: const Text(
                        "Book Appointment",
                        style: TextStyle(fontSize:20,fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: selectedColor.shade300,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15,horizontal: 30),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(100),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
    );
  }

  Widget _sections(String section_title,String section_subtitle,String? section_txt,IconData ic){
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          section_title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: selectedColor.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(ic, color: selectedColor),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    section_subtitle,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  if(section_txt != null)
                    const SizedBox(height: 4),
                  if(section_txt != null)
                    Text(
                      section_txt,
                      style: const TextStyle(color: Colors.grey),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  void call_doctor(BuildContext ctx, Color themeColor) {
    showDialog(
      context: ctx,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          backgroundColor: Colors.white,
          titlePadding: const EdgeInsets.only(top: 16, left: 16, right: 16),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          actionsPadding: const EdgeInsets.only(bottom: 12, right: 10),
          title: Row(
            children: [
              Icon(Icons.phone_forwarded, color: themeColor),
              const SizedBox(width: 10),
              const Text("Confirm Call"),
            ],
          ),
          content: Text(
            "Would you like to call Dr.${doctor.name} at ${doctor.mobile}?",
            style: TextStyle(color: Colors.grey.shade800),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Colors.grey,
              ),
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: themeColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                Navigator.of(ctx).pop();
                launch("tel:${doctor.mobile}");
              },
              child: const Text("Call"),
            ),
          ],
        );
      },
    );
  }
}