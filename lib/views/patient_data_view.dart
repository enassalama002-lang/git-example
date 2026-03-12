// PatientDataView shows patient data + Dashboard button
import 'package:flutter/material.dart';
import '../models/patient_model.dart';
import 'emg_dashboard_view.dart';

class PatientDataView extends StatelessWidget {
  final Patient patient;
  const PatientDataView({super.key, required this.patient});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(patient.name),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow(context, "Patient Name", patient.name),
            _buildInfoRow(context, "Age", "${patient.age}"),
            _buildInfoRow(context, "Heart Rate", "${patient.heartRate} bpm"),
            _buildInfoRow(context, "Blood Pressure", patient.bloodPressure),
            _buildInfoRow(context, "EMG Status", patient.emgStatus),
            const SizedBox(height: 30),
            Center(
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EmgDashboardView(patient: patient),
                      ),
                    );
                  },
                  child: const Text("Open EMG Dashboard"),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(context).textTheme.bodySmall?.color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(),
        ],
      ),
    );
  }
}
