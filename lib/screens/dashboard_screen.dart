import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:schedule_resolver/screens/task_input_screen.dart';
import '../providers/schedule_provider.dart';
import '../services/ai_schedule_service.dart';
import '../models/task_model.dart';
import 'recommendation_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheduleProvider = Provider.of<ScheduleProvider>(context);
    final aiService = Provider.of<AiScheduleService>(context);
    
    final sortedTasks = List<TaskModel>.from(scheduleProvider.tasks);
    sortedTasks.sort((a, b) {
      if (a.startTime.hour != b.startTime.hour) {
        return a.startTime.hour.compareTo(b.startTime.hour);
      }
      return a.startTime.minute.compareTo(b.startTime.minute);
    });

    return Scaffold(
      appBar: AppBar(
          title: const Text('Schedule Resolver'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (aiService.errorMessage != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Text(
                  aiService.errorMessage!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
            
            if (aiService.currentAnalysis != null)
              Card(
                color: Colors.green[100],
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text('Recommendation Ready!!', style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () => Navigator.push(
                          context, 
                          MaterialPageRoute(builder: (_) => const RecommendationScreen())
                        ),
                        child: const Text('View Recommendation')
                      )
                    ],
                  ),
                ),
              ),

            Expanded(
              child: sortedTasks.isEmpty
                  ? const Center(child: Text('No tasks available'))
                  : ListView.builder(
                itemCount: sortedTasks.length,
                itemBuilder: (context, index) {
                  final task = sortedTasks[index];
                  final hour = task.startTime.hour.toString().padLeft(2, '0');
                  final minute = task.startTime.minute.toString().padLeft(2, '0');
                  
                  return Card(
                    child: ListTile(
                      title: Text(task.title),
                      subtitle: Text('${task.category} - $hour:$minute'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => scheduleProvider.removeTask(task.id)
                      ),
                    ),
                  );
                },
              ),
            ),

            if (sortedTasks.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Center(
                  child: ElevatedButton(
                    onPressed: aiService.isLoading ? null : () => aiService.analyzeSchedule(scheduleProvider.tasks),
                    child: aiService.isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Resolve with AI'),
                  ),
                ),
              ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const TaskInputScreen())),
        child: const Icon(Icons.add),
      ),
    );
  }
}