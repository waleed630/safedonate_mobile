import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/user_model.dart';
import '../../../core/utils/formatters.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/donation_provider.dart';

class DonationHistoryScreen extends StatefulWidget {
  const DonationHistoryScreen({super.key});

  @override
  State<DonationHistoryScreen> createState() => _DonationHistoryScreenState();
}

class _DonationHistoryScreenState extends State<DonationHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.user?.role == UserRole.donor && auth.user != null) {
        context.read<DonationProvider>().loadHistory(auth.user!.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.user?.role != UserRole.donor) {
      return Scaffold(
        appBar: AppBar(title: const Text('Donations')),
        body: const Center(child: Text('Donation history is available for donor accounts.')),
      );
    }
    final prov = context.watch<DonationProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('My donations')),
      body: prov.loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                ListTile(
                  title: const Text('Total given'),
                  trailing: Text(Formatters.money(prov.totalDonated), style: Theme.of(context).textTheme.titleMedium),
                ),
                Expanded(
                  child: prov.history.isEmpty
                      ? const Center(child: Text('No donations yet'))
                      : ListView.builder(
                          itemCount: prov.history.length,
                          itemBuilder: (_, i) {
                            final d = prov.history[i];
                            return ListTile(
                              title: Text(d.campaignTitle),
                              subtitle: Text(Formatters.date(d.createdAt)),
                              trailing: Chip(
                                label: Text(d.status),
                                visualDensity: VisualDensity.compact,
                              ),
                              leading: Text(Formatters.money(d.amount)),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
