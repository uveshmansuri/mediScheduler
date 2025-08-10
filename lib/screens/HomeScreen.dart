import 'package:cached_network_image/cached_network_image.dart';
import 'package:clinic_app/models/user.dart';
import 'package:clinic_app/screens/DocterDetailPage.dart';
import 'package:clinic_app/screens/UserProfile.dart';
import 'package:flutter/material.dart';
import 'package:clinic_app/models/symptom.dart';
import 'package:clinic_app/models/doctor.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Controllers/HomeController.dart';

class HomeScreen extends StatefulWidget {
  UserModel user;
  HomeScreen({super.key, required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // List<Symptom> symptoms = [];
  // List<Doctor> doctors = [];

  final HomeController controller = Get.put(HomeController());

  @override
  void initState() {
    super.initState();
    // loadSymptoms();
    // loadDoctors();
  }

  // void loadSymptoms() async {
  //   final String jsonString =
  //   await rootBundle.loadString('assets/data/symptoms.json');
  //   final List<dynamic> jsonResponse = json.decode(jsonString);
  //   final List<Symptom> loadedSymptoms =
  //   jsonResponse.map((data) => Symptom.fromJson(data)).toList();
  //   setState(() {
  //     symptoms = loadedSymptoms;
  //   });
  // }
  //
  // void loadDoctors() async {
  //   final String jsonString =
  //   await rootBundle.loadString('assets/data/doctors.json');
  //   final List<dynamic> jsonResponse = json.decode(jsonString);
  //
  //   final List<Doctor> loadedDocs =
  //   jsonResponse.map((data) => Doctor.fromJson(data)).toList();
  //
  //   // Sort by experience in descending order
  //   loadedDocs.sort((a, b) => b.yearExp.compareTo(a.yearExp));
  //
  //   setState(() {
  //     doctors = loadedDocs;
  //   });
  // }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Obx((){
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            headerParts(),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child: Text(
                "What are your symptoms?",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  ...List.generate(
                    controller.symptoms.length,
                        (index) =>
                        Padding(
                          padding: index == 0
                              ? const EdgeInsets.only(left: 15, right: 15)
                              : const EdgeInsets.only(right: 15),
                          child: symptomCard(controller.symptoms[index]),
                        ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 15),
              child: Text(
                controller.selectedCategory.value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 10),

            //
            // Expanded(
            //   child: ListView.builder(
            //     itemCount: controller.doctors.length,
            //     padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            //     itemBuilder: (ctx, i) {
            //       return doctorCard(controller.doctors[i]);
            //     },
            //   ),
            // ),

            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 15),
                itemCount: controller.categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (ctx, i) {
                  final category = controller.categories[i];
                  final isSelected = controller.selectedCategory.value == category;
                  return ChoiceChip(
                    padding: const EdgeInsets.symmetric(horizontal: 5,),
                    label: Text(category),
                    selected: isSelected,
                    showCheckmark: false,
                    onSelected: (_) => controller.selectedCategory.value = category,
                    selectedColor: Colors.blue,
                    backgroundColor: Colors.grey.shade200,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black,
                    ),
                    shape : RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 10),

            // Filtered doctor list
            Expanded(
              child: Obx(() {
                final filtered = controller.filteredDoctors;
                return filtered.isNotEmpty
                    ? ListView.builder(
                  itemCount: filtered.length,
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                  itemBuilder: (ctx, i) {
                    return doctorCard(filtered[i]);
                  },
                )
                    : const Center(child: Text("No doctors found."));
              }),
            ),
          ],
        );
      }),
    );
  }

  Widget headerParts() {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      elevation: 2,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(15, 10, 15, 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  widget.user.name,
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue
                  ),
                ),
                const SizedBox(width: 10),
                Icon(Icons.waving_hand, color: Colors.amber, size: 25,),
              ],
            ),
            IconButton(
              onPressed:(){
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_)=>UserProfilePage(user: widget.user),),
                );
              },
              icon: Icon(Icons.person, size: 45, color: Colors.blue),
            ),
          ],
        ),
      ),
    );
  }

  Widget symptomCard(Symptom symptom) {
    return Container(
      margin: const EdgeInsets.only(bottom: 5),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade50,
            blurRadius: 6,
            offset: Offset(0, 3),
          )
        ],
      ),
      child: InkWell(
        onTap: () {
          showDoctorsForSymptom(symptom);
        },
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundImage: AssetImage(symptom.icon),
              backgroundColor: Colors.transparent,
            ),
            const SizedBox(width: 10),
            Text(symptom.symptom, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }

  Widget doctorCard(Doctor doc) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      color: Colors.grey.shade200,
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Hero(
          tag: doc.image,
          child: CircleAvatar(
            radius: 28,
            backgroundImage: CachedNetworkImageProvider(doc.image),
          ),
        ),
        title: Text(
          "Dr. ${doc.name}",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(doc.specialization),
        trailing: Text(
          "Experience : ${doc.yearExp} Years",
          style: TextStyle(fontSize: 10, wordSpacing: -1),
        ),
        onTap: () {
          Navigator.push(context,
              MaterialPageRoute(builder: (ctx) => Doctor_Detail(doctor: doc)));
        },
      ),
    );
  }

  void showDoctorsForSymptom(Symptom symptom) {
    final filteredDoctors = controller.doctors.where((doc) {
      return symptom.related_specializations.any((spec) =>
      doc.specialization.toLowerCase() == spec.toLowerCase());
    }).toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Column(
                children: [
                  Container(
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Doctors for ${symptom.symptom}",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: filteredDoctors.isNotEmpty
                        ? ListView.builder(
                      controller: scrollController,
                      itemCount: filteredDoctors.length,
                      itemBuilder: (ctx, i) =>
                          doctorCard(filteredDoctors[i]),
                    )
                        : const Center(child: Text("No doctors found.")),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}