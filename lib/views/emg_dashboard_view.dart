import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/patient_model.dart';
import '../viewmodels/patient_viewmodel.dart';
import 'widgets/emg_wave_widget.dart';
import '../constants/app_theme.dart';

class EmgDashboardView extends StatefulWidget {
  final Patient patient;
  const EmgDashboardView({super.key, required this.patient});

  @override
  State<EmgDashboardView> createState() => _EmgDashboardViewState();
}

class _EmgDashboardViewState extends State<EmgDashboardView> {
  double muscleLevel = 20;
  String muscleStatus = "Normal";
  Color statusColor = Colors.green;
  late Timer timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<PatientViewModel>().selectPatient(widget.patient);
      }
    });

    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          muscleLevel = 10 + (DateTime.now().millisecondsSinceEpoch % 31).toDouble();
          updateMuscleStatus();
        });
      }
    });
  }

  void updateMuscleStatus() {
    if (muscleLevel > 30) {
      muscleStatus = "Improving";
      statusColor = Colors.green;
    } else if (muscleLevel > 20) {
      muscleStatus = "Normal";
      statusColor = Theme.of(context).colorScheme.primary;
    } else {
      muscleStatus = "Needs Attention";
      statusColor = Colors.orange;
    }
  }

  void showFeedbackDialog() {
    final TextEditingController feedbackController = TextEditingController();
    final _formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Consumer<PatientViewModel>(
          builder: (context, viewModel, child) {
            return AlertDialog(
              title: const Text("Doctor Feedback"),
              content: Form(
                key: _formKey,
                child: TextFormField(
                  controller: feedbackController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: "Write your feedback here...",
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Feedback cannot be empty";
                    }
                    return null;
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: viewModel.isLoading
                      ? null
                      : () async {
                          if (_formKey.currentState!.validate()) {
                            await viewModel.addFeedback(feedbackController.text);
                            if (context.mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Feedback saved successfully!"),
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          }
                        },
                  child: viewModel.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text("Submit"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final patientViewModel = context.watch<PatientViewModel>();
    final feedbackList = patientViewModel.selectedPatient?.feedback ?? widget.patient.feedback;

    double rehabValue = (muscleLevel > 30) ? 0.78 : (muscleLevel > 20) ? 0.16 : 0.06;
    double normalValue = (muscleLevel > 30) ? 0.16 : (muscleLevel > 20) ? 0.78 : 0.06;
    double fatigueValue = (muscleLevel > 30) ? 0.06 : (muscleLevel > 20) ? 0.06 : 0.78;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        title: Text("EMG - ${widget.patient.name}"),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Theme.of(context).textTheme.titleLarge?.color,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              // Back Button
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_ios, size: 16),
                  label: const Text("Back to Patient Details"),
                ),
              ),
              const SizedBox(height: 10),

              // Live EMG Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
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
                        Text(
                          "Live EMG Signal",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Theme.of(context).textTheme.titleLarge?.color,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            muscleStatus,
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 100,
                      child: EmgWaveWidget(muscleLevel: muscleLevel),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Progress Bars
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Recovery Analysis",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    _buildProgressRow(context, "Rehab Progress", rehabValue, Theme.of(context).colorScheme.secondary),
                    const SizedBox(height: 12),
                    _buildProgressRow(context, "Normal Activity", normalValue, Theme.of(context).colorScheme.primary),
                    const SizedBox(height: 12),
                    _buildProgressRow(context, "Muscle Fatigue", fatigueValue, Theme.of(context).colorScheme.error),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Feedback Section
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Feedback History",
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          IconButton(
                            onPressed: showFeedbackDialog,
                            icon: Icon(Icons.add_circle, color: Theme.of(context).colorScheme.primary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: feedbackList.isEmpty
                            ? const Center(child: Text("No feedback recorded yet."))
                            : ListView.builder(
                                itemCount: feedbackList.length,
                                itemBuilder: (context, index) {
                                  final item = feedbackList.reversed.toList()[index];
                                  return Card(
                                    elevation: 0,
                                    color: Theme.of(context).colorScheme.background,
                                    margin: const EdgeInsets.only(bottom: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: ListTile(
                                      leading: CircleAvatar(
                                        backgroundColor: Theme.of(context).colorScheme.primary,
                                        child: const Icon(Icons.notes, color: Colors.white, size: 18),
                                      ),
                                      title: Text(item),
                                      subtitle: Text("Entry #${feedbackList.length - index}"),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressRow(BuildContext context, String label, double value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(fontSize: 14, color: Theme.of(context).textTheme.bodySmall?.color)),
            Text("${(value * 100).toInt()}%", style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 8,
            backgroundColor: color.withOpacity(0.1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
