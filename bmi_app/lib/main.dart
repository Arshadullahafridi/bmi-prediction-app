// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
//
// void main() {
//   runApp(BMIApp());
// }
//
// class BMIApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'BMI Prediction',
//       theme: ThemeData(primarySwatch: Colors.blue),
//       home: BMIScreen(),
//     );
//   }
// }
//
// class BMIScreen extends StatefulWidget {
//   @override
//   _BMIScreenState createState() => _BMIScreenState();
// }
//
// class _BMIScreenState extends State<BMIScreen> {
//   final _ageController = TextEditingController();
//   final _heightController = TextEditingController();
//   final _weightController = TextEditingController();
//
//   String result = '';
//
//   Future<void> predictBMI() async {
//     final age = _ageController.text;
//     final height = _heightController.text;
//     final weight = _weightController.text;
//
//     // Flask API URL
//     // final url = Uri.parse('http://127.0.0.1:5000/predict');
//     final url = Uri.parse('http://192.168.1.10:5000/predict');
//
//     try {
//       final response = await http.post(
//         url,
//         headers: {"Content-Type": "application/json"},
//         body: jsonEncode({
//           "age": double.parse(age),
//           "height": double.parse(height),
//           "weight": double.parse(weight),
//         }),
//       );
//
//       final data = jsonDecode(response.body);
//       if (data['predicted_bmi'] != null) {
//         setState(() {
//           result =
//           "Predicted BMI: ${data['predicted_bmi']}\nBMI Class: ${data['bmi_class']}";
//         });
//       } else {
//         setState(() {
//           result = "Error: ${data['error']}";
//         });
//       }
//     } catch (e) {
//       setState(() {
//         result = "Error: ${e.toString()}";
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text('BMI Prediction')),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             TextField(
//               controller: _ageController,
//               decoration: InputDecoration(labelText: 'Age'),
//               keyboardType: TextInputType.number,
//             ),
//             TextField(
//               controller: _heightController,
//               decoration: InputDecoration(labelText: 'Height (meters)'),
//               keyboardType: TextInputType.number,
//             ),
//             TextField(
//               controller: _weightController,
//               decoration: InputDecoration(labelText: 'Weight (kg)'),
//               keyboardType: TextInputType.number,
//             ),
//             SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: predictBMI,
//               child: Text('Predict'),
//             ),
//             SizedBox(height: 20),
//             Text(
//               result,
//               style: TextStyle(fontSize: 18),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BMI App',
      home: LoginScreen(),
    );
  }
}

String baseUrl = "http://192.168.1.10:5000"; // apna IP yahan dalna

// ---------------- LOGIN SCREEN ----------------
class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();

  Future<void> login() async {
    var response = await http.post(
      Uri.parse("$baseUrl/login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "email": email.text,
        "password": password.text,
      }),
    );

    var data = jsonDecode(response.body);

    if (data["message"] == "Login successful") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => PredictScreen()),
      );
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Login failed")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Login")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: email, decoration: InputDecoration(labelText: "Email")),
            TextField(controller: password, decoration: InputDecoration(labelText: "Password")),
            SizedBox(height: 20),
            ElevatedButton(onPressed: login, child: Text("Login")),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => SignupScreen()),
                );
              },
              child: Text("Signup"),
            )
          ],
        ),
      ),
    );
  }
}

// ---------------- SIGNUP SCREEN ----------------
class SignupScreen extends StatefulWidget {
  @override
  _SignupScreenState createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  TextEditingController name = TextEditingController();
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();

  Future<void> signup() async {
    await http.post(
      Uri.parse("$baseUrl/signup"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "name": name.text,
        "email": email.text,
        "password": password.text,
      }),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Signup")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: name, decoration: InputDecoration(labelText: "Name")),
            TextField(controller: email, decoration: InputDecoration(labelText: "Email")),
            TextField(controller: password, decoration: InputDecoration(labelText: "Password")),
            SizedBox(height: 20),
            ElevatedButton(onPressed: signup, child: Text("Signup")),
          ],
        ),
      ),
    );
  }
}

// ---------------- PREDICT SCREEN ----------------
class PredictScreen extends StatefulWidget {
  @override
  _PredictScreenState createState() => _PredictScreenState();
}

class _PredictScreenState extends State<PredictScreen> {
  TextEditingController age = TextEditingController();
  TextEditingController height = TextEditingController();
  TextEditingController weight = TextEditingController();

  String result = "";

  Future<void> predict() async {
    var response = await http.post(
      Uri.parse("$baseUrl/predict"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "age": age.text,
        "height": height.text,
        "weight": weight.text,
      }),
    );

    var data = jsonDecode(response.body);

    setState(() {
      result = "BMI: ${data["predicted_bmi"]} (${data["bmi_class"]})";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("BMI Prediction")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: age, decoration: InputDecoration(labelText: "Age")),
            TextField(controller: height, decoration: InputDecoration(labelText: "Height")),
            TextField(controller: weight, decoration: InputDecoration(labelText: "Weight")),
            SizedBox(height: 20),
            ElevatedButton(onPressed: predict, child: Text("Predict")),
            SizedBox(height: 20),
            Text(result, style: TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}