import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/models/user_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/donation_provider.dart';

class DonateScreen extends StatefulWidget {
  const DonateScreen({super.key, required this.campaignId});

  final String campaignId;

  @override
  State<DonateScreen> createState() => _DonateScreenState();
}

class _DonateScreenState extends State<DonateScreen> {
  final _amount = TextEditingController(text: '25');
  bool _busy = false;

  Future<void> _pay() async {
    final auth = context.read<AuthProvider>();
    if (auth.user?.role != UserRole.donor) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Only donor accounts can donate.')));
      return;
    }
    final amt = double.tryParse(_amount.text.trim());
    if (amt == null || amt <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid amount.')));
      return;
    }
    setState(() => _busy = true);
    try {
      final prov = context.read<DonationProvider>();
      await prov.recordDemoDonation(
        donorId: auth.user!.id,
        donorName: auth.user!.username,
        campaignId: widget.campaignId,
        amount: amt,
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Thank you!'),
          content: const Text('Demo mode: your donation was saved on this device only (no payment processor).'),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
        ),
      );
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Donate')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Amount (USD)'),
            TextField(controller: _amount, keyboardType: TextInputType.number),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [10, 25, 50, 100].map((v) {
                return ActionChip(
                  label: Text('\$$v'),
                  onPressed: () => setState(() => _amount.text = '$v'),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.accent),
              onPressed: _busy ? null : _pay,
              child: _busy ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Confirm donation (demo)'),
            ),
            const SizedBox(height: 12),
            const Text(
              'Static demo: no Stripe or server. Amounts update the local campaign totals for this session.',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}
