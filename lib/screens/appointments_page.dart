import 'package:flutter/material.dart';
import '../services/local_storage_service.dart';

class AppointmentsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('My Appointments')),
      body: ListView.builder(
        itemCount: 0,
        itemBuilder: (ctx, idx) {
          return ListTile(

          );
        },
      ),
    );
  }
}
