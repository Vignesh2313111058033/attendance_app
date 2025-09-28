// import 'package:flutter/material.dart';
// import 'app_drawer.dart';

// class UpdateAttendancePage extends StatelessWidget {
//   final String username;
//   UpdateAttendancePage({required this.username});
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(centerTitle: true, title: Text("Update Attendance")),
//       drawer: AppDrawer(username: username),
//       body: Center(
//         child: Text("Update Attendance Page",
//             style: TextStyle(fontSize: 22)),
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'app_drawer.dart';

// class UpdateAttendancePage extends StatefulWidget {
//   final String username;
//   UpdateAttendancePage({required this.username});

//   @override
//   _UpdateAttendancePageState createState() => _UpdateAttendancePageState();
// }

// class _UpdateAttendancePageState extends State<UpdateAttendancePage> {
//   bool isLoading = false;

//   Future<void> updateAttendance() async {
//     setState(() => isLoading = true);

//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     int previousMilliseconds = prefs.getInt("previousMilliseconds") ?? 0;
//     String? registerNumber = prefs.getString("user_id");

//     // ⏰ Allow button only between 1:00 PM and 8:55 AM
//     DateTime now = DateTime.now();
//     TimeOfDay currentTime = TimeOfDay.fromDateTime(now);

//     bool isAllowed = (currentTime.hour >= 13 || currentTime.hour < 9) || 
//         (currentTime.hour == 8 && currentTime.minute < 55);

//     if (!isAllowed) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("You can update only between 1:00 PM - 8:55 AM ⏰")),
//       );
//       setState(() => isLoading = false);
//       return;
//     }

//     if (registerNumber == null || previousMilliseconds == 0) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("No data to update ⛔")),
//       );
//       setState(() => isLoading = false);
//       return;
//     }

//     try {
//       // 🌐 Example: Replace with your API URL
//       final url = Uri.parse("http://10.178.122.40:8000/api/update-attendance/");

//       final response = await http.post(
//         url,
//         headers: {"Content-Type": "application/json"},
//         body: jsonEncode({
//           "user_id":  registerNumber,
//           "previousMilliseconds": previousMilliseconds,
//         }),
//       );

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);

//         if (data["status"] == "success") {
//           // ✅ Reset stopwatch after successful update
//           await prefs.setInt("previousMilliseconds", 0);

//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text("Attendance Updated Successfully ✅")),
//           );
//         } else {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text("Update Failed ❌")),
//           );
//         }
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text("Server Error ⚠️")),
//         );
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Error: $e")),
//       );
//     }

//     setState(() => isLoading = false);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(centerTitle: true, title: Text("Update Attendance")),
//       drawer: AppDrawer(username: widget.username),
//       body: Center(
//         child: isLoading
//             ? CircularProgressIndicator()
//             : ElevatedButton(
//                 onPressed: updateAttendance,
//                 child: Text("Update Attendance"),
//               ),
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'app_drawer.dart';

// class UpdateAttendancePage extends StatefulWidget {
//   final String username;
//   UpdateAttendancePage({required this.username});

//   @override
//   _UpdateAttendancePageState createState() => _UpdateAttendancePageState();
// }

// class _UpdateAttendancePageState extends State<UpdateAttendancePage> {
//   bool isLoading = false;
//   int previousMilliseconds = 0;
//   int registerNumber = 0;

//   @override
//   void initState() {
//     super.initState();
//     _loadStoredData();
//   }

//   Future<void> _loadStoredData() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     setState(() {
//       previousMilliseconds = prefs.getInt("previousMilliseconds") ?? 0;
//       registerNumber = prefs.getInt("user_id") ?? 0;

//       print("Loaded previousMilliseconds: $previousMilliseconds, registerNumber: $registerNumber");
//     });
//   }

//   /// ✅ Check if current time is allowed (1:00 PM → 8:55 AM)
//   bool get isAllowed {
//     final now = DateTime.now();
//     final currentTime = TimeOfDay.fromDateTime(now);
//     return (currentTime.hour >= 13 || currentTime.hour < 9) ||
//         (currentTime.hour == 8 && currentTime.minute < 55);
//   }

//   /// ⏱ Convert milliseconds → hh:mm:ss
//   String formatDuration(int milliseconds) {
//     final duration = Duration(milliseconds: milliseconds);
//     String twoDigits(int n) => n.toString().padLeft(2, '0');
//     final hours = twoDigits(duration.inHours);
//     final minutes = twoDigits(duration.inMinutes.remainder(60));
//     final seconds = twoDigits(duration.inSeconds.remainder(60));
//     return "$hours:$minutes:$seconds";
//   }

//   Future<void> updateAttendance() async {
//     if (registerNumber == 0 || previousMilliseconds == 0) {
//       print("previousMilliseconds: $previousMilliseconds, registerNumber: $registerNumber");
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("No data to update ⛔")),
//       );
//       return;
//     }

//     setState(() => isLoading = true);

//     try {
//       // 🌐 Example: Replace with your server API
//       final url = Uri.parse("http://127.0.0.1:8000/api/update-attendance/");

//       print("Updating attendance for user_id: $registerNumber with time: $previousMilliseconds ms");

//       final response = await http.post(
//         url,
//         headers: {"Content-Type": "application/json"},
//         body: jsonEncode({
//           "user_id": registerNumber,
//           "previousMilliseconds": previousMilliseconds,
//         }),
//       );

//       if (!mounted) return; // safety check

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);

//         print("Server response: $data");

//         if (data["status"] == "success") {
//           // ✅ Reset stopwatch after successful update
//           SharedPreferences prefs = await SharedPreferences.getInstance();
//           await prefs.setInt("previousMilliseconds", 0);

//           setState(() {
//             previousMilliseconds = 0;
//           });

//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text("Attendance Updated Successfully ✅")),
//           );
//         } else {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text("Update Failed ❌")),
//           );
//         }
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text("Server Error ⚠️")),
//         );
//       }
//     } catch (e) {
//       if (!mounted) return;
//       print("Error during update: $e");
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Error: $e")),
//       );
//     }

//     if (mounted) {
//       setState(() => isLoading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(centerTitle: true, title: Text("Update Attendance")),
//       drawer: AppDrawer(username: widget.username),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Text(
//               "Stored Time: ${formatDuration(previousMilliseconds)}",
//               style: TextStyle(fontSize: 20),
//             ),
//             SizedBox(height: 20),
//             isLoading
//                 ? CircularProgressIndicator()
//                 : ElevatedButton(
//                     onPressed: isAllowed && !isLoading
//                         ? updateAttendance
//                         : null, // disabled outside allowed time
//                     child: Text("Update Attendance"),
//                   ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'app_drawer.dart';

class UpdateAttendancePage extends StatefulWidget {
  final String username;
  UpdateAttendancePage({required this.username});

  @override
  _UpdateAttendancePageState createState() => _UpdateAttendancePageState();
}

class _UpdateAttendancePageState extends State<UpdateAttendancePage> {
  bool isLoading = false;
  int previousMilliseconds = 0;
  int registerNumber = 0;

  @override
  void initState() {
    super.initState();
    _loadStoredData();
  }

  Future<void> _loadStoredData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      previousMilliseconds = prefs.getInt("previousMilliseconds") ?? 0;
      registerNumber = prefs.getInt("user_id") ?? 0;

      print(
          "Loaded previousMilliseconds: $previousMilliseconds, registerNumber: $registerNumber");
    });
  }

  /// ✅ Check if current time is allowed (1:00 PM → 8:55 AM)
  bool get isAllowed {
    final now = DateTime.now();
    final currentTime = TimeOfDay.fromDateTime(now);
    return (currentTime.hour >= 13 || currentTime.hour < 9) ||
        (currentTime.hour == 8 && currentTime.minute < 55);
  }

  /// ⏱ Convert milliseconds → hh:mm:ss
  String formatDuration(int milliseconds) {
    final duration = Duration(milliseconds: milliseconds);
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$hours:$minutes:$seconds";
  }

  Future<void> updateAttendance() async {
    if (registerNumber == 0 || previousMilliseconds == 0) {
      print(
          "previousMilliseconds: $previousMilliseconds, registerNumber: $registerNumber");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("No data to update ⛔")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      // 🌐 Example: Replace with your server API
      final url = Uri.parse("http://127.0.0.1:8000/api/update-attendance/");

      print(
          "Updating attendance for user_id: $registerNumber with time: $previousMilliseconds ms");

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": registerNumber,
          "previousMilliseconds": previousMilliseconds,
        }),
      );

      if (!mounted) return; // safety check

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        print("Server response: $data");

        if (data["status"] == "success") {
          // ✅ Reset stopwatch after successful update
          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setInt("previousMilliseconds", 0);

          setState(() {
            previousMilliseconds = 0;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Attendance Updated Successfully ✅")),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Update Failed ❌")),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Server Error ⚠️")),
        );
      }
    } catch (e) {
      if (!mounted) return;
      print("Error during update: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: Text("Update Attendance")),
      drawer: AppDrawer(),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Stored Time: ${formatDuration(previousMilliseconds)}",
              style: TextStyle(fontSize: 20),
            ),
            SizedBox(height: 20),
            isLoading
                ? CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: isAllowed && !isLoading
                        ? updateAttendance
                        : null, // disabled outside allowed time
                    child: Text("Update Attendance"),
                  ),
          ],
        ),
      ),
    );
  }
}
