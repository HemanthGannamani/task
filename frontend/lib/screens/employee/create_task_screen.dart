import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_management_app/providers/task_provider.dart';
import 'package:task_management_app/providers/voice_provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:task_management_app/providers/auth_provider.dart';
import 'package:task_management_app/utils/constants.dart';

class CreateTaskScreen extends StatefulWidget {
  const CreateTaskScreen({super.key});

  @override
  State<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends State<CreateTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _priority = 'Medium';
  String _type = 'Tech';
  bool _isSaving = false;
  bool _isMagicLoading = false;
  final _magicInputController = TextEditingController();

  void _listenToField(TextEditingController controller) {
    final voice = Provider.of<VoiceProvider>(context, listen: false);
    voice.startListening(context).then((_) {
      // Logic in VoiceProvider will handle result via standard command engine 
      // but for "Voice Typing", we can add a specific method in VoiceProvider
    });
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isSaving = true);
    final success = await Provider.of<TaskProvider>(context, listen: false).createTask({
      'title': _titleController.text,
      'description': _descriptionController.text,
      'priority': _priority,
      'type': _type,
      'status': 'Not Started',
    });
    
    if (success) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task created successfully!'), backgroundColor: Colors.green),
        );
      }
    } else {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to create task'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _handleMagicInput() async {
    final prompt = _magicInputController.text.trim();
    if (prompt.isEmpty) return;

    setState(() => _isMagicLoading = true);
    try {
      final token = Provider.of<AuthProvider>(context, listen: false).token;
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/ai/parse-task'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json'
        },
        body: jsonEncode({'prompt': prompt})
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body)['data'];
        if (mounted) {
          setState(() {
            if (data['title'] != null) _titleController.text = data['title'];
            if (data['description'] != null) _descriptionController.text = data['description'];
            if (data['priority'] != null) {
              final p = data['priority'].toString();
              if (['Low', 'Medium', 'High'].contains(p)) _priority = p;
            }
            if (data['type'] != null) {
               final t = data['type'].toString();
               if (['Tech', 'Non-tech'].contains(t)) _type = t;
            }
          });
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Form auto-filled by AI!')));
        }
      } else {
        throw Exception('AI Parsing failed');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('AI Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isMagicLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create New Task'),
        backgroundColor: const Color(0xFF075E54),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- MAGIC INPUT SECTION ---
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [Colors.deepPurple.shade50, Colors.deepPurple.shade100]),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.deepPurple.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.auto_awesome, color: Colors.deepPurple, size: 20),
                        SizedBox(width: 8),
                        Text('Magic AI Input', style: TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _magicInputController,
                      decoration: InputDecoration(
                        hintText: 'e.g., "Tell Rahul to fix the navbar by Friday high priority"',
                        hintStyle: TextStyle(color: Colors.deepPurple.shade300, fontSize: 13),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.mic, color: Colors.deepPurple),
                          onPressed: () {
                            final voice = Provider.of<VoiceProvider>(context, listen: false);
                            voice.startListeningCustom((text) {
                              setState(() => _magicInputController.text = text);
                            }, context);
                          },
                        ),
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton.icon(
                        onPressed: _isMagicLoading ? null : _handleMagicInput,
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white),
                        icon: _isMagicLoading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Icon(Icons.flash_on, size: 18),
                        label: const Text('Auto-Fill'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              // --- STANDARD FORM ---
              _buildLabel('Task Title'),
              _buildTextField(_titleController, 'e.g., Update Login UI', Icons.title, true),
              const SizedBox(height: 20),
              _buildLabel('Description'),
              _buildTextField(_descriptionController, 'Describe the task...', Icons.description, false, maxLines: 3),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Priority'),
                        DropdownButtonFormField<String>(
                          value: _priority,
                          decoration: _inputDecoration('', Icons.priority_high),
                          items: ['Low', 'Medium', 'High'].map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                          onChanged: (v) => setState(() => _priority = v!),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Type'),
                        DropdownButtonFormField<String>(
                          value: _type,
                          decoration: _inputDecoration('', Icons.category),
                          items: ['Tech', 'Non-tech'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                          onChanged: (v) => setState(() => _type = v!),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
              FadeInUp(
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveTask,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _isSaving 
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('CREATE TASK', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF075E54))),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, bool isTitle, {int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: _inputDecoration(hint, icon).copyWith(
        suffixIcon: IconButton(
          icon: const Icon(Icons.mic, color: Color(0xFF25D366)),
          onPressed: () {
            final voice = Provider.of<VoiceProvider>(context, listen: false);
            voice.startListeningCustom((text) {
              setState(() => controller.text = text);
            }, context);
          },
        ),
      ),
      validator: isTitle ? (v) => v!.isEmpty ? 'Required' : null : null,
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: Colors.grey),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF25D366))),
    );
  }
}
