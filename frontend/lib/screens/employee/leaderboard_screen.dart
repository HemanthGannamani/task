import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_management_app/providers/voice_provider.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:task_management_app/providers/auth_provider.dart';
import 'package:task_management_app/providers/engagement_provider.dart';
import 'package:task_management_app/utils/constants.dart';
import 'package:task_management_app/providers/presence_provider.dart';
import 'package:animate_do/animate_do.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  List<Map<String, dynamic>> _leaderboard = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchLeaderboard();
      final voice = Provider.of<VoiceProvider>(context, listen: false);
      voice.registerOverrides({
        'leaderboard': () => voice.speak("Showing the top performers for this month."),
      });
    });
  }

  Future<void> _fetchLeaderboard() async {
    try {
      final token = Provider.of<AuthProvider>(context, listen: false).token;
      final response = await http.get(
        Uri.parse('${AppConstants.analyticsUrl}/team'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body)['data'];
        data.sort((a, b) => double.parse(b['productivityScore'].toString())
            .compareTo(double.parse(a['productivityScore'].toString())));
        if (mounted) {
          setState(() {
            _leaderboard = List<Map<String, dynamic>>.from(data);
            _isLoading = false;
          });
          
          if (_leaderboard.isNotEmpty) {
            final topUser = _leaderboard[0];
            final voice = Provider.of<VoiceProvider>(context, listen: false);
            voice.registerOverrides({
              'winner': () => voice.speak("The current leader is ${topUser['name']} with ${topUser['productivityScore']} points."),
              'first': () => voice.speak("${topUser['name']} is in the first position."),
            });
          }
        }
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
      debugPrint('Error fetching leaderboard: $e');
    }
  }

  @override
  void dispose() {
    Provider.of<VoiceProvider>(context, listen: false).clearOverrides();
    super.dispose();
  }

  void _showTrophyCabinet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildTrophyCabinetModal(),
    );
  }

  Widget _buildTrophyCabinetModal() {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(24),
      child: Consumer<EngagementProvider>(
        builder: (context, engagement, _) {
          final badges = engagement.myBadges;
          
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('My Trophy Cabinet 🏆', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context))
                ],
              ),
              const SizedBox(height: 20),
              if (engagement.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (badges.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 40),
                    child: Text("You haven't earned any badges yet.\nKeep completing tasks!", 
                      textAlign: TextAlign.center, 
                      style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                  ),
                )
              else
                Expanded(
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.8,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: badges.length,
                    itemBuilder: (context, index) {
                      final badge = badges[index];
                      return BounceInUp(
                        delay: Duration(milliseconds: index * 100),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.amber.shade50,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.amber.shade200, width: 2),
                          ),
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                badge['name'] == 'Night Owl' ? Icons.nights_stay :
                                badge['name'] == 'Centurion' ? Icons.workspace_premium :
                                badge['name'] == 'Speedster' ? Icons.bolt :
                                Icons.star,
                                size: 48,
                                color: Colors.amber.shade700,
                              ),
                              const SizedBox(height: 12),
                              Text(badge['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), textAlign: TextAlign.center),
                              const SizedBox(height: 4),
                              Text(badge['description'] ?? '', style: TextStyle(color: Colors.grey[700], fontSize: 12), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                )
            ],
          );
        }
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final presence = Provider.of<PresenceProvider>(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: AppBar(
        title: const Text('Top Performers', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF075E54),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : _leaderboard.isEmpty
          ? const Center(child: Text("No data available"))
          : Column(
              children: [
                _buildPodium(),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    itemCount: _leaderboard.length > 3 ? _leaderboard.length - 3 : 0,
                    itemBuilder: (context, index) {
                      final user = _leaderboard[index + 3];
                      final isOnline = presence.isUserOnline(user['id']?.toString());
                      return _buildRankItem(index + 4, user['name'], '${user['productivityScore']} pts', isOnline);
                    },
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showTrophyCabinet,
        backgroundColor: Colors.amber.shade600,
        icon: const Icon(Icons.emoji_events, color: Colors.white),
        label: const Text('My Trophies', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildPodium() {
    final first = _leaderboard.isNotEmpty ? _leaderboard[0] : null;
    final second = _leaderboard.length > 1 ? _leaderboard[1] : null;
    final third = _leaderboard.length > 2 ? _leaderboard[2] : null;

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
          if (second != null) _buildPodiumItem('2nd', second['name'], '${second['productivityScore']} pts', 70, Colors.amber[200]!),
          if (first != null) _buildPodiumItem('1st', first['name'], '${first['productivityScore']} pts', 90, Colors.amber),
          if (third != null) _buildPodiumItem('3rd', third['name'], '${third['productivityScore']} pts', 60, Colors.amber[100]!),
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

  Widget _buildRankItem(int rank, String name, String pts, bool isOnline) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Text('#$rank', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(width: 16),
          Stack(
            children: [
              CircleAvatar(radius: 18, backgroundColor: Colors.blue.withValues(alpha: 0.1), child: Text(name[0], style: const TextStyle(fontSize: 12))),
              if (isOnline)
                Positioned(
                  right: 0, bottom: 0,
                  child: Container(
                    width: 10, height: 10,
                    decoration: BoxDecoration(color: Colors.green, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
          const Spacer(),
          Text(pts, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
        ],
      ),
    );
  }
}
