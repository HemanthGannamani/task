import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_management_app/l10n/app_localizations.dart';
import 'package:task_management_app/providers/subscription_provider.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Token is already injected via ProxyProvider and fetchSubscriptionStatus is called there.
      // But we can call it again just in case.
      Provider.of<SubscriptionProvider>(context, listen: false).fetchSubscriptionStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final subProvider = Provider.of<SubscriptionProvider>(context);
    final subState = subProvider.state;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(l10n.subscription, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF00C853),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: subState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCurrentPlanHeader(l10n, subState.currentSubscription),
                  const SizedBox(height: 32),
                  Text(
                    l10n.plans,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 16),
                  _buildPlanCard(context, l10n.free, '₹0', ['Task Management', 'Basic Reports', 'Community Support'], Colors.blueGrey, false),
                  const SizedBox(height: 16),
                  _buildPlanCard(context, l10n.premium, '₹99/mo', ['Advanced Analytics', 'Unlimited Tasks', 'Priority Support', 'Voice to Task'], const Color(0xFF00C853), true),
                  const SizedBox(height: 16),
                  _buildPlanCard(context, l10n.business, '₹499/mo', ['Team Management', 'Custom Reports', 'Admin Dashboard', 'FCM Triggers'], const Color(0xFF2962FF), false),
                ],
              ),
            ),
    );
  }

  Widget _buildCurrentPlanHeader(AppLocalizations l10n, Map<String, dynamic>? sub) {
    final plan = sub?['plan_type'] ?? 'Free';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFF00C853).withValues(alpha: 0.8), const Color(0xFF00C853)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: const Color(0xFF00C853).withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        children: [
          Text(l10n.currentPlan, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
          const SizedBox(height: 8),
          Text(plan.toUpperCase(), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
          if (sub?['expiry_date'] != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('${l10n.validUntil} ${sub!['expiry_date'].toString().split('T')[0]}', style: const TextStyle(color: Colors.white70)),
            ),
        ],
      ),
    );
  }

  Widget _buildPlanCard(
    BuildContext context,
    String name,
    String price,
    List<String> features,
    Color color,
    bool isRecommended,
  ) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4)),
            ],
            border: Border.all(color: isRecommended ? color : Colors.transparent, width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(name, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
                    Text(price, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 20),
                ...features.map((f) => Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: Row(
                        children: [
                          Icon(Icons.check_circle, size: 20, color: color),
                          const SizedBox(width: 12),
                          Text(f, style: const TextStyle(fontSize: 15, color: Colors.black54)),
                        ],
                      ),
                    )),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () => _handleUpgrade(context, name),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: Text(AppLocalizations.of(context)!.getStartedSmall, style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (isRecommended)
          Positioned(
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(22),
                  bottomLeft: Radius.circular(22),
                ),
              ),
              child: Text(
                AppLocalizations.of(context)!.bestValue,
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _handleUpgrade(BuildContext context, String planName) async {
    final subProvider = Provider.of<SubscriptionProvider>(context, listen: false);
    final l10n = AppLocalizations.of(context)!;

    // Convert display name to backend planType ('Free' -> 'free', etc.)
    final planType = planName.toLowerCase();

    final success = await subProvider.startCheckout(planType);

    if (success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.upgradeSuccess} ($planName)'), backgroundColor: const Color(0xFF00C853)),
      );
    }
  }
}
