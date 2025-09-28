import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class TeacherDashboardPage extends StatefulWidget {
  const TeacherDashboardPage({Key? key}) : super(key: key);

  @override
  State<TeacherDashboardPage> createState() => _TeacherDashboardPageState();
}

class _TeacherDashboardPageState extends State<TeacherDashboardPage> {
  List<dynamic> periods = [];
  bool isLoading = true;

  // Store selected students for each period
  Map<int, List<int>> selectedStudentsMap = {};

  @override
  void initState() {
    super.initState();
    fetchTimetable();
  }

  /// Fetch timetable from Django
  Future<void> fetchTimetable() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("auth_token") ?? "";

    final response = await http.get(
      Uri.parse("http://127.0.0.1:8000/api/teacher/dashboard/"),
      headers: {"Authorization": "Token $token"},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data["status"] == true && data["statusCode"] == 200) {
        setState(() {
          periods = data["timetable"];
          isLoading = false;

          // Initialize selectedStudentsMap for each period
          for (var period in periods) {
            selectedStudentsMap[period["id"]] = [];
          }
        });
      } else {
        setState(() {
          isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("⚠️ ${data["message"] ?? "No data"}")),
        );
      }
    } else {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ Failed to load timetable")),
      );
    }
  }

  /// Submit Attendance
  Future<void> submitAttendance(
      int periodId, List<int> selectedStudents) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("auth_token") ?? "";

    final response = await http.post(
      Uri.parse("http://127.0.0.1:8000/api/submit-attendance/$periodId/"),
      headers: {
        "Authorization": "Token $token",
        "Content-Type": "application/json"
      },
      body: json.encode({"students": selectedStudents}),
    );

    if (response.statusCode == 200) {
      final resData = json.decode(response.body);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("✅ ${resData["message"] ?? "Attendance submitted"}"),
        ),
      );

      // Refresh timetable to update "marked" and "submitted" status
      fetchTimetable();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ Failed to submit attendance")),
      );
    }
  }

  Future<void> _logout() async {
    // ✅ Clear all SharedPreferences data
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    // ✅ Navigate back to Home/Login page
    if (!mounted) return; // safety check for async calls
    Navigator.pushReplacementNamed(context, "/login");
  }

  /// Check if current time is between start and end
  bool isCurrentTimeInRange(String startTime, String endTime) {
    final now = TimeOfDay.now();
    final startParts = startTime.split(":");
    final endParts = endTime.split(":");

    final start = TimeOfDay(
        hour: int.parse(startParts[0]), minute: int.parse(startParts[1]));
    final end =
        TimeOfDay(hour: int.parse(endParts[0]), minute: int.parse(endParts[1]));

    final nowMinutes = now.hour * 60 + now.minute;
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;

    return nowMinutes >= startMinutes && nowMinutes <= endMinutes;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Today's Timetable"),
        backgroundColor: Colors.blue, actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout, // direct call
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : periods.isEmpty
              ? const Center(
                  child: Text(
                    "📌 No timetable available today",
                    style: TextStyle(fontSize: 16),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: periods.length,
                  itemBuilder: (context, index) {
                    final period = periods[index];
                    final List<dynamic> students = period["students"];
                    final selectedStudents = selectedStudentsMap[period["id"]]!;

                    // Check if Submit button should be enabled
                    final bool canSubmit = period["submitted"] != true &&
                        selectedStudents.isNotEmpty &&
                        isCurrentTimeInRange(
                            period["start_time"], period["end_time"]);

                    return Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 5,
                      margin: const EdgeInsets.only(bottom: 20),
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 16),
                        title: Text(
                          "${period["class_name"]} - ${period["subject"]}",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        subtitle: Text(
                            "(${period["start_time"]} - ${period["end_time"]})"),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              children: [
                                for (var student in students)
                                  CheckboxListTile(
                                    value: student["marked"] == true ||
                                        selectedStudents
                                            .contains(student["id"]),
                                    onChanged: period["submitted"] == true ||
                                            student["marked"] == true
                                        ? null
                                        : (value) {
                                            setState(() {
                                              if (value == true) {
                                                selectedStudents
                                                    .add(student["id"]);
                                              } else {
                                                selectedStudents
                                                    .remove(student["id"]);
                                              }
                                            });
                                          },
                                    title: Text(student["username"]),
                                  ),
                                const SizedBox(height: 10),
                                ElevatedButton(
                                  onPressed: canSubmit
                                      ? () => submitAttendance(
                                            period["id"],
                                            selectedStudents,
                                          )
                                      : null,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        canSubmit ? Colors.green : Colors.grey,
                                  ),
                                  child: const Text("✅ Submit Attendance"),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
