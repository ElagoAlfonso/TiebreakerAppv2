import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/task_model.dart';
import '../models/schedule_analysis.dart';

class AiScheduleService extends ChangeNotifier {
  ScheduleAnalysis? _currentAnalysis;
  bool _isLoading = false;
  String? _errorMessage;

  final String _apiKey = 'AIzaSyCS9orK8sOrKKrw8AEE7dwI0z_pMTgqGmk';

  ScheduleAnalysis? get currentAnalysis => _currentAnalysis;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> analyzeSchedule(List<TaskModel> tasks) async {
    if (_apiKey.isEmpty || tasks.isEmpty) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: _apiKey,
      );
      
      final taskJson = jsonEncode(tasks.map((t) => t.toJson()).toList());
      
      final prompt = '''
    You are an Expert Student scheduling assistant. The user has provided the following tasks in JSON:
    $taskJson
    
    Analyze these tasks for overlaps, urgency, and importance.
    
    Provide exactly these 7 sections using markdown headers:
    ### 1. Detected Conflicts
    ### 2. Ranked Tasks
    ### 3. Recommended Schedule
    ### 4. Explanation
    ### 5. Pros & Cons
    Provide a structured list of pros and cons for the current schedule.
    ### 6. Comparison Table
    Provide a markdown table comparing the tasks based on category, effort, and importance.
    ### 7. SWOT Analysis
    Provide a SWOT analysis (Strengths, Weaknesses, Opportunities, Threats) for the student's daily plan.
    
    Keep the output concise and formatted as markdown.
    ''';

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);
      
      if (response.text == null || response.text!.isEmpty) {
        throw Exception("AI returned an empty response.");
      }

      _currentAnalysis = _parseResponse(response.text!);
    } catch (e) {
      _errorMessage = 'Error: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  ScheduleAnalysis _parseResponse(String fullText) {
    String conflicts = "None detected.";
    String rankedTasks = "No tasks to rank.";
    String recommendedSchedule = "Not generated.";
    String explanation = "No explanation.";
    String prosAndCons = "No pros & cons provided.";
    String comparisonTable = "No comparison table provided.";
    String swotAnalysis = "No SWOT analysis provided.";

    final sections = fullText.split('###');

    for (var section in sections) {
      final trimmed = section.trim();
      final lower = trimmed.toLowerCase();

      if (lower.contains('detected conflicts')) {
        conflicts = _cleanSection(trimmed, 'Detected Conflicts');
      } else if (lower.contains('ranked tasks')) {
        rankedTasks = _cleanSection(trimmed, 'Ranked Tasks');
      } else if (lower.contains('recommended schedule')) {
        recommendedSchedule = _cleanSection(trimmed, 'Recommended Schedule');
      } else if (lower.contains('explanation')) {
        explanation = _cleanSection(trimmed, 'Explanation');
      } else if (lower.contains('pros & cons')) {
        prosAndCons = _cleanSection(trimmed, 'Pros & Cons');
      } else if (lower.contains('comparison table')) {
        comparisonTable = _cleanSection(trimmed, 'Comparison Table');
      } else if (lower.contains('swot analysis')) {
        swotAnalysis = _cleanSection(trimmed, 'SWOT Analysis');
      }
    }

    return ScheduleAnalysis(
      conflicts: conflicts,
      rankedTask: rankedTasks,
      recommendedSchedule: recommendedSchedule,
      explanation: explanation,
      prosAndCons: prosAndCons,
      comparisonTable: comparisonTable,
      swotAnalysis: swotAnalysis,
    );
  }

  String _cleanSection(String text, String headerTitle) {
    return text
        .replaceFirst(RegExp('.*?$headerTitle:?', caseSensitive: false), '')
        .trim();
  }
}
