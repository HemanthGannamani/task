import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:task_management_app/providers/habit_provider.dart';
import 'package:animate_do/animate_do.dart';

class HabitScreen extends StatefulWidget {
  const HabitScreen({super.key});

  @override
  State<HabitScreen> createState() => _HabitScreenState();
}

class _HabitScreenState extends State<HabitScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<HabitProvider>(context, listen: false).fetchHabits();
    });
  }

  void _showAddHabitDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Habit'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'e.g. Morning Walk, Read 20 mins'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                Provider.of<HabitProvider>(context, listen: false).createHabit(controller.text, 'Daily');
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final habitProvider = Provider.of<HabitProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text('My Habits', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: habitProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : habitProvider.habits.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(24),
                  itemCount: habitProvider.habits.length,
                  itemBuilder: (context, index) {
                    final habit = habitProvider.habits[index];
                    return FadeInUp(
                      delay: Duration(milliseconds: 100 * index),
                      child: _buildHabitCard(habit),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddHabitDialog,
        backgroundColor: Colors.black,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.auto_awesome, size: 64, color: Colors.blueGrey[200]),
          const SizedBox(height: 16),
          Text('No habits yet', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blueGrey[400])),
          const SizedBox(height: 8),
          const Text('Start building a better version of yourself.'),
        ],
      ),
    );
  }

  Widget _buildHabitCard(dynamic habit) {
    final lastComp = habit['lastCompleted'];
    final isCompletedToday = lastComp != null && 
        DateTime.parse(lastComp).toLocal().toString().split(' ')[0] == DateTime.now().toLocal().toString().split(' ')[0];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isCompletedToday ? Colors.green.withOpacity(0.1) : Colors.blueGrey[50],
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCompletedToday ? Icons.check_circle : Icons.radio_button_unchecked,
              color: isCompletedToday ? Colors.green : Colors.blueGrey[300],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit['name'],
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    decoration: isCompletedToday ? TextDecoration.lineThrough : null,
                    color: isCompletedToday ? Colors.grey : Colors.black,
                  ),
                ),
                Text(
                  'Current Streak: ${habit['streak']} days',
                  style: TextStyle(color: Colors.blueGrey[400], fontSize: 12),
                ),
              ],
            ),
          ),
          if (!isCompletedToday)
            IconButton(
              onPressed: () => Provider.of<HabitProvider>(context, listen: false).completeHabit(habit['id']),
              icon: const Icon(Icons.check, color: Colors.blue),
            ),
        ],
      ),
    );
  }
}
