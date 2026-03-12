import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/patient_model.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/patient_viewmodel.dart';
import 'emg_dashboard_view.dart';
import '../constants/app_theme.dart';

class PatientHomeView extends StatefulWidget {
  final Patient patient;
  const PatientHomeView({super.key, required this.patient});

  @override
  State<PatientHomeView> createState() => _PatientHomeViewState();
}

class _PatientHomeViewState extends State<PatientHomeView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<PatientViewModel>().selectPatient(widget.patient);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final patientViewModel = context.watch<PatientViewModel>();
    final currentPatient = patientViewModel.selectedPatient ?? widget.patient;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        title: const Text("Patient Dashboard"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Theme.of(context).textTheme.titleLarge?.color,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            onPressed: () {
              context.read<AuthViewModel>().logout();
              Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Header
            Text(
              "Welcome back,",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).textTheme.bodySmall?.color),
            ),
            Text(
              currentPatient.name,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 24),
            ),
            const SizedBox(height: 30),

            // Health Status Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Theme.of(context).colorScheme.primary, const Color(0xFF67B26F)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildHealthInfo("Heart Rate", "${currentPatient.heartRate} bpm", Icons.favorite),
                      _buildHealthInfo("Blood Pressure", currentPatient.bloodPressure, Icons.speed),
                    ],
                  ),
                  const Divider(color: Colors.white24, height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildHealthInfo("EMG Status", currentPatient.emgStatus, Icons.bolt),
                      _buildHealthInfo("Age", "${currentPatient.age} years", Icons.person),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Quick Actions
            const Text(
              "Quick Actions",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EmgDashboardView(patient: currentPatient),
                    ),
                  );
                },
                icon: const Icon(Icons.analytics_outlined),
                label: const Text("View Live EMG Dashboard"),
              ),
            ),
            const SizedBox(height: 30),

            // Recent Feedback
            const Text(
              "Recent Doctor Feedback",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 16),
            if (currentPatient.feedback.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Icon(Icons.info_outline, color: Theme.of(context).textTheme.bodySmall?.color, size: 40),
                    const SizedBox(height: 10),
                    Text("No feedback yet. Keep practicing!", style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color)),
                  ],
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: currentPatient.feedback.length > 3 ? 3 : currentPatient.feedback.length,
                itemBuilder: (context, index) {
                  final feedback = currentPatient.feedback.reversed.toList()[index];
                  return Card(
                    elevation: 0,
                    color: Theme.of(context).cardColor,
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Colors.teal,
                        child: Icon(Icons.chat_bubble_outline, color: Colors.white, size: 18),
                      ),
                      title: Text(feedback, style: const TextStyle(fontWeight: FontWeight.w500)),
                      subtitle: const Text("Doctor's Note"),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthInfo(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ],
    );
  }
}
