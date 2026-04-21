class CampaignModel {
  final String id;
  final String title;
  final String description;
  final double goalAmount;
  final double raisedAmount;
  final String status;
  final String category;
  final String? location;
  final String creatorId;
  final String? coverImageUrl;
  final List<String> mediaUrls;
  final DateTime? createdAt;
  final DateTime? endDate;
  final bool verified;
  final bool adminPaused;
  final double fraudScore;
  final String? organizerName;
  final List<Map<String, dynamic>> updates;

  const CampaignModel({
    required this.id,
    required this.title,
    required this.description,
    required this.goalAmount,
    required this.raisedAmount,
    required this.status,
    required this.category,
    this.location,
    required this.creatorId,
    this.coverImageUrl,
    this.mediaUrls = const [],
    this.createdAt,
    this.endDate,
    this.verified = false,
    this.adminPaused = false,
    this.fraudScore = 0,
    this.organizerName,
    this.updates = const [],
  });

  double get progressPercent =>
      goalAmount <= 0 ? 0 : (raisedAmount / goalAmount * 100).clamp(0, 100);

  int get daysRemaining {
    if (endDate == null) return 0;
    final d = endDate!.difference(DateTime.now()).inDays;
    return d < 0 ? 0 : d;
  }

  factory CampaignModel.fromJson(Map<String, dynamic> j) {
    final images = (j['images'] as List?)?.map((e) => e.toString()).toList() ?? const <String>[];
    final fr = j['fundraiser'];
    String creator = '';
    String? org;
    if (fr is Map) {
      creator = (fr['_id'] ?? '').toString();
      org = (fr['username'] ?? fr['name'] ?? fr['email'])?.toString();
    } else if (fr != null) {
      creator = fr.toString();
    }
    List<Map<String, dynamic>> upd = [];
    if (j['updates'] is List) {
      upd = (j['updates'] as List).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    }
    return CampaignModel(
      id: (j['_id'] ?? j['id'] ?? '').toString(),
      title: (j['title'] ?? '').toString(),
      description: (j['description'] ?? '').toString(),
      goalAmount: (j['goalAmount'] is num) ? (j['goalAmount'] as num).toDouble() : double.tryParse('${j['goalAmount']}') ?? 0,
      raisedAmount: (j['raisedAmount'] is num) ? (j['raisedAmount'] as num).toDouble() : double.tryParse('${j['raisedAmount']}') ?? 0,
      status: (j['status'] ?? 'pending').toString(),
      category: (j['category'] ?? '').toString(),
      location: j['location']?.toString(),
      creatorId: creator,
      coverImageUrl: images.isNotEmpty ? images.first : null,
      mediaUrls: images,
      createdAt: j['createdAt'] != null ? DateTime.tryParse(j['createdAt'].toString()) : null,
      endDate: j['endDate'] != null ? DateTime.tryParse(j['endDate'].toString()) : null,
      verified: j['verified'] == true,
      adminPaused: j['adminPaused'] == true,
      fraudScore: (j['fraudScore'] is num) ? (j['fraudScore'] as num).toDouble() : double.tryParse('${j['fraudScore']}') ?? 0,
      organizerName: org,
      updates: upd,
    );
  }
}
