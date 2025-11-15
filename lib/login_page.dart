import 'package:flutter/material.dart';
import 'DatabaseHelper.dart' as dbHelper;
import 'home_page.dart'; // Import the HomePage
import 'inscription_page.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.deepPurple[200]!,
      appBar: AppBar(
        title: const Text('La Vie sur Podium'),
        backgroundColor: Colors.deepPurple[100]!,
      ),
      body: Stack(
        children: [
          const MyForm(),
          Positioned(
            bottom: 16,
            right: 16,
            child: FloatingActionButton.extended(
              onPressed: () {
                // Navigate to the inscription screen
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const InscriptionPage()),
                );
              },
              label: const Text("Inscription"),
              icon: const Icon(Icons.person_add),
              backgroundColor: Colors.blue[100]!,
            ),
          ),
        ],
      ),
    );
  }
}

class MyForm extends StatefulWidget {
  const MyForm({super.key});

  @override
  _MyFormState createState() => _MyFormState();
}

class _MyFormState extends State<MyForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String? _email;
  String? _password;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Email',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Veuillez entrer votre e-mail';
                }
                return null;
              },
              onSaved: (value) {
                _email = value;
              },
            ),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Mot de passe',
              ),
              obscureText: true, // Use obscureText for password
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Veuillez entrer votre mot de passe';
                }
                return null;
              },
              onSaved: (value) {
                _password = value;
              },
            ),
            const SizedBox(height: 20),
            TextButton(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.fromLTRB(60, 15, 60, 15),
                textStyle: const TextStyle(fontSize: 25),
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(30)),
                ),
                side: BorderSide(color: Colors.deepPurple[100]!, width: 2),
              ),
              onPressed: () async {
                if (_formKey.currentState?.validate() ?? false) {
                  _formKey.currentState?.save();

                  // Check if user exists
                  bool exists = await dbHelper.DatabaseHelper().userExists(_email!, _password!);
                  if (exists) {
                    print('User logged in: $_email');
                    // Successful login, navigate to the home page
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => HomePage()),
                    );
                  } else {
                    _showAlertDialog();
                  }
                } else {
                  print('Form is invalid');
                }
              },
              child: const Text("Valide"),
            ),
          ],
        ),
      ),
    );
  }

  void _showAlertDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Erreur'),
          content: const Text("Vous n'avez pas de compte. Veuillez vous inscrire."),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}
