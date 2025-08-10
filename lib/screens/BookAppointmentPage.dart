import 'package:clinic_app/screens/ConfirmBooking.dart';
import 'package:clinic_app/services/Email_Service.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:clinic_app/models/doctor.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../models/user.dart';

class BookAppointmentScreen extends StatefulWidget {
  final Doctor doctor;
  final MaterialColor color;
  const BookAppointmentScreen({required this.doctor, required this.color, Key? key}) : super(key: key);

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  DateTime? _selectedDay;
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _ageCtrl = TextEditingController();
  String? _gender = 'Male';
  bool _isBooking = false;
  String? _dateError;
  bool _prepaid = false;
  late Razorpay _razorpay;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay()
      ..on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess)
      ..on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError)
      ..on(Razorpay.EVENT_EXTERNAL_WALLET, (_) {});
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _razorpay.clear();
    super.dispose();
  }

  int? _dayAbbrToInt(String abbr) {
    switch (abbr.substring(0, 3).toLowerCase()) {
      case "mon":
        return DateTime.monday;
      case "tue":
        return DateTime.tuesday;
      case "wed":
        return DateTime.wednesday;
      case "thu":
        return DateTime.thursday;
      case "fri":
        return DateTime.friday;
      case "sat":
        return DateTime.saturday;
      case "sun":
        return DateTime.sunday;
      default:
        return null;
    }
  }

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final lastDay = now.add(Duration(days: 30));
    final availWeekdays = widget.doctor.days.map(_dayAbbrToInt).whereType<int>().toList();

    DateTime initDate = now.add(const Duration(days: 1));
    while (!availWeekdays.contains(initDate.weekday)) {
      initDate = initDate.add(const Duration(days: 1));
    }

    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initDate,
      firstDate: now.add(const Duration(days: 1)),
      lastDate: lastDay,
      selectableDayPredicate: (day) => availWeekdays.contains(day.weekday),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.light(primary: widget.color),
          dialogBackgroundColor: Colors.white,
        ),
        child: child!,
      ),
    );

    if (picked != null) {
      setState(() {
        _selectedDay = picked;
        _dateError = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('EEE, MMM d, yyyy');
    final MaterialColor selected_color=widget.color;
    return Scaffold(
      backgroundColor: selected_color.shade100,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                children: [
                  _doctorHeader(),
                  const SizedBox(height: 15),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      child: Padding(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _datePickerTile(dateFormat),
                            if (_dateError != null)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 6),
                                child: Text(_dateError!, style: TextStyle(color: Colors.red)),
                              ),
                            const SizedBox(height: 10),
                            _textField(label: "Patient Name", icon: Icons.person, controller: _nameCtrl),
                            const SizedBox(height: 14),
                            _genderField(),
                            const SizedBox(height: 14),
                            _textField(
                              label: "Age",
                              icon: Icons.cake,
                              controller: _ageCtrl,
                              type: TextInputType.number,
                            ),
                            const SizedBox(height: 16),
                            _paymentOptionSelector(),
                            const SizedBox(height: 25),
                            Center(child: _confirmButton()),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
              ),
            ),
            // Loader overlay
            if (_isBooking)
              Container(
                color: Colors.black.withOpacity(0.4),
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _doctorHeader() {
    return Container(
      padding: const EdgeInsets.only(left: 10,right: 20, bottom: 15),
      color: widget.color,
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: (){
                  Navigator.pop(context);
                },
                icon: Icon(Icons.arrow_back_ios,color: widget.color.shade50,size: 25,),
              ),
              SizedBox(width: 10,),
              Text("Book Appointment",style: TextStyle(color: widget.color.shade50,fontSize: 25,),),
            ],
          ),
          SizedBox(height: 20,),
          Row(
            children: [
              CircleAvatar(
                backgroundColor: widget.color.shade50,
                radius: 32,
                backgroundImage: widget.doctor.image != null ? NetworkImage(widget.doctor.image) : null,
                child: widget.doctor.image == null
                    ? Icon(Icons.person, size: 34, color: widget.color.shade700)
                    : null,
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Dr. ${widget.doctor.name}",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: widget.color.shade50)),
                    const SizedBox(height: 3),
                    Text(widget.doctor.specialization,
                        style: TextStyle(fontSize: 16, color: widget.color.shade100)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _datePickerTile(DateFormat dateFormat) {
    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: Icon(Icons.calendar_today, color: widget.color),
      title: Text(
        _selectedDay == null ? "Pick Appointment Date" : dateFormat.format(_selectedDay!),
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: _selectedDay == null ? Colors.grey[600] : widget.color.shade800,
        ),
      ),
      trailing: Icon(Icons.edit_calendar, color: widget.color.shade400),
      onTap: () => _pickDate(context),
    );
  }

  Widget _textField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    TextInputType? type,
  }) {
    return TextField(
      controller: controller,
      keyboardType: type ?? TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: widget.color),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _genderField() {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: "Gender",
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _gender,
          items: [
            DropdownMenuItem(value: "Male", child: Row(
              children: [
                Icon(Icons.male,color: Colors.blue,),
                Text('Male'),
              ],
            )),
            DropdownMenuItem(value: "Female", child: Row(
              children: [
                Icon(Icons.female,color: Colors.pink,),
                Text('Female'),
              ],
            )),
          ],
          onChanged: (val) => setState(() => _gender = val),
        ),
      ),
    );
  }

  Widget _paymentOptionSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Payment Option",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.cyan[900],
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
            color: Colors.white,
          ),
          child: Column(
            children: [
              RadioListTile<bool>(
                value: true,
                groupValue: _prepaid,
                activeColor: widget.color,
                title: Text("Pay now (₹${widget.doctor.clinicCharge})",
                    style: TextStyle(fontWeight: FontWeight.w500)),
                subtitle: Text("Secure your slot by paying online"),
                onChanged: (val) => setState(() => _prepaid = val!),
              ),
              Divider(height: 0, thickness: 1, color: Colors.grey.shade200),
              RadioListTile<bool>(
                value: false,
                groupValue: _prepaid,
                activeColor: widget.color,
                title: const Text("Pay at clinic",
                    style: TextStyle(fontWeight: FontWeight.w500)),
                subtitle: const Text("You can pay when you visit"),
                onChanged: (val) => setState(() => _prepaid = val!),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _confirmButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        icon: Icon(Icons.event_available, size: 26, color: Colors.white,),
        label: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10.0),
          child: Text(
            _prepaid ? "Pay & Confirm" : "Confirm Appointment",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _prepaid ? Colors.green.shade600 : Colors.cyan.shade600,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        ),
        onPressed: () {
          if (_selectedDay == null) {
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Please select a date.")));
            return;
          }
          if (_nameCtrl.text.trim().isEmpty || _ageCtrl.text.trim().isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Please enter all details.")));
            return;
          }
          setState(() => _isBooking = true);
          if (_prepaid) {
            _startPayment();
          } else {
            _book(paid: false);
          }
        },
      ),
    );
  }

  Future<void> _book({required bool paid}) async {
    final prefs = await SharedPreferences.getInstance();
    final userEmail = prefs.getString('email');
    if (userEmail == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Please login again.")));
      setState(() => _isBooking = false);
      return;
    }

    final appointment = AppointmentBooking(
      patientName: _nameCtrl.text.trim(),
      patientGender: _gender ?? 'Male',
      patientAge: _ageCtrl.text.trim(),
      doctor: widget.doctor,
      bookingDate: DateFormat('dd-MM-yyyy').format(_selectedDay!),
      paid: paid,
    );

    try {
      Box<AppointmentBooking> bookingBox;
      bookingBox = Hive.box<AppointmentBooking>('bookings');

      await bookingBox.add(appointment);
      await emailService.sendAppointmentConfirmationEmail(
        patientName: appointment.patientName, doctorName: appointment.doctor.name,
        specialty: appointment.doctor.specialization, appointmentDate: appointment.bookingDate,
        appointmentTime: appointment.doctor.timings, clinicName: appointment.doctor.clinicName,
        clinicAddress: appointment.doctor.clinicLocation,
        instructions: "**Bring Pdf of Receipt at clinic.\n"
        "**Please arrive at the clinic at least 30 minutes before closing time.\n",
        platformName: "MediScheduler",
        email: userEmail,
      );
      setState(() => _isBooking = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Appointment Booked Successfully"),),
      );
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => BookingConfirmationScreen(
              appointment: appointment,
            ),
          ),
              (route) => route.isFirst,
        );
      }
    } catch (e) {
      setState(() => _isBooking = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Booking failed: $e")));
    }
  }


  void _startPayment() {
    final int amountInPaise = (widget.doctor.clinicCharge.toInt()) * 100;
    final options = {
      'key': 'rzp_test_1DP5mmOlF5G5ag', // Use environment-secure key in production
      'amount': amountInPaise,
      'name': 'MediScheduler',
      'description': 'Appointment with Dr. ${widget.doctor.name}',
      'prefill': {'contact': '', 'email': ''},
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      print('Razorpay error: $e');
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    await _book(paid: true);
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    setState(() => _isBooking = false);
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Payment failed. Please try again.")));
  }
}