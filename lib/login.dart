// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
// import 'home.dart'; // Import the merged HomeScreen with attendance logic

// class LoginScreen extends StatefulWidget {
//   @override
//   _LoginScreenState createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   final TextEditingController usernameController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();
//   bool isLoading = false;

//   Future<void> login() async {
//     String username = usernameController.text.trim();
//     String password = passwordController.text.trim();

//     if (username.isEmpty || password.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Please enter both username and password")),
//       );
//       return;
//     }

//     setState(() {
//       isLoading = true;
//     });

//     try {
//       // 🔹 Replace with your Django backend API endpoint
//       var url = Uri.parse("http://127.0.0.1:8000/api/login/");

//       var response = await http.post(
//         url,
//         headers: {"Content-Type": "application/json"},
//         body: jsonEncode({
//           "username": username,
//           "password": password,
//         }),
//       );

//       if (response.statusCode == 200) {
//         var data = jsonDecode(response.body);

//         if (data["success"] == true) {
//           // ✅ Save username in local storage
//           SharedPreferences prefs = await SharedPreferences.getInstance();
//           await prefs.setString("username", username);
//           await prefs.setInt("user_id", data["user_id"]);

//           // ✅ Navigate to merged HomeScreen with attendance logic
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(
//               builder: (context) => HomeScreen(username),
//             ),
//           );
//         } else {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text(data["message"] ?? "Invalid credentials")),
//           );
//         }
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text("Server error: ${response.statusCode}")),
//         );
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Error: $e")),
//       );
//     }

//     setState(() {
//       isLoading = false;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Login")),
//       body: Padding(
//         padding: EdgeInsets.all(16.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             TextField(
//               controller: usernameController,
//               decoration: InputDecoration(labelText: "Username"),
//             ),
//             TextField(
//               controller: passwordController,
//               decoration: InputDecoration(labelText: "Password"),
//               obscureText: true,
//             ),
//             SizedBox(height: 20),
//             isLoading
//                 ? CircularProgressIndicator()
//                 : ElevatedButton(
//                     onPressed: login,
//                     child: Text("Login"),
//                   ),
//           ],
//         ),
//       ),
//     );
//   }
// }


// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:shared_preferences/shared_preferences.dart';

// class TeacherLoginPage extends StatefulWidget {
//   @override
//   _TeacherLoginPageState createState() => _TeacherLoginPageState();
// }

// class _TeacherLoginPageState extends State<TeacherLoginPage> {
//   final _usernameController = TextEditingController();
//   final _passwordController = TextEditingController();
//   String? errorMessage;

//   Future<void> loginTeacher() async {
//     final response = await http.post(
//       Uri.parse("http://127.0.0.1:8000/api/teacher/login/"),
//       body: {
//         "username": _usernameController.text,
//         "password": _passwordController.text,
//       },
//     );

//     if (response.statusCode == 200) {
//       final data = json.decode(response.body);
//       if (data["success"]) {
//         // Store token in SharedPreferences
//         final prefs = await SharedPreferences.getInstance();
//         await prefs.setString("auth_token", data["token"]);
//         await prefs.setString("username", data["username"]);
//         print("🔑 Sending token: ${data["token"]}");

//         // Navigate to dashboard
//         Navigator.pushReplacementNamed(context, '/dashboard');
//       } else {
//         setState(() {
//           errorMessage = data["message"];
//         });
//       }
//     } else {
//       setState(() {
//         errorMessage = "Invalid credentials!";
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Teacher Login")),
//       body: Padding(
//         padding: EdgeInsets.all(20),
//         child: Column(
//           children: [
//             if (errorMessage != null)
//               Text(errorMessage!, style: TextStyle(color: Colors.red)),
//             SizedBox(height: 10),
//             TextField(
//               controller: _usernameController,
//               decoration: InputDecoration(labelText: "Username"),
//             ),
//             SizedBox(height: 15),
//             TextField(
//               controller: _passwordController,
//               obscureText: true,
//               decoration: InputDecoration(labelText: "Password"),
//             ),
//             SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: loginTeacher,
//               child: Text("Login"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;

// // Import your screens
// import 'teacher_dashboard_page.dart';
// import 'home.dart'; // HomeScreen for students

// class LoginScreen extends StatefulWidget {
//   const LoginScreen({Key? key}) : super(key: key);

//   @override
//   _LoginScreenState createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   final TextEditingController _usernameController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();
//   bool isLoading = false;
//   String? errorMessage;

//   Future<void> login() async {
//     String username = _usernameController.text.trim();
//     String password = _passwordController.text.trim();

//     if (username.isEmpty || password.isEmpty) {
//       setState(() {
//         errorMessage = "Please enter both username and password";
//       });
//       return;
//     }

//     setState(() {
//       isLoading = true;
//       errorMessage = null;
//     });

//     try {
//       var url = Uri.parse("http://127.0.0.1:8000/api/login_1/");

//       var response = await http.post(
//         url,
//         headers: {"Content-Type": "application/json"},
//         body: jsonEncode({"username": username, "password": password}),
//       );

//       if (response.statusCode == 200) {
//         var data = jsonDecode(response.body);

//         if (data["success"] == true) {
//           SharedPreferences prefs = await SharedPreferences.getInstance();
//           await prefs.setString("username", username);

//           if (data["user_type"] == "teacher") {
//             await prefs.setString("auth_token", data["token"]);
//             await prefs.setString("user_type", data["user_type"]);
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(builder: (_) => const TeacherDashboardPage()),
//             );
//           } else if (data["user_type"] == "student") {
//             await prefs.setString("user_type", data["user_type"]);
//             // Navigate to HomeScreen for students
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(builder: (_) => HomeScreen(username)),
//             );
//           }
//         } else {
//           setState(() {
//             errorMessage = data["message"] ?? "Invalid credentials";
//           });
//         }
//       } else {
//         setState(() {
//           errorMessage = "Server error: ${response.statusCode}";
//         });
//       }
//     } catch (e) {
//       setState(() {
//         errorMessage = "Error: $e";
//       });
//     }

//     setState(() {
//       isLoading = false;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Login")),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             if (errorMessage != null)
//               Padding(
//                 padding: const EdgeInsets.only(bottom: 10),
//                 child: Text(
//                   errorMessage!,
//                   style: const TextStyle(color: Colors.red),
//                 ),
//               ),
//             TextField(
//               controller: _usernameController,
//               decoration: const InputDecoration(labelText: "Username"),
//             ),
//             const SizedBox(height: 10),
//             TextField(
//               controller: _passwordController,
//               decoration: const InputDecoration(labelText: "Password"),
//               obscureText: true,
//             ),
//             const SizedBox(height: 20),
//             isLoading
//                 ? const CircularProgressIndicator()
//                 : ElevatedButton(
//                     onPressed: login,
//                     child: const Text("Login"),
//                   ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

// Import your screens
import 'teacher_dashboard_page.dart';
import 'home.dart'; // HomeScreen for students

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool isLoading = false;
  String? errorMessage;

  Future<void> login() async {
    String username = _usernameController.text.trim();
    String password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      setState(() {
        errorMessage = "Please enter both username and password";
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      var url = Uri.parse("http://127.0.0.1:8000/api/login_1/");

      var response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"username": username, "password": password}),
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);

        if (data["success"] == true) {
          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setString("username", username);

          if (data["user_type"] == "teacher") {
            await prefs.setString("auth_token", data["token"]);
            await prefs.setString("user_type", data["user_type"]);
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const TeacherDashboardPage()),
            );
          } else if (data["user_type"] == "student") {
            await prefs.setString("user_type", data["user_type"]);
            await prefs.setString("auth_token", data["token"]);
            // Navigate to HomeScreen for students
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => HomeScreen(username)),
            );
          }
        } else {
          setState(() {
            errorMessage = data["message"] ?? "Invalid credentials";
          });
        }
      } else {
        setState(() {
          errorMessage = "Server error: ${response.statusCode}";
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = "Error: $e";
      });
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  errorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(labelText: "Username"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(labelText: "Password"),
              obscureText: true,
            ),
            const SizedBox(height: 20),
            isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: login,
                    child: const Text("Login"),
                  ),
          ],
        ),
      ),
    );
  }
}


