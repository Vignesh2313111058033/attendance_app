// import 'package:flutter/material.dart';
// import 'app_drawer.dart'; 

// class ProfilePage extends StatelessWidget {
//   final String username;
//   ProfilePage({required this.username});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(centerTitle: true, title: Text("Profile")),
//       drawer: AppDrawer(username: username),
//       body: Center(
//         child: Text("Profile Page for $username",
//             style: TextStyle(fontSize: 22)),
//       ),
//     );
//   }
// }
// import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'app_drawer.dart';

class ProfileViewPage extends StatefulWidget {
  const ProfileViewPage({Key? key}) : super(key: key);

  @override
  State<ProfileViewPage> createState() => _ProfileViewPageState();
}

class _ProfileViewPageState extends State<ProfileViewPage> {
  Map<String, dynamic>? profileData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("auth_token");

    if (token == null) {
      setState(() {
        isLoading = false;
      });
      return;
    }

    final response = await http.post(
      Uri.parse("http://127.0.0.1:8000/api/profile_view_api/"), // 🔗 API URL
      headers: {
        "Authorization": "Token $token",
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data["status"] == true) {
        setState(() {
          profileData = data["profile"];
          isLoading = false;
        });
      }
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Profile"),
        backgroundColor: Colors.blue,
      ),
      drawer: AppDrawer(),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : profileData == null
              ? const Center(child: Text("No profile data found"))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Profile Image
                      CircleAvatar(
                        radius: 50,
                        backgroundImage: profileData!["profile_image"] != null
                            ? NetworkImage(profileData!["profile_image"])
                            : const AssetImage("assets/default_avatar.png")
                                as ImageProvider,
                      ),
                      const SizedBox(height: 20),

                      // Username
                      Text(
                        profileData!["username"] ?? "",
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(profileData!["email"] ?? ""),
                      const Divider(height: 30),

                      // Other details
                      profileItem("First Name", profileData!["first_name"]),
                      profileItem("Last Name", profileData!["last_name"]),
                      profileItem("Register Number",
                          profileData!["register_number"].toString()),
                      profileItem("Class", profileData!["student_class"]),
                      profileItem("Year of Joining",
                          profileData!["joining_year"].toString()),
                      profileItem("Department", profileData!["department"]),
                      profileItem("User Type", profileData!["user_type"]),
                    ],
                  ),
                ),
    );
  }

  Widget profileItem(String title, String? value) {
    return ListTile(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(value ?? "-"),
    );
  }
}
