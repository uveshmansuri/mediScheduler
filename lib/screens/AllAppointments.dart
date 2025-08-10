import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../models/user.dart';
import 'ConfirmBooking.dart';

class AllAppointmentsScreen extends StatefulWidget {
  const AllAppointmentsScreen({Key? key}) : super(key: key);

  @override
  State<AllAppointmentsScreen> createState() => _AllAppointmentsScreenState();
}

class _AllAppointmentsScreenState extends State<AllAppointmentsScreen> {
  late Box<AppointmentBooking> bookingBox;
  int _selectedTab = 0; // 0 = Upcoming, 1 = Past
  final DateFormat dateFormat = DateFormat('dd-MM-yyyy');

  @override
  void initState() {
    super.initState();
    bookingBox = Hive.box<AppointmentBooking>('bookings');
  }

  DateTime? _safeParseDate(String dateStr) {
    try {
      return dateFormat.parse(dateStr);
    } catch (_) {
      return null;
    }
  }

  DateTime _stripTime(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  DateTime? _parseTime(String timeStr) {
    try {
      final timeFormat = DateFormat('hh:mm a');
      final parsedTime = timeFormat.parse(timeStr);
      final now = DateTime.now();
      return DateTime(now.year, now.month, now.day,
          parsedTime.hour, parsedTime.minute);
    } catch (_) {
      return null;
    }
  }

  DateTime _getEndTime(String timeRange) {
    try {
      final endTimeStr = timeRange.split('-').last.trim();
      return _parseTime(endTimeStr) ?? DateTime.now();
    } catch (_) {
      return DateTime.now();
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return SafeArea(
      child: ValueListenableBuilder(
        valueListenable: bookingBox.listenable(),
        builder: (context, Box box, _) {
          if (box.isEmpty) {
            return _emptyState('No appointments found.');
          }

          final now = DateTime.now();
          final today = _stripTime(now);
          final allAppointments =
          box.values.cast<AppointmentBooking>().toList();

          final upcoming = <AppointmentBooking>[];
          final past = <AppointmentBooking>[];

          for (var appt in allAppointments) {
            final apptDate = _safeParseDate(appt.bookingDate);
            if (apptDate == null) continue;

            if (apptDate.isBefore(today)) {
              past.add(appt);
            } else if (apptDate.isAfter(today)) {
              upcoming.add(appt);
            } else {
              // Same day — compare end time
              final endTime = _getEndTime(appt.doctor.timings);
              if (now.isBefore(endTime)) {
                upcoming.add(appt);
              } else {
                past.add(appt);
              }
            }
          }

          upcoming.sort((a, b) =>
              _safeParseDate(a.bookingDate)!.compareTo(
                  _safeParseDate(b.bookingDate)!));
          past.sort((a, b) =>
              _safeParseDate(b.bookingDate)!.compareTo(
                  _safeParseDate(a.bookingDate)!));

          final displayedList =
          _selectedTab == 0 ? upcoming : past;

          return Column(
            children: [
              _buildToggleButtons(),
              Expanded(
                child: displayedList.isEmpty
                    ? _emptyState(
                  _selectedTab == 0
                      ? 'No upcoming appointments.'
                      : 'No past appointments.',
                )
                    : ListView.builder(
                  padding:
                  const EdgeInsets.only(top: 8, bottom: 16),
                  itemCount: displayedList.length,
                  itemBuilder: (context, index) {
                    return _appointmentCard(
                        displayedList[index]);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildToggleButtons() {
    final activeColor = Colors.blue;
    return Container(
      height: 65,
      color: Colors.cyan.shade50,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _tabItem("Upcoming", 0, activeColor),
          _tabItem("Past", 1, activeColor),
        ],
      ),
    );
  }

  Widget _tabItem(String title, int index, Color activeColor) {
    final isSelected = _selectedTab == index;
    return InkWell(
      onTap: () => setState(() => _selectedTab = index),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(
                  index==0 ? Icons.schedule : Icons.history,
                  size: isSelected ? 25 : 22,
                  color: isSelected ? activeColor : Colors.grey,
                ),
                SizedBox(width: 5,),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: isSelected ? 25 : 20,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? activeColor : Colors.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              height: 2,
              width: isSelected ? 100 : 0,
              decoration: BoxDecoration(
                color: activeColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _appointmentCard(AppointmentBooking appt) {
    final statusColor = _selectedTab==0
        ? appt.paid
          ? Colors.green
          : Colors.orange.shade700
        : Colors.cyan.shade400;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  statusColor.withOpacity(0.8),
                  statusColor,
                ],
              ),
              borderRadius:
              const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                const Icon(Icons.event_note, color: Colors.white, size: 32),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "Dr. ${appt.doctor.name}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                  ),
                ),
                if (_selectedTab == 0)
                  IconButton(
                    onPressed: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              BookingConfirmationScreen(appointment: appt),
                        ),
                      );
                    },
                    icon: Icon(Icons.chevron_right,
                        size: 28, color: Colors.white),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _infoRow(Icons.person, "${appt.patientName} (${appt.patientGender}, Age: ${appt.patientAge})"),
                const SizedBox(height: 10),
                _infoRow(Icons.calendar_today, "${appt.bookingDate}  •  ${appt.doctor.timings}"),
                const SizedBox(height: 10),
                _selectedTab==0 ? _statusRow(appt.paid) : _infoRow(Icons.commit, "Appointment Completed"),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.cyan),
        const SizedBox(width: 6),
        Expanded(child: Text(text)),
      ],
    );
  }

  Widget _statusRow(bool paid) {
    return Row(
      children: [
        Icon(
          paid ? Icons.check_circle : Icons.warning,
          size: 18,
          color: paid ? Colors.green : Colors.orange,
        ),
        const SizedBox(width: 6),
        Text(
          paid ? "PAID" : "NOT Paid",
          style: TextStyle(
            color: paid ? Colors.green : Colors.orange,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _emptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.event_busy, size: 80, color: Colors.cyan.shade300),
          const SizedBox(height: 12),
          Text(
            message,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}