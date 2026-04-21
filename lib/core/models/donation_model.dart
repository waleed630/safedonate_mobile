class DonationModel {
  final String id;
  final double amount;
  final String? donorId;
  final String? donorDisplayName;
  final String campaignId;
  final String campaignTitle;
  final DateTime? createdAt;
  final String status;
  final bool isAnonymous;

  const DonationModel({
    required this.id,
    required this.amount,
    this.donorId,
    this.donorDisplayName,
    required this.campaignId,
    required this.campaignTitle,
    this.createdAt,
    this.status = 'pending',
    this.isAnonymous = false,
  });

  factory DonationModel.fromHistoryJson(Map<String, dynamic> j) {
    final camp = j['campaign'];
    String title = 'Campaign';
    String cid = '';
    if (camp is String) {
      title = camp;
      cid = (j['campaignId'] ?? '').toString();
    } else if (camp is Map) {
      title = (camp['title'] ?? 'Campaign').toString();
      cid = (camp['_id'] ?? j['campaignId'] ?? '').toString();
    } else {
      cid = (j['campaignId'] ?? '').toString();
    }
    return DonationModel(
      id: (j['_id'] ?? j['id'] ?? '').toString(),
      amount: (j['amount'] is num) ? (j['amount'] as num).toDouble() : double.tryParse('${j['amount']}') ?? 0,
      donorId: j['donor']?.toString(),
      donorDisplayName: null,
      campaignId: cid,
      campaignTitle: title,
      createdAt: j['timestamp'] != null ? DateTime.tryParse(j['timestamp'].toString()) : null,
      status: (j['status'] ?? 'pending').toString(),
      isAnonymous: j['isAnonymous'] == true,
    );
  }
}
