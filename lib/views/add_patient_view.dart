import 'package:flutter/material.dart';
import '../models/patient_model.dart';

class AddPatientView extends StatefulWidget {
  const AddPatientView({super.key});

  @override
  State<AddPatientView> createState() => _AddPatientViewState();
}

class _AddPatientViewState extends State<AddPatientView> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController heartRateController = TextEditingController();
  final TextEditingController bpController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  void _savePatient() {
    if (_formKey.currentState!.validate()) {
      final newPatient = Patient(
        uid: DateTime.now().millisecondsSinceEpoch.toString(), // uid مؤقت
        id: "P00${demoPatients.length + 1}",
        name: nameController.text,
        email: emailController.text,
        age: int.parse(ageController.text),
        heartRate: int.parse(heartRateController.text),
        bloodPressure: bpController.text,
        emgStatus: "Normal",
        feedback: const [],
      );

      demoPatients.add(newPatient);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Patient added successfully!"),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    ageController.dispose();
    heartRateController.dispose();
    bpController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add New Patient"),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: "Full Name"),
                  validator: (value) => value == null || value.isEmpty
                      ? "Please enter name"
                      : null,
                ),
                const SizedBox(height: 15),
                TextFormField(
                  controller: ageController,
                  decoration: const InputDecoration(labelText: "Age"),
                  keyboardType: TextInputType.number,
                  validator: (value) => value == null || value.isEmpty
                      ? "Please enter age"
                      : null,
                ),
                const SizedBox(height: 15),
                TextFormField(
                  controller: heartRateController,
                  decoration:
                      const InputDecoration(labelText: "Heart Rate (bpm)"),
                  keyboardType: TextInputType.number,
                  validator: (value) => value == null || value.isEmpty
                      ? "Please enter heart rate"
                      : null,
                ),
                const SizedBox(height: 15),
                TextFormField(
                  controller: bpController,
                  decoration: const InputDecoration(
                      labelText: "Blood Pressure (e.g. 120/80)"),
                  validator: (value) => value == null || value.isEmpty
                      ? "Please enter blood pressure"
                      : null,
                ),
                const SizedBox(height: 15),
                TextFormField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: "Patient Email"),
                  validator: (value) => value == null || value.isEmpty
                      ? "Please enter email"
                      : null,
                ),
                const SizedBox(height: 15),
                TextFormField(
                  controller: passwordController,
                  decoration:
                      const InputDecoration(labelText: "Patient Password"),
                  obscureText: true,
                  validator: (value) => value == null || value.isEmpty
                      ? "Please enter password"
                      : null,
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _savePatient,
                    child: const Text(
                      "Save Patient",
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
