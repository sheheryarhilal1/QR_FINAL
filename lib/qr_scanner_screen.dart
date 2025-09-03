import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'attendence_model.dart';

class QRScannerScreen extends StatefulWidget {
  final Function(AttendanceRecord) onSave;

  const QRScannerScreen({super.key, required this.onSave, required existingRecord});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  AttendanceRecord? scannedRecord;
  AttendanceRecord? existingRecord; // edit se aaya record

  final teacherController = TextEditingController();
  final classIdController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    teacherController.dispose();
    classIdController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void handleScan(String data) {
    try {
      final jsonData = json.decode(data);
      final newRecord = AttendanceRecord.fromQR(jsonData);

      setState(() {
        if (existingRecord != null) {
          // ✅ Agar edit mode hai → purane record ka data preserve
          newRecord.teacherName = existingRecord!.teacherName;
          newRecord.classId = existingRecord!.classId;
          newRecord.password = existingRecord!.password;
          newRecord.timeIn = existingRecord!.timeIn;
          newRecord.timeOut = existingRecord!.timeOut;
        }

        scannedRecord = newRecord;

        teacherController.text = newRecord.teacherName;
        classIdController.text = newRecord.classId;
        passwordController.text = newRecord.password;
      });

      // ✅ Popup sirf QR scan ke baad khulega
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showDetailsDialog();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid QR format")),
      );
    }
  }

  void showDetailsDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text("Attendance Details"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: teacherController,
                decoration: const InputDecoration(labelText: "Teacher Name"),
                onChanged: (v) => scannedRecord!.teacherName = v,
              ),
              TextField(
                controller: classIdController,
                decoration: const InputDecoration(labelText: "Class ID"),
                onChanged: (v) => scannedRecord!.classId = v,
              ),
              TextField(
                controller: passwordController,
                decoration: const InputDecoration(labelText: "Password"),
                obscureText: true,
                onChanged: (v) => scannedRecord!.password = v,
              ),
              const SizedBox(height: 10),
              Text("⏰ Time In: ${scannedRecord?.timeIn.isNotEmpty == true ? scannedRecord?.timeIn : "Not marked"}"),
              Text("⏳ Time Out: ${scannedRecord?.timeOut ?? "Not marked"}"),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: const Text("Mark Time In"),
            onPressed: () {
              setState(() {
                if (scannedRecord!.timeIn.isEmpty) {
                  scannedRecord!.timeIn = DateTime.now().toString();
                }
              });
              widget.onSave(scannedRecord!);
              Navigator.pop(context);
              Navigator.pushReplacementNamed(
                context,
                "/saved",
                arguments: scannedRecord,
              );
            },
          ),
          TextButton(
            child: const Text("Mark Time Out"),
            onPressed: () {
              setState(() {
                scannedRecord!.timeOut = DateTime.now().toString();
              });
              widget.onSave(scannedRecord!);
              Navigator.pop(context);
              Navigator.pushReplacementNamed(
                context,
                "/saved",
                arguments: scannedRecord,
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Agar edit ke liye aaye ho to record preserve karo
    final existing = ModalRoute.of(context)!.settings.arguments as AttendanceRecord?;
    if (existing != null && existingRecord == null) {
      existingRecord = existing;
    }

    return Scaffold(
      appBar: AppBar(title: const Text("📷 Scan QR")),
      body: scannedRecord == null
          ? MobileScanner(
              onDetect: (capture) {
                final code = capture.barcodes.first.rawValue;
                if (code != null) {
                  handleScan(code);
                }
              },
            )
          : const Center(child: Text("Record loaded, check popup")),
    );
  }
}
