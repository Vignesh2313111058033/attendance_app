// import 'dart:async';
// import 'dart:ui';
// import 'package:flutter/material.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:flutter_background_service/flutter_background_service.dart';
// import 'package:flutter_background_service_android/flutter_background_service_android.dart';
// import 'app_drawer.dart';  // 👈 import the drawer widget
// /// College coordinates
// const double collegeLatitude = 13.031482;
// const double collegeLongitude = 80.203557;
// const double allowedRadius = 200; // meters

// /// Timers
// Timer? module2Timer;     // Location check every minute
// Timer? secondaryTimer;   // Stopwatch timer

// class HomeScreen extends StatefulWidget {
//   final String username;
//   HomeScreen(this.username);

//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
//   String stopwatchDisplay = "00:00:00";

//   @override
//   void initState() {
//     super.initState();
//     _loadStopwatch();
//     initializeService(); // Start background service
//   }

//   Future<void> _loadStopwatch() async {
//     final prefs = await SharedPreferences.getInstance();
//     int ms = prefs.getInt('previousMilliseconds') ?? 0;

//     if (!mounted) return;

//     setState(() {
//       stopwatchDisplay = formatTime(ms);
//     });
//   }

//   void onCheckInButtonPressed() async {
//     bool granted = await requestLocationPermissionAndStopIfDenied();
//     if (!granted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Location permission is required")),
//       );
//       return;
//     }

//     final now = DateTime.now();
//     if (now.hour >= 9 && now.hour < 13) {
//       final service = FlutterBackgroundService();
//       service.startService();
//       _startModule2(_loadStopwatch);
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Allowed only between 9:00 AM and 1:00 PM")),
//       );
//     }
//   }

//   Future<void> logout(BuildContext context) async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     await prefs.clear();
//     Navigator.pushReplacementNamed(context, "/");
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         centerTitle: true,
//         title: Text("Home")),
//         drawer: AppDrawer(username: widget.username),
      
//       // drawer: Drawer(
//       //   child: ListView(
//       //     padding: EdgeInsets.zero,
//       //     children: [
//       //       DrawerHeader(
//       //         decoration: BoxDecoration(color: Colors.blue),
//       //         child: Text(
//       //           "Welcome, ${widget.username} 👋",
//       //           style: TextStyle(color: Colors.white, fontSize: 20),
//       //         ),
//       //       ),
//       //       _drawerItem("Home", Icons.home, context, "home"),
//       //       _drawerItem("Profile", Icons.person, context, "profile"),
//       //       _drawerItem("Attendance Percentage", Icons.bar_chart, context, "attendance_percentage"),
//       //       _drawerItem("Update Attendance", Icons.edit, context, "update_attendance"),
//       //       ListTile(
//       //         leading: Icon(Icons.logout),
//       //         title: Text("Logout"),
//       //         onTap: () => logout(context),
//       //       ),
//       //     ],
//       //   ),
//       // ),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Text("Welcome, ${widget.username} 👋", style: TextStyle(fontSize: 22)),
//             SizedBox(height: 20),
//             Text("Stopwatch: $stopwatchDisplay", style: TextStyle(fontSize: 22)),
//             SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: onCheckInButtonPressed,
//               child: Text("Check In"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // Widget _drawerItem(String title, IconData icon, BuildContext context, String routeName) {
//   //   return ListTile(
//   //     leading: Icon(icon),
//   //     title: Text(title),
//   //     selected: ModalRoute.of(context)?.settings.name == "/$routeName",
//   //     selectedTileColor: Colors.blue.shade100,
//   //     onTap: () {
//   //       Navigator.pop(context); // close drawer
//   //       if (ModalRoute.of(context)?.settings.name != "/$routeName") {
//   //         Navigator.pushReplacementNamed(context, "/$routeName", arguments: {"username": widget.username});
//   //       }
//   //     },
//   //   );
//   // }
// }

// /// Request location permission + stop Module 3 if denied
// Future<bool> requestLocationPermissionAndStopIfDenied() async {
//   LocationPermission permission = await Geolocator.checkPermission();

//   if (permission == LocationPermission.denied) {
//     permission = await Geolocator.requestPermission();
//   }

//   if (permission == LocationPermission.denied ||
//       permission == LocationPermission.deniedForever) {
//     _stopModule3();
//     return false;
//   }

//   return true;
// }

// /// Module 2: Location check every minute
// Future<void> _startModule2([Future<void> Function()? _loadStopwatch]) async {
//   if (module2Timer != null && module2Timer!.isActive) {
//     print("📍 Module 2 already running");
//     return;
//   }

//   print("✅ Starting Module 2 (Location Check)");

//   module2Timer = Timer.periodic(Duration(minutes: 1), (_) async {
//     bool granted = await requestLocationPermissionAndStopIfDenied();
//     if (!granted) return;

//     bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
//     if (!serviceEnabled) {
//       print("location is off");
//       _stopModule3();
//       return;
//     }

//     try {
//       Position pos = await Geolocator.getCurrentPosition();
//       double distance = Geolocator.distanceBetween(
//         pos.latitude, pos.longitude, collegeLatitude, collegeLongitude,
//       );

//       final now = DateTime.now();
//       if (distance <= allowedRadius && now.hour < 13) {
//         print("module_3 was started");
//         _startModule3(_loadStopwatch);
//       } else {
//         print("module 3 was stopped");
//         _stopModule3();
//       }
//     } catch (e) {
//       print("⚠️ Location error: $e");
//     }
//   });

//   // Run immediately
//   module2Timer!.tick;
// }

// /// Module 3: Stopwatch
// void _startModule3(Future<void> Function()? _loadStopwatch) async {
//   if (secondaryTimer != null && secondaryTimer!.isActive) {
//     print("⏱ Stopwatch already running");
//     return;
//   }

//   final prefs = await SharedPreferences.getInstance();
//   int prevMs = prefs.getInt('previousMilliseconds') ?? 0;

//   print("▶ Starting Stopwatch");

//   secondaryTimer = Timer.periodic(Duration(seconds: 1), (timer) async {
//     prevMs += 1000;
//     await prefs.setInt('previousMilliseconds', prevMs);
//     print("Stopwatch: ${formatTime(prevMs)}");
//     if (_loadStopwatch != null) {
//       _loadStopwatch();
//     }
//   });
// }

// /// Stop stopwatch
// void _stopModule3() {
//   if (secondaryTimer != null && secondaryTimer!.isActive) {
//     secondaryTimer!.cancel();
//     secondaryTimer = null;
//     print("⏹ Stopwatch stopped");
//   }
// }

// /// Format milliseconds to HH:mm:ss
// String formatTime(int ms) {
//   int seconds = ms ~/ 1000;
//   int hours = seconds ~/ 3600;
//   int minutes = (seconds % 3600) ~/ 60;
//   int secs = seconds % 60;
//   return "${hours.toString().padLeft(2, '0')}:"
//       "${minutes.toString().padLeft(2, '0')}:"
//       "${secs.toString().padLeft(2, '0')}";
// }

// /// Background service setup
// Future<void> initializeService() async {
//   final service = FlutterBackgroundService();

//   await service.configure(
//     androidConfiguration: AndroidConfiguration(
//       onStart: onStart,
//       isForegroundMode: true,
//       autoStart: false,
//     ),
//     iosConfiguration: IosConfiguration(),
//   );
// }

// @pragma('vm:entry-point')
// void onStart(ServiceInstance service) async {
//   DartPluginRegistrant.ensureInitialized();
//   final prefs = await SharedPreferences.getInstance();

//   if (service is AndroidServiceInstance) {
//     service.setAsForegroundService();
//   }

//   String zoneStatus = "Unknown";

//   /// Foreground notification updater
//   Timer.periodic(Duration(seconds: 1), (_) async {
//     int ms = prefs.getInt('previousMilliseconds') ?? 0;
//     String timeFormatted = formatTime(ms);

//     bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
//     if (serviceEnabled) {
//       try {
//         Position pos = await Geolocator.getCurrentPosition();
//         double distance = Geolocator.distanceBetween(
//           pos.latitude, pos.longitude, collegeLatitude, collegeLongitude,
//         );
//         zoneStatus = distance <= allowedRadius ? "In Zone" : "Out of Zone";
//       } catch (_) {
//         zoneStatus = "Location Error";
//       }
//     } else {
//       zoneStatus = "Location Off";
//     }

//     if (service is AndroidServiceInstance) {
//       service.setForegroundNotificationInfo(
//         title: "Attendance Tracking",
//         content: "$timeFormatted • $zoneStatus",
//       );
//     }
//   });

//   _startModule2();
// }

// //----------------------------------------------------------------
// import 'dart:async';
// import 'dart:js';
// import 'dart:ui';
// import 'package:flutter/material.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:flutter_background_service/flutter_background_service.dart';
// import 'package:flutter_background_service_android/flutter_background_service_android.dart';
// import 'app_drawer.dart'; // 👈 import the drawer widget

// /// College coordinates
// const double collegeLatitude = 13.031482;
// const double collegeLongitude = 80.203557;
// const double allowedRadius = 200; // meters

// /// Timers
// Timer? module2Timer; // Location check every minute
// Timer? secondaryTimer; // Stopwatch timer

// class HomeScreen extends StatefulWidget {
//   final String username;
//   HomeScreen(this.username);

//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
//   String stopwatchDisplay = "00:00:00";

//   @override
//   void initState() {
//     super.initState();
//     _loadStopwatch();
//     initializeService(); // Start background service
//   }

//   Future<void> _loadStopwatch() async {
//     final prefs = await SharedPreferences.getInstance();
//     int ms = prefs.getInt('previousMilliseconds') ?? 0;

//     if (!mounted) return;

//     setState(() {
//       stopwatchDisplay = formatTime(ms);
//     });
//   }

//   void onCheckInButtonPressed(BuildContext context) async {
//     bool granted = await requestLocationPermissionAndStopIfDenied();
//     if (!granted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Location permission is required")),
//       );
//       return;
//     }

//     final now = DateTime.now();
//     if (now.hour >= 9 && now.hour < 13) {
//       final service = FlutterBackgroundService();
//       service.startService();
//       _startModule2(context,_loadStopwatch);
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Allowed only between 9:00 AM and 1:00 PM")),
//       );
//     }
//   }

//   Future<void> logout(BuildContext context) async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     await prefs.clear();
//     Navigator.pushReplacementNamed(context, "/login");
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(centerTitle: true, title: Text("Home")),
//       drawer: AppDrawer(),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Text("Welcome, ${widget.username} 👋",
//                 style: TextStyle(fontSize: 22)),
//             SizedBox(height: 20),
//             Text("Stopwatch: $stopwatchDisplay",
//                 style: TextStyle(fontSize: 22)),
//             SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: () => onCheckInButtonPressed(context),
//               child: Text("Check In"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // Widget _drawerItem(String title, IconData icon, BuildContext context, String routeName) {
//   //   return ListTile(
//   //     leading: Icon(icon),
//   //     title: Text(title),
//   //     selected: ModalRoute.of(context)?.settings.name == "/$routeName",
//   //     selectedTileColor: Colors.blue.shade100,
//   //     onTap: () {
//   //       Navigator.pop(context); // close drawer
//   //       if (ModalRoute.of(context)?.settings.name != "/$routeName") {
//   //         Navigator.pushReplacementNamed(context, "/$routeName", arguments: {"username": widget.username});
//   //       }
//   //     },
//   //   );
//   // }
// }

// /// Request location permission + stop Module 3 if denied
// Future<bool> requestLocationPermissionAndStopIfDenied() async {
//   LocationPermission permission = await Geolocator.checkPermission();

//   if (permission == LocationPermission.denied) {
//     permission = await Geolocator.requestPermission();
//   }

//   if (permission == LocationPermission.denied ||
//       permission == LocationPermission.deniedForever) {
//     _stopModule3();
//     return false;
//   }

//   return true;
// }

// /// Module 2: Location check every minute
// Future<void> _startModule2([BuildContext? context,Future<void> Function()? _loadStopwatch]) async {
//   if (module2Timer != null && module2Timer!.isActive) {
//     if (context != null) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text("your stopwatch already running")),
//     );}
//     print("📍 Module 2 already running");
//     return;
//   }

//   print("✅ Starting Module 2 (Location Check)");

//   module2Timer = Timer.periodic(Duration(minutes: 1), (_) async {
//     bool granted = await requestLocationPermissionAndStopIfDenied();
//     if (!granted) return;

//     bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
//     if (!serviceEnabled) {
//        if (context != null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text("your stop watch was stoped due loction is off ")),
//     );}
//       print("location is off");
//       _stopModule3();
//       return;
//     }

//     try {
//       Position pos = await Geolocator.getCurrentPosition();
//       double distance = Geolocator.distanceBetween(
//         pos.latitude,
//         pos.longitude,
//         collegeLatitude,
//         collegeLongitude,
//       );

//       final now = DateTime.now();
//       if (now.hour >= 13) {
//         print("⏹ Stopping Module 2 (time > 1PM)");
//         module2Timer?.cancel();
//         _stopModule3();
//         return;
//       }

//       if (distance <= allowedRadius && now.hour < 13) {
//          if (context != null) {
//             ScaffoldMessenger.of(context).showSnackBar(
//                const SnackBar(content: Text("your stopwatch is started")),
//                 );}
//         print("module_3 was started");
//         final prefs = await SharedPreferences.getInstance();
//         final storedMillis = prefs.getInt('date');
//         if (storedMillis != null) {
//           final storedDate = DateTime.fromMillisecondsSinceEpoch(storedMillis);

//           final today = DateTime.now();

//           final todayDate = DateTime(today.year, today.month, today.day);

//           if (storedDate.isAtSameMomentAs(todayDate)) {
//             print("Today ✅");
//           } else {
//             await prefs.setInt('previousMilliseconds', 0);
//           }
//         }

//         _startModule3(_loadStopwatch);
//       } else {
//         print("module_3 was stoped");
//         _stopModule3();
//       }
//     } catch (e) {
//       print("⚠️ Location error: $e");
//     }
//   });

//   // Run immediately
//   module2Timer!.tick;
// }

// /// Module 3: Stopwatch
// void _startModule3(Future<void> Function()? _loadStopwatch) async {
//   if (secondaryTimer != null && secondaryTimer!.isActive) {
//     print("⏱ Stopwatch already running");
//     return;
//   }

//   final prefs = await SharedPreferences.getInstance();
//   int prevMs = prefs.getInt('previousMilliseconds') ?? 0;

//   print("▶ Starting Stopwatch");

//   secondaryTimer = Timer.periodic(Duration(seconds: 1), (timer) async {
//     prevMs += 1000;
//     final now = DateTime.now();
//     final storedDateTime = DateTime(now.year, now.month, now.day);
//     await prefs.setInt('date', storedDateTime.millisecondsSinceEpoch);
//     await prefs.setInt('previousMilliseconds', prevMs);
//     print("Stopwatch: ${formatTime(prevMs)}");
//     if (_loadStopwatch != null) {
//       _loadStopwatch();
//     }
//   });
// }

// /// Stop stopwatch
// void _stopModule3() {
//   if (secondaryTimer != null && secondaryTimer!.isActive) {
//     secondaryTimer!.cancel();
//     secondaryTimer = null;
//     print("⏹ Stopwatch stopped");
//   }
// }

// /// Format milliseconds to HH:mm:ss
// String formatTime(int ms) {
//   int seconds = ms ~/ 1000;
//   int hours = seconds ~/ 3600;
//   int minutes = (seconds % 3600) ~/ 60;
//   int secs = seconds % 60;
//   return "${hours.toString().padLeft(2, '0')}:"
//       "${minutes.toString().padLeft(2, '0')}:"
//       "${secs.toString().padLeft(2, '0')}";
// }

// /// Background service setup
// Future<void> initializeService() async {
//   final service = FlutterBackgroundService();

//   await service.configure(
//     androidConfiguration: AndroidConfiguration(
//       onStart: onStart,
//       isForegroundMode: true,
//       autoStart: false,
//     ),
//     iosConfiguration: IosConfiguration(),
//   );
// }

// @pragma('vm:entry-point')
// void onStart(ServiceInstance service) async {
//   DartPluginRegistrant.ensureInitialized();
//   final prefs = await SharedPreferences.getInstance();

//   if (service is AndroidServiceInstance) {
//     service.setAsForegroundService();
//   }

//   String zoneStatus = "Unknown";

//   /// Foreground notification updater
//   Timer.periodic(Duration(seconds: 1), (_) async {
//     int ms = prefs.getInt('previousMilliseconds') ?? 0;
//     String timeFormatted = formatTime(ms);

//     bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
//     if (serviceEnabled) {
//       try {
//         Position pos = await Geolocator.getCurrentPosition();
//         double distance = Geolocator.distanceBetween(
//           pos.latitude,
//           pos.longitude,
//           collegeLatitude,
//           collegeLongitude,
//         );
//         zoneStatus = distance <= allowedRadius ? "In Zone" : "Out of Zone";
//       } catch (_) {
//         zoneStatus = "Location Error";
//       }
//     } else {
//       zoneStatus = "Location Off";
//     }

//     if (service is AndroidServiceInstance) {
//       service.setForegroundNotificationInfo(
//         title: "Attendance Tracking",
//         content: "$timeFormatted • $zoneStatus",
//       );
//     }
//   });

//   _startModule2(); 
// }

import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_background_service_android/flutter_background_service_android.dart';
import 'app_drawer.dart'; // 👈 import the drawer widget

/// College coordinates
const double collegeLatitude = 13.031482;
const double collegeLongitude = 80.203557;
const double allowedRadius = 200; // meters

/// Timers
Timer? module2Timer; // Location check every minute
Timer? secondaryTimer; // Stopwatch timer

class HomeScreen extends StatefulWidget {
  final String username;
  HomeScreen(this.username);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String stopwatchDisplay = "00:00:00";

  @override
  void initState() {
    super.initState();
    _loadStopwatch();
    initializeService(); // Start background service
  }

  Future<void> _loadStopwatch() async {
    final prefs = await SharedPreferences.getInstance();
    int ms = prefs.getInt('previousMilliseconds') ?? 0;

    if (!mounted) return;

    setState(() {
      stopwatchDisplay = formatTime(ms);
    });

    DateTime now = DateTime.now();
    if (now.hour >= 9 && now.hour < 13) {
      Future.delayed(const Duration(seconds: 1), () {
        _loadStopwatch();
      });
    }
  }

  void onCheckInButtonPressed(BuildContext context) async {
    bool granted = await requestLocationPermissionAndStopIfDenied();
    if (!granted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Location permission is required")),
      );
      return;
    }

    final now = DateTime.now();
    if (now.hour >= 9 && now.hour < 13) {
      final service = FlutterBackgroundService();
      service.startService();
      _startModule2(context, _loadStopwatch);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Allowed only between 9:00 AM and 1:00 PM")),
      );
    }
  }

  Future<void> logout(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.pushReplacementNamed(context, "/login");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: Text("Home")),
      drawer: AppDrawer(),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Welcome, ${widget.username} 👋",
                style: TextStyle(fontSize: 22)),
            SizedBox(height: 20),
            Text("Stopwatch: $stopwatchDisplay",
                style: TextStyle(fontSize: 22)),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => onCheckInButtonPressed(context),
              child: Text("Check In"),
            ),
          ],
        ),
      ),
    );
  }

  // Widget _drawerItem(String title, IconData icon, BuildContext context, String routeName) {
  //   return ListTile(
  //     leading: Icon(icon),
  //     title: Text(title),
  //     selected: ModalRoute.of(context)?.settings.name == "/$routeName",
  //     selectedTileColor: Colors.blue.shade100,
  //     onTap: () {
  //       Navigator.pop(context); // close drawer
  //       if (ModalRoute.of(context)?.settings.name != "/$routeName") {
  //         Navigator.pushReplacementNamed(context, "/$routeName", arguments: {"username": widget.username});
  //       }
  //     },
  //   );
  // }
}

/// Request location permission + stop Module 3 if denied
Future<bool> requestLocationPermissionAndStopIfDenied() async {
  LocationPermission permission = await Geolocator.checkPermission();

  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }

  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    _stopModule3();
    return false;
  }

  return true;
}

/// Module 2: Location check every minute
Future<void> _startModule2(
    [BuildContext? context, Future<void> Function()? _loadStopwatch]) async {
  if (module2Timer != null && module2Timer!.isActive) {
    if (context != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("your stopwatch already running")),
      );
    }
    print("📍 Module 2 already running");
    return;
  }

  print("✅ Starting Module 2 (Location Check)");

  module2Timer = Timer.periodic(Duration(minutes: 1), (_) async {
    bool granted = await requestLocationPermissionAndStopIfDenied();
    if (!granted) return;

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (context != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("your stop watch was stoped due loction is off ")),
        );
      }
      print("location is off");
      _stopModule3();
      return;
    }

    try {
      Position pos = await Geolocator.getCurrentPosition();
      double distance = Geolocator.distanceBetween(
        pos.latitude,
        pos.longitude,
        collegeLatitude,
        collegeLongitude,
      );

      final now = DateTime.now();
      if (now.hour >= 13) {
        print("⏹ Stopping Module 2 (time > 1PM)");
        module2Timer?.cancel();
        _stopModule3();
        return;
      }

      if (distance <= allowedRadius && now.hour < 13) {
        if (context != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("your stopwatch is started")),
          );
        }
        print("module_3 was started");
        final prefs = await SharedPreferences.getInstance();
        final storedMillis = prefs.getInt('date');
        if (storedMillis != null) {
          final storedDate = DateTime.fromMillisecondsSinceEpoch(storedMillis);

          final today = DateTime.now();

          final todayDate = DateTime(today.year, today.month, today.day);

          if (storedDate.isAtSameMomentAs(todayDate)) {
            print("Today ✅");
          } else {
            await prefs.setInt('previousMilliseconds', 0);
          }
        }

        _startModule3(_loadStopwatch);
      } else {
        print("module_3 was stoped");
        _stopModule3();
      }
    } catch (e) {
      print("⚠️ Location error: $e");
    }
  });

  // Run immediately
  module2Timer!.tick;
}

/// Module 3: Stopwatch
void _startModule3(Future<void> Function()? _loadStopwatch) async {
  if (secondaryTimer != null && secondaryTimer!.isActive) {
    print("⏱ Stopwatch already running");
    return;
  }

  final prefs = await SharedPreferences.getInstance();
  int prevMs = prefs.getInt('previousMilliseconds') ?? 0;

  print("▶ Starting Stopwatch");

  secondaryTimer = Timer.periodic(Duration(seconds: 1), (timer) async {
    prevMs += 1000;
    final now = DateTime.now();
    final storedDateTime = DateTime(now.year, now.month, now.day);
    await prefs.setInt('date', storedDateTime.millisecondsSinceEpoch);
    await prefs.setInt('previousMilliseconds', prevMs);
    print("Stopwatch: ${formatTime(prevMs)}");
    if (_loadStopwatch != null) {
      //_loadStopwatch();
      print("_loadstop");
    }
  });
}

/// Stop stopwatch
void _stopModule3() {
  if (secondaryTimer != null && secondaryTimer!.isActive) {
    secondaryTimer!.cancel();
    secondaryTimer = null;
    print("⏹ Stopwatch stopped");
  }
}

/// Format milliseconds to HH:mm:ss
String formatTime(int ms) {
  int seconds = ms ~/ 1000;
  int hours = seconds ~/ 3600;
  int minutes = (seconds % 3600) ~/ 60;
  int secs = seconds % 60;
  return "${hours.toString().padLeft(2, '0')}:"
      "${minutes.toString().padLeft(2, '0')}:"
      "${secs.toString().padLeft(2, '0')}";
}

/// Background service setup
Future<void> initializeService() async {
  final service = FlutterBackgroundService();

  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStart,
      isForegroundMode: true,
      autoStart: false,
    ),
    iosConfiguration: IosConfiguration(),
  );
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  if (service is AndroidServiceInstance) {
    service.setAsForegroundService();
  }

  String zoneStatus = "Unknown";

  /// Foreground notification updater
  Timer? notificationTimer;
  notificationTimer = Timer.periodic(Duration(seconds: 1), (_) async {
    int ms = prefs.getInt('previousMilliseconds') ?? 0;
    String timeFormatted = formatTime(ms);

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (serviceEnabled) {
      try {
        Position pos = await Geolocator.getCurrentPosition();
        double distance = Geolocator.distanceBetween(
          pos.latitude,
          pos.longitude,
          collegeLatitude,
          collegeLongitude,
        );
        zoneStatus = distance <= allowedRadius ? "In Zone" : "Out of Zone";
      } catch (_) {
        zoneStatus = "Location Error";
      }
    } else {
      zoneStatus = "Location Off";
    }

    if (service is AndroidServiceInstance) {
      service.setForegroundNotificationInfo(
        title: "Attendance Tracking",
        content: "$timeFormatted • $zoneStatus",
      );
    }
    DateTime now = DateTime.now();
    if (now.hour < 13){
     notificationTimer?.cancel();
    }
  });

  _startModule2();
}