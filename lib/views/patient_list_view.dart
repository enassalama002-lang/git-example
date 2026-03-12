import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/patient_viewmodel.dart';
import 'emg_dashboard_view.dart';
import '../constants/app_theme.dart';

class PatientListView extends StatelessWidget {
  const PatientListView({super.key});

  @override
  Widget build(BuildContext context) {
    final patientViewModel = context.watch<PatientViewModel>();
    final patients = patientViewModel.patients;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        title: const Text("Patient Directory"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Theme.of(context).textTheme.titleLarge?.color,
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(20),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search patients...",
                prefixIcon: Icon(Icons.search, color: Theme.of(context).textTheme.bodySmall?.color),
                filled: true,
                fillColor: Theme.of(context).cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Patient List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: patients.length,
              itemBuilder: (context, index) {
                final patient = patients[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: CircleAvatar(
                      radius: 25,
                      backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                      child: Text(
                        patient.name.substring(0, 1),
                        style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text(
                      patient.name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text("ID: ${patient.id} • ${patient.age} years"),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.bolt, size: 14, color: _getStatusColor(context, patient.emgStatus)),
                            const SizedBox(width: 4),
                            Text(
                              patient.emgStatus,
                              style: TextStyle(
                                color: _getStatusColor(context, patient.emgStatus),
                                fontWeight: FontWeight.w500,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Theme.of(context).textTheme.bodySmall?.color),
                    onTap: () {
                      patientViewModel.selectPatient(patient);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EmgDashboardView(patient: patient),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(BuildContext context, String status) {
    switch (status.toLowerCase()) {
      case 'normal':
      case 'stable':
        return Colors.green;
      case 'needs attention':
        return Colors.orange;
      default:
        return Theme.of(context).colorScheme.primary;
    }
  }
}
