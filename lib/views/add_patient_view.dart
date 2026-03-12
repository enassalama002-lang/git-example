import 'package:flutter/material.dart';
import '../models/patient_model.dart'; // تأكدي إن الملف موجود ومساره صحيح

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

  @override
  void dispose() {
    // مهم جدًا تفريغ الـ Controllers لتجنب memory leak
    nameController.dispose();
    ageController.dispose();
    heartRateController.dispose();
    bpController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _savePatient() {
    if (_formKey.currentState!.validate()) {
      // التأكد من تحويل النصوص لأرقام بشكل آمن
      final age = int.tryParse(ageController.text);
      final heartRate = int.tryParse(heartRateController.text);

      if (age == null || heartRate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("Age and Heart Rate must be valid numbers"),
              backgroundColor: Colors.red),
        );
        return;
      }

      // التأكد إن demoPatients موجود ومهيأ
      final newPatient = Patient(
        name: nameController.text,
        id: "P00${demoPatients.length + 1}",
        email: emailController.text,
        password: passwordController.text,
        age: age,
        heartRate: heartRate,
        bloodPressure: bpController.text,
        emgStatus: "Normal",
      );

      demoPatients.add(newPatient); // إضافة المريض للقائمة

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Patient added successfully!"),
            backgroundColor: Colors.green),
      );

      Navigator.pop(context, true); // العودة للشاشة السابقة
    }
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
                _buildTextField(nameController, "Full Name"),
                const SizedBox(height: 15),
                _buildTextField(ageController, "Age", isNumber: true),
                const SizedBox(height: 15),
                _buildTextField(heartRateController, "Heart Rate (bpm)",
                    isNumber: true),
                const SizedBox(height: 15),
                _buildTextField(bpController, "Blood Pressure (e.g. 120/80)"),
                const SizedBox(height: 15),
                _buildTextField(emailController, "Patient Email"),
                const SizedBox(height: 15),
                _buildTextField(passwordController, "Patient Password",
                    isPassword: true),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _savePatient,
                    child: const Text("Save Patient",
                        style: TextStyle(fontSize: 18)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // دالة لتقليل التكرار في TextFormField
  Widget _buildTextField(TextEditingController controller, String label,
      {bool isNumber = false, bool isPassword = false}) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      obscureText: isPassword,
      validator: (value) =>
          (value == null || value.isEmpty) ? "Please enter $label" : null,
    );
  }
}
