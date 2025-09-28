// import 'package:flutter/material.dart';
// import 'app_drawer.dart'; 

// class AttendancePercentagePage extends StatelessWidget {
//   final String username;
//   AttendancePercentagePage({required this.username});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(centerTitle: true, title: Text("Attendance Percentage")),
//       drawer: AppDrawer(username: username),
//       body: Center(
//         child: Text("Attendance Percentage Page",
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

// class ViewAttendancePage extends StatefulWidget {
//   final String username;
//   const ViewAttendancePage(this.username, {Key? key}) : super(key: key);

//   @override
//   State<ViewAttendancePage> createState() => _ViewAttendancePageState();
// }

// class _ViewAttendancePageState extends State<ViewAttendancePage> {
//   String username = "";
//   String semesterRange = "";
//   List<dynamic> records = [];
//   Map<String, dynamic> summary = {};
//   bool loading = true;

//   @override
//   void initState() {
//     super.initState();
//     fetchAttendance();
//   }

//   Future<void> fetchAttendance() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     String? token = prefs.getString("auth_token");

//     if (token == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("No token found, please login")),
//       );
//       return;
//     }

//     final url = Uri.parse("http://127.0.0.1:8000/record_list_api/");
//     final response = await http.post(
//       url,
//       headers: {
//         "Authorization": "Token $token",
//       },
//     );

//     if (response.statusCode == 200) {
//       final data = json.decode(response.body);
//       setState(() {
//         username = data["username"] ?? "";
//         semesterRange = data["semester_range"] ?? "";
//         records = data["records"] ?? [];
//         summary = data["summary"] ?? {};
//         loading = false;
//       });
//     } else {
//       setState(() => loading = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Failed to fetch attendance")),
//       );
//     }
//   }

//   void showAbsentPopup(List<dynamic> absentList) {
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: Text(
//           "ABSENT MARKED BY",
//           style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold),
//         ),
//         content: SizedBox(
//           width: double.maxFinite,
//           child: ListView.builder(
//             shrinkWrap: true,
//             itemCount: absentList.length,
//             itemBuilder: (context, index) {
//               return ListTile(
//                 title: Text("${index + 1}. ${absentList[index]}"),
//               );
//             },
//           ),
//         ),
//         actions: [
//           TextButton(
//             child: Text("Close", style: TextStyle(color: Colors.red)),
//             onPressed: () => Navigator.pop(context),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Attendance Report"),
//         backgroundColor: Colors.teal,
//       ),
//       drawer: AppDrawer(username: username),
//       body: loading
//           ? Center(child: CircularProgressIndicator())
//           : SingleChildScrollView(
//               padding: EdgeInsets.all(12),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   if (username.isNotEmpty) ...[
//                     Text("User: $username",
//                         style: TextStyle(
//                             fontSize: 18, fontWeight: FontWeight.bold)),
//                     SizedBox(height: 4),
//                     Text("Semester: $semesterRange"),
//                     SizedBox(height: 20),

//                     /// Attendance Table
//                     SingleChildScrollView(
//                       scrollDirection: Axis.horizontal,
//                       child: DataTable(
//                         border: TableBorder.all(color: Colors.black, width: 1),
//                         columns: const [
//                           DataColumn(label: Text("Date")),
//                           DataColumn(label: Text("Attendance Time")),
//                           DataColumn(label: Text("OD Hours")),
//                           DataColumn(label: Text("OD Time")),
//                           DataColumn(label: Text("Total Time")),
//                           DataColumn(label: Text("Absent By")),
//                         ],
//                         rows: records.map((rec) {
//                           final absentList = rec["absent_Marked_by"] ?? [];
//                           return DataRow(
//                             cells: [
//                               DataCell(Text(rec["date"] ?? "")),
//                               DataCell(Text(rec["gps_time"] ?? "")),
//                               DataCell(Text(rec["od_hours"].toString())),
//                               DataCell(Text(rec["od_time"] ?? "")),
//                               DataCell(Text(rec["total_time"] ?? "")),
//                               DataCell(
//                                 ElevatedButton(
//                                   style: ElevatedButton.styleFrom(
//                                     backgroundColor: absentList.isNotEmpty
//                                         ? Colors.green
//                                         : Colors.grey,
//                                   ),
//                                   onPressed: absentList.isNotEmpty
//                                       ? () => showAbsentPopup(absentList)
//                                       : null,
//                                   child: Text("View"),
//                                 ),
//                               ),
//                             ],
//                           );
//                         }).toList(),
//                       ),
//                     ),

//                     SizedBox(height: 30),
//                     Text("Total Summary",
//                         style: TextStyle(
//                             fontSize: 18, fontWeight: FontWeight.bold)),
//                     SizedBox(height: 10),
//                     Text("Total Hours Attended: "
//                         "${summary["attended_hours"] ?? 0} hrs"),
//                     Text("Attendance Percentage: "
//                         "${summary["attendance_percentage"] ?? 0} %"),
//                   ],
//                 ],
//               ),
//             ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'app_drawer.dart';

class ViewAttendancePage extends StatefulWidget {
  final String username;
  const ViewAttendancePage(this.username, {Key? key}) : super(key: key);

  @override
  State<ViewAttendancePage> createState() => _ViewAttendancePageState();
}

class _ViewAttendancePageState extends State<ViewAttendancePage> {
  String username = "";
  String semesterRange = "";
  List<dynamic> records = [];
  Map<String, dynamic> summary = {};
  bool loading = true;

  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();

  @override
  void initState() {
    super.initState();
    fetchAttendance();
  }

  @override
  void dispose() {
    _verticalController.dispose();
    _horizontalController.dispose();
    super.dispose();
  }

  Future<void> fetchAttendance() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("auth_token");

    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("No token found, please login"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final url = Uri.parse("http://127.0.0.1:8000/api/record_list_api/");
    final response = await http.post(
      url,
      headers: {
        "Authorization": "Token $token",
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        username = data["username"] ?? "";
        semesterRange = data["semester_range"] ?? "";
        records = data["records"] ?? [];
        summary = data["summary"] ?? {};
        loading = false;
      });
    } else {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to fetch attendance"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void showAbsentPopup(List<dynamic> absentList) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 10,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "ABSENT MARKED BY",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: Colors.grey),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              Divider(thickness: 1),
              SizedBox(height: 10),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: 300),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: absentList.length,
                  itemBuilder: (context, index) => Card(
                    margin: EdgeInsets.symmetric(vertical: 4),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.teal.withOpacity(0.2),
                        child: Text("${index + 1}"),
                      ),
                      title: Text(absentList[index]),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text("Close", style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: EdgeInsets.all(16),
        width: 150,
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Attendance Report",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.teal,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      drawer: AppDrawer(),
      body: loading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.teal),
                  SizedBox(height: 16),
                  Text(
                    "Loading Attendance Data...",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: fetchAttendance,
              color: Colors.teal,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Section
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: Colors.teal.withOpacity(0.2),
                                  child: Icon(Icons.person, color: Colors.teal),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        username,
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Icon(Icons.calendar_today,
                                              size: 16, color: Colors.grey),
                                          SizedBox(width: 4),
                                          Text(
                                            semesterRange,
                                            style:
                                                TextStyle(color: Colors.grey),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 20),

                    // Summary Cards
                    Text(
                      "Attendance Summary",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                    SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildSummaryCard(
                          "Hours Attended",
                          "${summary["attended_hours"] ?? 0} hrs",
                          Colors.green,
                        ),
                        _buildSummaryCard(
                          "Percentage",
                          "${summary["attendance_percentage"] ?? 0}%",
                          Colors.blue,
                        ),
                      ],
                    ),
                    SizedBox(height: 20),

                    // Attendance Table
                    Text(
                      "Attendance Records",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                    SizedBox(height: 12),
                    Container(
                      height: 400,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            blurRadius: 10,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Card(
                          elevation: 0,
                          child: Scrollbar(
                            controller: _verticalController,
                            thumbVisibility: true,
                            child: SingleChildScrollView(
                              controller: _verticalController,
                              scrollDirection: Axis.vertical,
                              child: Scrollbar(
                                controller: _horizontalController,
                                thumbVisibility: true,
                                notificationPredicate: (notif) =>
                                    notif.metrics.axis == Axis.horizontal,
                                child: SingleChildScrollView(
                                  controller: _horizontalController,
                                  scrollDirection: Axis.horizontal,
                                  child: DataTable(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    headingRowColor:
                                        MaterialStateColor.resolveWith(
                                      (states) => Colors.teal.withOpacity(0.1),
                                    ),
                                    columns: const [
                                      DataColumn(
                                        label: Text(
                                          "Date",
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.teal,
                                          ),
                                        ),
                                      ),
                                      DataColumn(
                                        label: Text(
                                          "Attendance Time",
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.teal,
                                          ),
                                        ),
                                      ),
                                      DataColumn(
                                        label: Text(
                                          "OD Time",
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.teal,
                                          ),
                                        ),
                                      ),
                                      DataColumn(
                                        label: Text(
                                          "Total Time",
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.teal,
                                          ),
                                        ),
                                      ),
                                      DataColumn(
                                        label: Text(
                                          "Absent By",
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.teal,
                                          ),
                                        ),
                                      ),
                                    ],
                                    rows: records.map((rec) {
                                      final absentList =
                                          rec["absent_Marked_by"] ?? [];
                                      return DataRow(
                                        cells: [
                                          DataCell(
                                            Text(
                                              rec["date"] ?? "",
                                              style: TextStyle(
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                          DataCell(Text(rec["gps_time"] ?? "")),
                                          DataCell(Text(rec["od_time"] ?? "")),
                                          DataCell(
                                            Text(
                                              rec["total_time"] ?? "",
                                              style: TextStyle(
                                                fontWeight: FontWeight.w600,
                                                color: Colors.teal,
                                              ),
                                            ),
                                          ),
                                          DataCell(
                                            SizedBox(
                                              width: 100,
                                              child: ElevatedButton(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor:
                                                      absentList.isNotEmpty
                                                          ? Colors.teal
                                                          : Colors.grey[300],
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                  ),
                                                  padding: EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 6),
                                                ),
                                                onPressed: absentList.isNotEmpty
                                                    ? () => showAbsentPopup(
                                                        absentList)
                                                    : null,
                                                child: Text(
                                                  "View",
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: absentList.isNotEmpty
                                                        ? Colors.white
                                                        : Colors.grey[600],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 30),
                    // Footer Summary
                    Card(
                      color: Colors.teal.withOpacity(0.05),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: Colors.teal.withOpacity(0.2)),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Column(
                              children: [
                                Text(
                                  "Total Hours",
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  "${summary["attended_hours"] ?? 0} hrs",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.teal,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              width: 1,
                              height: 40,
                              color: Colors.teal.withOpacity(0.3),
                            ),
                            Column(
                              children: [
                                Text(
                                  "Percentage",
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  "${summary["attendance_percentage"] ?? 0}%",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.teal,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
