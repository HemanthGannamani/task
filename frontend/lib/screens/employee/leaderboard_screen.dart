import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_management_app/providers/voice_provider.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final voice = Provider.of<VoiceProvider>(context, listen: false);
      voice.registerOverrides({
        'winner': () => voice.speak("The current leader is Priya with 1320 points."),
        'first': () => voice.speak("Priya is in the first position."),
        'rank': () => voice.speak("You are currently at rank 5."),
        'leaderboard': () => voice.speak("Showing the top performers for this month."),
      });
    });
  }

  @override
  void dispose() {
    Provider.of<VoiceProvider>(context, listen: false).clearOverrides();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: AppBar(
        title: const Text('Top Performers', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF075E54),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildPodium(),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 12),
              itemCount: 10,
              itemBuilder: (context, index) {
                // Mock data for the rest of the list
                return _buildRankItem(index + 4, 'Employee ${index + 4}', '${1000 - (index * 50)} pts');
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPodium() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      decoration: const BoxDecoration(
        color: Color(0xFF075E54),
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _buildPodiumItem('2nd', 'Akshay', '1150 pts', 70, Colors.amber[200]!),
          _buildPodiumItem('1st', 'Priya', '1320 pts', 90, Colors.amber),
          _buildPodiumItem('3rd', 'Rahul', '1080 pts', 60, Colors.amber[100]!),
        ],
      ),
    );
  }

  Widget _buildPodiumItem(String rank, String name, String pts, double height, Color color) {
    return Column(
      children: [
        CircleAvatar(radius: height / 2.5, backgroundColor: Colors.white24, child: Text(name[0], style: const TextStyle(color: Colors.white))),
        const SizedBox(height: 8),
        Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
        Text(pts, style: const TextStyle(color: Colors.white70, fontSize: 11)),
        const SizedBox(height: 12),
        Container(
          width: 60,
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
          ),
          child: Center(child: Text(rank, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
        ),
      ],
    );
  }

  Widget _buildRankItem(int rank, String name, String pts) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Text('#$rank', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(width: 16),
          CircleAvatar(radius: 18, backgroundColor: Colors.blue.withValues(alpha: 0.1), child: Text(name[0], style: const TextStyle(fontSize: 12))),
          const SizedBox(width: 12),
          Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
          const Spacer(),
          Text(pts, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
        ],
      ),
    );
  }
}
