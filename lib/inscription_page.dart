import 'package:flutter/material.dart';
import 'DatabaseHelper.dart';
import 'home_page.dart';

class InscriptionPage extends StatelessWidget {
  const InscriptionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.deepPurple[200]!,
      appBar: AppBar(
        title: const Text('Créer un compte'),
        backgroundColor: Colors.deepPurple[100]!,
      ),
      body: const InscriptionForm(),
    );
  }
}

class InscriptionForm extends StatefulWidget {
  const InscriptionForm({super.key});

  @override
  _InscriptionFormState createState() => _InscriptionFormState();
}

class _InscriptionFormState extends State<InscriptionForm> with WidgetsBindingObserver {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  FocusNode _emailFocusNode = FocusNode();
  String? _nom;
  String? _prenom;
  String? _email;
  String? _password;
  DateTime? _dateNaissance;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _emailFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus(); // Dismiss keyboard on background tap
      },
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView( // Allow scrolling with keyboard up
            child: Column(
              children: [
                _buildTextField(
                  label: 'Nom',
                  onSaved: (value) => _nom = value,
                  validator: _validateNonEmpty,
                ),
                _buildTextField(
                  label: 'Prénom',
                  onSaved: (value) => _prenom = value,
                  validator: _validateNonEmpty,
                ),
                _buildDatePicker(),
                _buildTextField(
                  label: 'Email',
                  onSaved: (value) => _email = value,
                  validator: _validateEmail,
                  focusNode: _emailFocusNode, // Connect focus node
                ),
                _buildPasswordField(label: 'Mot de passe', onSaved: (value) => _password = value),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _onSubmit,
                  child: const Text("S'inscrire"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required FormFieldSetter<String> onSaved,
    required FormFieldValidator<String> validator,
    FocusNode? focusNode,
  }) {
    return TextFormField(
      decoration: InputDecoration(labelText: label),
      onSaved: onSaved,
      validator: validator,
      focusNode: focusNode, // Use the focus node for email field
    );
  }

  Widget _buildPasswordField({
    required String label,
    required FormFieldSetter<String> onSaved,
  }) {
    return TextFormField(
      decoration: InputDecoration(labelText: label),
      obscureText: true,
      onSaved: onSaved,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Veuillez entrer un mot de passe';
        }
        if (value.length < 6) {
          return 'Le mot de passe doit contenir au moins 6 caractères';
        }
        return null; // Validation successful
      },
    );
  }

  Widget _buildDatePicker() {
    return GestureDetector(
      onTap: () async {
        DateTime? pickedDate = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(1900),
          lastDate: DateTime.now(),
        );
        if (pickedDate != null) {
          setState(() {
            _dateNaissance = pickedDate; // Store picked date
          });
        }
      },
      child: AbsorbPointer(
        child: TextFormField(
          decoration: InputDecoration(
            labelText: 'Date de naissance',
            hintText: _dateNaissance != null
                ? "${_dateNaissance?.day}/${_dateNaissance?.month}/${_dateNaissance?.year}"
                : 'Choisir une date',
          ),
          validator: (value) {
            if (_dateNaissance == null) {
              return 'Veuillez choisir une date de naissance';
            }
            return null; // Validation successful
          },
        ),
      ),
    );
  }

  String? _validateNonEmpty(String? value) {
    if (value == null || value.isEmpty) {
      return 'Ce champ est obligatoire';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer votre e-mail';
    }
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
      return 'Veuillez entrer un e-mail valide';
    }
    return null;
  }

  void _onSubmit() async {
    if (_formKey.currentState?.validate() ?? false) {
      _formKey.currentState!.save();

      // Prepare the user data map
      Map<String, dynamic> userData = {
        'nom': _nom,
        'prenom': _prenom,
        'email': _email,
        'date_naissance': _dateNaissance?.toIso8601String(),
        'mot_de_passe': _password,
      };

      // Attempt to insert user into the database
      try {
        final dbHelper = DatabaseHelper(); // Create an instance
        await dbHelper.insertUser(userData);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Inscription validée !')),
        );

        // Navigate to Home Page
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomePage()),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur lors de l\'inscription')),
        );
      }
    } else {
      // Dismiss the keyboard if the form is invalid
      FocusScope.of(context).unfocus();
    }
  }
}
