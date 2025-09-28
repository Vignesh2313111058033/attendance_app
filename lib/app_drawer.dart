// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class AppDrawer extends StatelessWidget {
//   final String username;
//   const AppDrawer({required this.username, Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Drawer(
//       child: ListView(
//         padding: EdgeInsets.zero,
//         children: [
//           DrawerHeader(
//             decoration: BoxDecoration(color: Colors.blue),
//             child: Text(
//               "Welcome, $username 👋",
//               style: TextStyle(color: Colors.white, fontSize: 20),
//             ),
//           ),
//           _drawerItem("Home", Icons.home, context, "home"),
//           _drawerItem("Profile", Icons.person, context, "profile"),
//           _drawerItem("Attendance Percentage", Icons.bar_chart, context, "attendance_percentage"),
//           _drawerItem("Update Attendance", Icons.edit, context, "update_attendance"),
//           ListTile(
//             leading: Icon(Icons.logout),
//             title: Text("Logout"),
//             onTap: () => _logout(context),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _drawerItem(String title, IconData icon, BuildContext context, String routeName) {
//     return ListTile(
//       leading: Icon(icon),
//       title: Text(title),
//       selected: ModalRoute.of(context)?.settings.name == "/$routeName",
//       selectedTileColor: Colors.blue.shade100,
//       onTap: () {
//         Navigator.pop(context); // close drawer
//         if (ModalRoute.of(context)?.settings.name != "/$routeName") {
//           Navigator.pushReplacementNamed(
//             context,
//             "/$routeName",
//             arguments: {"username": username},
//           );
//         }
//       },
//     );
//   }

//   Future<void> _logout(BuildContext context) async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     await prefs.clear();
//     Navigator.pushReplacementNamed(context, "/login");
//   }
// }

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({Key? key}) : super(key: key);

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  String? username;

  @override
  void initState() {
    super.initState();
    _loadUsername();
  }

  Future<void> _loadUsername() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      username = prefs.getString("username") ?? "Guest";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Colors.blue),
            child: Text(
              "Welcome, ${username ?? '...'} 👋",
              style: const TextStyle(color: Colors.white, fontSize: 20),
            ),
          ),
          _drawerItem("Home", Icons.home, context, "home"),
          _drawerItem("Profile", Icons.person, context, "profile"),
          _drawerItem("Attendance Percentage", Icons.bar_chart, context,
              "attendance_percentage"),
          _drawerItem(
              "Update Attendance", Icons.edit, context, "update_attendance"),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text("Logout"),
            onTap: () => _logout(context),
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(
      String title, IconData icon, BuildContext context, String routeName) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      selected: ModalRoute.of(context)?.settings.name == "/$routeName",
      selectedTileColor: Colors.blue.shade100,
      onTap: () {
        Navigator.pop(context); // close drawer
        if (ModalRoute.of(context)?.settings.name != "/$routeName") {
          Navigator.pushReplacementNamed(
            context,
            "/$routeName",
            arguments: {"username": username},
          );
        }
      },
    );
  }

  Future<void> _logout(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.pushReplacementNamed(context, "/login");
  }
}
