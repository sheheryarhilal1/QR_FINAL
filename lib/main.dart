import 'package:flutter/material.dart';
import 'attendence_model.dart';
import 'qr_scanner_screen.dart';
import 'save_data_screen.dart';

void main() {
  runApp(AttendanceApp());
}

class AttendanceApp extends StatefulWidget {
  @override
  State<AttendanceApp> createState() => _AttendanceAppState();
}

class _AttendanceAppState extends State<AttendanceApp> {
  List<AttendanceRecord> savedRecords = [];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "QR Attendance",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: "/scanner",
      routes: {
        "/scanner": (context) {
          final existing =
              ModalRoute.of(context)?.settings.arguments as AttendanceRecord?;

          return QRScannerScreen(
            existingRecord: existing, // ✅ edit record bhejna
            onSave: (record) {
              setState(() {
                if (existing != null) {
                  // ✅ update same card
                  int index = savedRecords.indexOf(existing);
                  if (index != -1) {
                    savedRecords[index] = record;
                  }
                } else {
                  // ✅ new entry
                  savedRecords.add(record);
                }
              });
            },
          );
        },
        "/saved": (context) => SavedDataScreen(
              records: savedRecords,
              onEdit: (record) {
                Navigator.pushNamed(
                  context,
                  "/scanner",
                  arguments: record, // ✅ record pass for editing
                );
              },
            ),
      },
    );
  }
}
