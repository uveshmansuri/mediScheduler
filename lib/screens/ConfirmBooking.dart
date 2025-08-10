import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/user.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

class BookingConfirmationScreen extends StatefulWidget {
  final AppointmentBooking appointment;
  const BookingConfirmationScreen({required this.appointment});

  @override
  State<BookingConfirmationScreen> createState() => _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState extends State<BookingConfirmationScreen> {

  pw.Document _generatePDF() {
    final pdf = pw.Document();
    final appt = widget.appointment;
    final dateFormat = DateFormat('EEE, MMM d, yyyy');

    pdf.addPage(
      pw.Page(
        margin: pw.EdgeInsets.all(24),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Clinic Header
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(appt.doctor.clinicName,
                        style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
                    pw.Text(appt.doctor.clinicLocation,
                        style: const pw.TextStyle(fontSize: 12)),
                    pw.Text("Timings: ${appt.doctor.timings} | Days Open: ${appt.doctor.days.join(",")}",
                        style: const pw.TextStyle(fontSize: 12)),
                    pw.SizedBox(height: 5),
                    pw.Divider(thickness: 1),
                  ],
                ),
              ),
              pw.SizedBox(height: 10),

              // Doctor Details
              pw.Text("Dr. ${appt.doctor.name}",
                  style: pw.TextStyle(fontSize: 25, fontWeight: pw.FontWeight.bold)),
              pw.Text("${appt.doctor.specialization}"),

              pw.SizedBox(height: 20),

              // Patient Details
              pw.Text("Patient Details:",
                  style: pw.TextStyle(fontSize: 25, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 5),
              pw.Text("Name: ${appt.patientName}"),
              pw.Text("Gender: ${appt.patientGender}"),
              pw.Text("Age: ${appt.patientAge}"),
              pw.SizedBox(height: 10),

              // Appointment Details
              pw.SizedBox(height: 5),
              pw.Text("Appointment Date: ${dateFormat.format(DateFormat('dd-MM-yyyy').parse(appt.bookingDate))}"),
              pw.Text("Timing: ${appt.doctor.timings}"),
              pw.SizedBox(height: 10),

              // Payment
              pw.SizedBox(height: 5),
              pw.Text("Payment Status: ${appt.paid ? "PAID" : "UNPAID"}",
                  style: pw.TextStyle(
                      color: appt.paid ? PdfColors.green : PdfColors.red,
                      fontWeight: pw.FontWeight.bold)),
              pw.Text("Charges: R.s.${appt.doctor.clinicCharge}"),
              pw.SizedBox(height: 20),

              pw.Divider(thickness: 1),
              pw.SizedBox(height: 5),

              // Warning / Attention
              pw.Text("Attention:",
                  style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: PdfColors.red)),
              pw.SizedBox(height: 5),
              pw.Text(
                    "\t**Bring Pdf of Receipt at clinic.\n"
                    "\t**Please arrive at the clinic at least 30 minutes before closing time.\n",
                style: const pw.TextStyle(fontSize: 15),
              ),

              pw.SizedBox(height: 75),

              pw.Center(
                child: pw.Text(
                  "Thank you for booking with ${appt.doctor.clinicName}",
                  style: pw.TextStyle(fontSize: 15, fontStyle: pw.FontStyle.italic),
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf;
  }

  @override
  Widget build(BuildContext context) {
    final appt = widget.appointment;
    final dateFormat = DateFormat('EEE, MMM d, yyyy');

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(10),
                children: [
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Column(
                        children: [
                          const Icon(Icons.verified, color: Colors.teal, size: 50),
                          Text(
                            "Booking Confirmed",
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: Colors.teal.shade700,
                            ),
                          ),
                          const SizedBox(height: 8),
        
                          ListTile(
                            title: Text(
                              appt.doctor.clinicName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 25,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(Icons.location_on, color: Colors.grey.shade700),
                                  title: Text(
                                    appt.doctor.clinicLocation,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ),
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(Icons.access_time_outlined, color: Colors.grey.shade700),
                                  title: Text(
                                    "${appt.doctor.days.join(", ")}\nTimings: ${appt.doctor.timings}",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Divider(),
                          ListTile(
                            leading: const Icon(Icons.person, color: Colors.teal),
                            title: Text(appt.patientName),
                            subtitle: Text("Gender: ${appt.patientGender}, Age: ${appt.patientAge}"),
                          ),
                          ListTile(
                            leading: const Icon(Icons.calendar_today, color: Colors.teal),
                            title: Text(dateFormat.format(
                              DateFormat('dd-MM-yyyy').parse(appt.bookingDate),
                            )),
                            subtitle: Text("Time: ${appt.doctor.timings}"),
                          ),
                          ListTile(
                            leading: const Icon(Icons.payment, color: Colors.teal),
                            title: Text(
                              appt.paid ? "PAID" : "UNPAID",
                              style: TextStyle(
                                color: appt.paid ? Colors.green : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text("Charges: ₹${appt.doctor.clinicCharge}"),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                _buildWarning("Bring PDF of Receipt at clinic."),
                const SizedBox(height: 10),
                _buildWarning("Arrive at clinic at least 30 minutes before closing time."),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 50),
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.picture_as_pdf, color: Colors.white, size: 25,),
                    label: const Text("Generate PDF Receipt",),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      minimumSize: const Size.fromHeight(50),
                    ),
                    onPressed: () => _printOrSharePdf(context),
                  ),
                ),
                const SizedBox(height: 5),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWarning(String msg){
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.orange),
        ),
        child: Row(
          children: [
            const Icon(Icons.warning, color: Colors.orange),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                msg,
                style: TextStyle(color: Colors.orange.shade900),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _printOrSharePdf(BuildContext context) async {
    final doc = _generatePDF();
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
    );
  }
}