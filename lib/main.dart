// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'home.dart';
// import 'login.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   SharedPreferences prefs = await SharedPreferences.getInstance();
//   String? savedUsername = prefs.getString("username");

//   runApp(MyApp(savedUsername));
// }

// class MyApp extends StatelessWidget {
//   final String? savedUsername;
//   MyApp(this.savedUsername);

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,

//       // 👉 First page depends on login state
//       home: savedUsername != null ? HomeScreen(savedUsername!) : LoginScreen(),
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'home.dart';
// import 'login.dart';
// import 'profile.dart';
// import 'attendance_percentage.dart';
// import 'update_attendance.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   SharedPreferences prefs = await SharedPreferences.getInstance();
//   String? savedUsername = prefs.getString("username");

//   runApp(MyApp(savedUsername));
// }


// class MyApp extends StatelessWidget {
//   final String? savedUsername;
//   MyApp(this.savedUsername);

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,

//       // 👉 First page depends on login state
//       home: savedUsername != null ? HomeScreen(savedUsername!) : LoginScreen(),

//       // 👉 Named routes still available for Drawer navigation
//       routes: {
//         "/login": (context) => LoginScreen(),
//         "/profile": (context) {
//           final args = ModalRoute.of(context)!.settings.arguments as Map?;
//           String username = args?["username"] ?? savedUsername ?? "";
//           return ProfilePage(username: username);
//         },
//         "/home": (context) {
//           final args = ModalRoute.of(context)!.settings.arguments as Map?;
//           String username = args?["username"] ?? savedUsername ?? "";
//           return HomeScreen(username);
//           },
//         "/attendance_percentage": (context) {
//           final args = ModalRoute.of(context)!.settings.arguments as Map?;
//           String username = args?["username"] ?? savedUsername ?? "";
//           return AttendancePercentagePage(username: username);
//         },
           
//         "/update_attendance": (context) {
//           final args = ModalRoute.of(context)!.settings.arguments as Map?;
//           String username = args?["username"] ?? savedUsername ?? "";
//           return UpdateAttendancePage(username: username);  
//         } 
//       },
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'login.dart';
// import 'home.dart';
// import 'teacher_dashboard_page.dart';
// import 'profile.dart';
// import 'attendance_percentage.dart';
// import 'update_attendance.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   SharedPreferences prefs = await SharedPreferences.getInstance();
//   String? savedUsername = prefs.getString("username");
//   String? savedUserType =
//       prefs.getString("user_type"); // store user_type for teacher/student

//   runApp(MyApp(savedUsername: savedUsername, savedUserType: savedUserType));
// }

// class MyApp extends StatelessWidget {
//   final String? savedUsername;
//   final String? savedUserType;

//   MyApp({this.savedUsername, this.savedUserType});

//   @override
//   Widget build(BuildContext context) {
//     Widget initialPage;

//     // Decide initial page based on saved login state
//     if (savedUsername != null) {
//       if (savedUserType == "teacher") {
//         initialPage = const TeacherDashboardPage();
//       } else {
//         initialPage = HomeScreen(savedUsername!);
//       }
//     } else {
//       initialPage = const LoginScreen();
//     }

//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: "Attendance App",
//       theme: ThemeData(primarySwatch: Colors.blue),
//       home: initialPage,
//       routes: {
//         "/login": (context) => const LoginScreen(),
//         "/dashboard": (context) => const TeacherDashboardPage(),
//         "/home": (context) {
//           final args = ModalRoute.of(context)!.settings.arguments as Map?;
//           String username = args?["username"] ?? savedUsername ?? "";
//           return HomeScreen(username);
//         },
//         "/profile": (context) {
//           final args = ModalRoute.of(context)!.settings.arguments as Map?;
//           String username = args?["username"] ?? savedUsername ?? "";
//           return ProfilePage(username: username);
//         },
//         "/attendance_percentage": (context) {
//           final args = ModalRoute.of(context)!.settings.arguments as Map?;
//           String username = args?["username"] ?? savedUsername ?? "";
//           return ViewAttendancePage(username); 
//         },
//         "/update_attendance": (context) {
//           final args = ModalRoute.of(context)!.settings.arguments as Map?;
//           String username = args?["username"] ?? savedUsername ?? "";
//           return UpdateAttendancePage(username: username);
//         },
//       },
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login.dart';
import 'home.dart';
import 'teacher_dashboard_page.dart';
import 'profile.dart';
import 'attendance_percentage.dart';
import 'update_attendance.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SharedPreferences prefs = await SharedPreferences.getInstance();
  String? savedUsername = prefs.getString("username");
  String? savedUserType =
      prefs.getString("user_type"); // store user_type for teacher/student

  runApp(MyApp(savedUsername: savedUsername, savedUserType: savedUserType));
}

class MyApp extends StatelessWidget {
  final String? savedUsername;
  final String? savedUserType;

  MyApp({this.savedUsername, this.savedUserType});

  @override
  Widget build(BuildContext context) {
    Widget initialPage;

    // Decide initial page based on saved login state
    if (savedUsername != null) {
      if (savedUserType == "teacher") {
        initialPage = const TeacherDashboardPage();
      } else {
        initialPage = HomeScreen(savedUsername!);
      }
    } else {
      initialPage = const LoginScreen();
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Attendance App",
      theme: ThemeData(primarySwatch: Colors.blue),
      home: initialPage,
      routes: {
        "/login": (context) => const LoginScreen(),
        "/dashboard": (context) => const TeacherDashboardPage(),
        "/home": (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map?;
          String username = args?["username"] ?? savedUsername ?? "";
          return HomeScreen(username);
        },
        "/profile": (context) {
          // final args = ModalRoute.of(context)!.settings.arguments as Map?;
          // String username = args?["username"] ?? savedUsername ?? "";
          return ProfileViewPage();
        },
        "/attendance_percentage": (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map?;
          String username = args?["username"] ?? savedUsername ?? "";
          return ViewAttendancePage(username);
        },
        "/update_attendance": (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map?;
          String username = args?["username"] ?? savedUsername ?? "";
          return UpdateAttendancePage(username: username);
        },
      },
    );
  }
}
