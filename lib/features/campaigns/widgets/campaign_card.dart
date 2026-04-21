import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/campaign_model.dart';
import '../../../core/utils/formatters.dart';
import 'campaign_progress_bar.dart';

class CampaignCard extends StatelessWidget {
  const CampaignCard({super.key, required this.campaign});

  final CampaignModel campaign;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push('/campaigns/${campaign.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: campaign.coverImageUrl != null && campaign.coverImageUrl!.isNotEmpty
                    ? CachedNetworkImage(imageUrl: campaign.coverImageUrl!, fit: BoxFit.cover)
                    : Container(color: Colors.grey.shade300, child: const Icon(Icons.image, size: 48)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(campaign.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text('${campaign.category} · ${campaign.daysRemaining} days left', style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 8),
                  CampaignProgressBar(percent: campaign.progressPercent),
                  const SizedBox(height: 4),
                  Text(
                    '${Formatters.money(campaign.raisedAmount)} of ${Formatters.money(campaign.goalAmount)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
