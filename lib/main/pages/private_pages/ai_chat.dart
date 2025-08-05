import 'dart:convert';

import 'package:do_it_fixed_fixed/services/ai_services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;


class AIAssistantScreen extends StatefulWidget {
  const AIAssistantScreen({super.key});

  @override
  State<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends State<AIAssistantScreen> {
  final TextEditingController _promptController = TextEditingController();
  bool _loading = false;
  String? _error;
  List<String> _tasks = [];
  List<String> _selectedTasks = [];

  // Simulated list of projects
  final List<String> _projects = ['Work Project', 'Personal Goals'];
  String? _selectedProject;
  final String? _apiKey = dotenv.env['OPENAI_API_KEY'];

  Future<void> _fetchTasksFromAI(String prompt) async {
    setState(() {
      _loading = true;
      _error = null;
      _tasks = [];
      _selectedTasks = [];
    });

    try {
      // === Replace this with actual OpenRouter or Gemini ===
      final response = await http.post(
        Uri.parse('https://openrouter.ai/api/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
          'HTTP-Referer': 'https://yourapp.com',
          'X-Title': 'Flutter AI Assistant',
        },
        body: jsonEncode({
          "model": "mistralai/mistral-7b-instruct",
          "messages": [
            {"role": "user", "content": prompt}
          ],
          "temperature": 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final content = jsonDecode(response.body)['choices'][0]['message']['content'];
        final parsedTasks = _parseTasks(content);

        setState(() {
          _tasks = parsedTasks;
        });
      } else {
        throw Exception('Error ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      setState(() {
        _error = 'Failed to fetch tasks: $e';
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  List<String> _parseTasks(String rawText) {
    // Simple bullet/number parsing. Adjust for better formats.
    final lines = rawText
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .map((line) {
          return line.replaceAll(RegExp(r'^[-\d.]*\s*'), '');
        })
        .toList();
    return lines;
  }

  void _importSelectedTasks() {
    if (_selectedProject == null || _selectedTasks.isEmpty) return;

    // Save to local storage or DB (not implemented here)
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            'Imported ${_selectedTasks.length} tasks to $_selectedProject'),
      ),
    );

    setState(() {
      _selectedTasks = [];
      _promptController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Assistant'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _promptController,
              decoration: const InputDecoration(
                labelText: 'Enter prompt (e.g., Plan my week...)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedProject,
                    hint: const Text('Select a project'),
                    items: _projects.map((project) {
                      return DropdownMenuItem(
                        value: project,
                        child: Text(project),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedProject = val),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _loading
                      ? null
                      : () {
                          final prompt = _promptController.text.trim();
                          if (prompt.isNotEmpty) {
                            _fetchTasksFromAI(prompt);
                          }
                        },
                  child: const Text('Generate Tasks'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_loading) const LinearProgressIndicator(),
            if (_error != null)
              Text(
                _error!,
                style: const TextStyle(color: Colors.red),
              ),
            if (_tasks.isNotEmpty)
              Expanded(
                child: ListView.builder(
                  itemCount: _tasks.length,
                  itemBuilder: (_, index) {
                    final task = _tasks[index];
                    final isSelected = _selectedTasks.contains(task);
                    return CheckboxListTile(
                      value: isSelected,
                      title: Text(task),
                      onChanged: (selected) {
                        setState(() {
                          if (selected == true) {
                            _selectedTasks.add(task);
                          } else {
                            _selectedTasks.remove(task);
                          }
                        });
                      },
                    );
                  },
                ),
              ),
            if (_tasks.isNotEmpty)
              ElevatedButton.icon(
                onPressed:
                    _selectedTasks.isNotEmpty && _selectedProject != null
                        ? _importSelectedTasks
                        : null,
                icon: const Icon(Icons.download),
                label: const Text('Import Selected Tasks'),
              )
          ],
        ),
      ),
    );
  }
}
