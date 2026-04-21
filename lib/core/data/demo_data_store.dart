import '../models/campaign_model.dart';
import '../models/donation_model.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';
import '../../features/messaging/conversation_preview.dart';

/// In-memory data mirrored from `Frontend/src/data/campaigns.ts` and `mockData.ts`.
class DemoDataStore {
  DemoDataStore._() {
    _seed();
  }

  static final DemoDataStore instance = DemoDataStore._();

  final Map<String, String> _passwords = {};
  final List<UserModel> _users = [];
  late List<CampaignModel> _campaigns;
  final List<DonationModel> _donations = [];
  final Map<String, List<MessageModel>> _threads = {};

  int _nextCampaignNumericId = 100;
  int _nextUserId = 100;

  static const List<String> categoryLabels = [
    'Medical',
    'Education',
    'Environment',
    'Animals',
    'Creative',
    'Disaster',
  ];

  void _seed() {
    _passwords.clear();
    _users.clear();
    _donations.clear();
    _threads.clear();

    final seedUsers = [
      UserModel(
        id: '1',
        username: 'John Donor',
        email: 'john@example.com',
        role: UserRole.donor,
        createdAt: DateTime.parse('2024-01-15'),
      ),
      UserModel(
        id: '2',
        username: 'Jane Fundraiser',
        email: 'fundraiser@example.com',
        role: UserRole.fundraiser,
        createdAt: DateTime.parse('2024-02-01'),
      ),
      UserModel(
        id: '3',
        username: 'Admin User',
        email: 'admin@example.com',
        role: UserRole.admin,
        createdAt: DateTime.parse('2024-01-01'),
      ),
    ];
    _users.addAll(seedUsers);
    for (final u in seedUsers) {
      _passwords[u.email.toLowerCase()] = 'password';
    }

    final updates1 = [
      {
        'title': 'Update',
        'content': 'Surgery scheduled for next week. Thank you all!',
        'createdAt': '2024-02-17',
      },
      {
        'title': 'Update',
        'content': 'We reached 80% of our goal. Amazing support!',
        'createdAt': '2024-02-14',
      },
    ];

    final img1 =
        'https://images.pexels.com/photos/4386467/pexels-photo-4386467.jpeg?auto=compress&cs=tinysrgb&w=800';
    final img2 =
        'https://images.pexels.com/photos/5212345/pexels-photo-5212345.jpeg?auto=compress&cs=tinysrgb&w=800';
    final img3 =
        'https://images.pexels.com/photos/414928/pexels-photo-414928.jpeg?auto=compress&cs=tinysrgb&w=800';
    final img4 =
        'https://images.pexels.com/photos/1667843/pexels-photo-1667843.jpeg?auto=compress&cs=tinysrgb&w=800';
    final img5 =
        'https://images.pexels.com/photos/3184291/pexels-photo-3184291.jpeg?auto=compress&cs=tinysrgb&w=800';

    _campaigns = [
      CampaignModel(
        id: '1',
        title: 'Urgent Heart Surgery for Little Leo',
        description:
            'Leo was born with a congenital heart defect. We need your help to fund his life-saving surgery scheduled for next month.',
        goalAmount: 15000,
        raisedAmount: 12450,
        status: 'active',
        category: 'Medical',
        creatorId: '2',
        coverImageUrl: img1,
        mediaUrls: [img1],
        createdAt: DateTime.parse('2024-01-10'),
        endDate: DateTime.now().add(const Duration(days: 45)),
        verified: true,
        fraudScore: 12,
        organizerName: 'Sarah Mitchell',
        updates: updates1.map((e) => Map<String, dynamic>.from(e)).toList(),
      ),
      CampaignModel(
        id: '2',
        title: 'Tech Lab for Rural High School',
        description:
            'Help us provide 50 laptops and coding resources to underprivileged students in rural districts.',
        goalAmount: 11500,
        raisedAmount: 5200,
        status: 'active',
        category: 'Education',
        creatorId: '2',
        coverImageUrl: img2,
        mediaUrls: [img2],
        createdAt: DateTime.parse('2024-01-12'),
        endDate: DateTime.now().add(const Duration(days: 60)),
        verified: true,
        fraudScore: 18,
        organizerName: 'David Kim',
        updates: const [],
      ),
      CampaignModel(
        id: '3',
        title: 'Community Solar Power Project',
        description:
            'Installing solar panels on the community center roof to reduce carbon footprint.',
        goalAmount: 30000,
        raisedAmount: 28900,
        status: 'active',
        category: 'Environment',
        creatorId: '2',
        coverImageUrl: img3,
        mediaUrls: [img3],
        createdAt: DateTime.parse('2024-01-08'),
        endDate: DateTime.now().add(const Duration(days: 20)),
        verified: true,
        fraudScore: 10,
        organizerName: 'Green Earth Org',
        updates: const [],
      ),
      CampaignModel(
        id: '4',
        title: 'Save Shelter Dogs This Winter',
        description:
            'Funds for heated shelters, food, and medical care for 200 dogs at our rescue center.',
        goalAmount: 20000,
        raisedAmount: 8900,
        status: 'active',
        category: 'Animals',
        creatorId: '2',
        coverImageUrl: img4,
        mediaUrls: [img4],
        createdAt: DateTime.parse('2024-01-20'),
        endDate: DateTime.now().add(const Duration(days: 90)),
        verified: true,
        fraudScore: 15,
        organizerName: 'Animal Rescue Co',
        updates: const [],
      ),
      CampaignModel(
        id: '5',
        title: 'Community Mural Project',
        description:
            'Bringing local artists together to paint a 100ft mural celebrating our heritage.',
        goalAmount: 18000,
        raisedAmount: 15000,
        status: 'active',
        category: 'Creative',
        creatorId: '2',
        coverImageUrl: img5,
        mediaUrls: [img5],
        createdAt: DateTime.parse('2024-01-18'),
        endDate: DateTime.now().add(const Duration(days: 55)),
        verified: true,
        fraudScore: 14,
        organizerName: 'Arts Collective',
        updates: const [],
      ),
      CampaignModel(
        id: 'pending-1',
        title: 'Emergency Relief Fund (pending review)',
        description:
            'Demo campaign in the verification queue — mirrors the web admin pending list. Funds for immediate disaster relief supplies.',
        goalAmount: 8000,
        raisedAmount: 0,
        status: 'pending',
        category: 'Disaster',
        creatorId: '2',
        coverImageUrl:
            'https://images.pexels.com/photos/6646917/pexels-photo-6646917.jpeg?auto=compress&cs=tinysrgb&w=800',
        mediaUrls: const [],
        createdAt: DateTime.parse('2024-02-01'),
        endDate: DateTime.now().add(const Duration(days: 120)),
        verified: false,
        fraudScore: 48,
        organizerName: 'Jane Fundraiser',
        updates: const [],
      ),
    ];

    _donations.addAll([
      DonationModel(
        id: '1',
        amount: 50,
        donorId: '1',
        donorDisplayName: 'John Donor',
        campaignId: '1',
        campaignTitle: 'Urgent Heart Surgery',
        createdAt: DateTime.parse('2024-02-18T14:32:00Z'),
        status: 'completed',
      ),
      DonationModel(
        id: '2',
        amount: 100,
        donorId: '1',
        donorDisplayName: 'John Donor',
        campaignId: '2',
        campaignTitle: 'Tech Lab for Rural School',
        createdAt: DateTime.parse('2024-02-15T09:15:00Z'),
        status: 'completed',
      ),
      DonationModel(
        id: '3',
        amount: 25,
        donorId: '1',
        donorDisplayName: 'John Donor',
        campaignId: '3',
        campaignTitle: 'Community Solar Project',
        createdAt: DateTime.parse('2024-02-10T16:45:00Z'),
        status: 'completed',
      ),
      DonationModel(
        id: '4',
        amount: 75,
        donorId: '2',
        donorDisplayName: 'Sarah M.',
        campaignId: '1',
        campaignTitle: 'Urgent Heart Surgery',
        createdAt: DateTime.parse('2024-02-17T11:20:00Z'),
        status: 'completed',
      ),
      DonationModel(
        id: '5',
        amount: 200,
        donorId: '2',
        donorDisplayName: 'Sarah M.',
        campaignId: '2',
        campaignTitle: 'Tech Lab for Rural School',
        createdAt: DateTime.parse('2024-02-16T08:30:00Z'),
        status: 'completed',
      ),
      DonationModel(
        id: '6',
        amount: 30,
        donorId: '1',
        donorDisplayName: 'John Donor',
        campaignId: '1',
        campaignTitle: 'Urgent Heart Surgery',
        createdAt: DateTime.parse('2024-02-14T13:00:00Z'),
        status: 'completed',
      ),
    ]);

    _seedThread('1', '2', [
      MessageModel(
        id: 'm1',
        senderId: '2',
        receiverId: '1',
        content: 'Thanks for supporting our campaigns!',
        timestamp: DateTime.now().subtract(const Duration(hours: 3)),
      ),
      MessageModel(
        id: 'm2',
        senderId: '1',
        receiverId: '2',
        content: 'Happy to help — great work on the medical fundraiser.',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      ),
    ]);
  }

  void _seedThread(String a, String b, List<MessageModel> msgs) {
    final key = _threadKey(a, b);
    _threads[key] = msgs;
  }

  String _threadKey(String a, String b) {
    final x = [a, b]..sort();
    return '${x[0]}|${x[1]}';
  }

  UserModel? findUserByEmail(String email) {
    final e = email.trim().toLowerCase();
    try {
      return _users.firstWhere((u) => u.email.toLowerCase() == e);
    } catch (_) {
      return null;
    }
  }

  UserModel login(String email, String password, {UserRole? role}) {
    final e = email.trim().toLowerCase();
    final u = findUserByEmail(e);
    if (u == null) throw Exception('Invalid email or password');
    if (_passwords[e] != password) throw Exception('Invalid email or password');
    if (role != null && u.role != role) {
      throw Exception('Selected role does not match this account');
    }
    return u;
  }

  void registerUser(UserModel user, String password) {
    final e = user.email.trim().toLowerCase();
    if (findUserByEmail(e) != null) throw Exception('Email already registered');
    _users.add(user);
    _passwords[e] = password;
  }

  String allocateUserId() => '${_nextUserId++}';

  void updateUserDisplayName(String userId, String name) {
    final i = _users.indexWhere((u) => u.id == userId);
    if (i < 0) return;
    final u = _users[i];
    _users[i] = UserModel(
      id: u.id,
      username: name,
      email: u.email,
      role: u.role,
      profilePicture: u.profilePicture,
      createdAt: u.createdAt,
    );
  }

  List<UserModel> get allUsers => List.unmodifiable(_users);

  List<CampaignModel> filteredCampaigns({
    String? search,
    String? category,
    String? location,
    double? minProgress,
  }) {
    var list = List<CampaignModel>.from(_campaigns);
    if (search != null && search.trim().isNotEmpty) {
      final q = search.trim().toLowerCase();
      list = list
          .where(
            (c) =>
                c.title.toLowerCase().contains(q) ||
                c.description.toLowerCase().contains(q),
          )
          .toList();
    }
    if (category != null && category.trim().isNotEmpty) {
      final cat = category.trim().toLowerCase();
      list = list.where((c) => c.category.toLowerCase() == cat).toList();
    }
    if (location != null && location.trim().isNotEmpty) {
      final loc = location.trim().toLowerCase();
      list = list.where((c) => (c.location ?? '').toLowerCase().contains(loc)).toList();
    }
    if (minProgress != null) {
      list = list.where((c) => c.progressPercent >= minProgress).toList();
    }
    return list;
  }

  CampaignModel? campaignById(String id) {
    try {
      return _campaigns.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  List<CampaignModel> campaignsForFundraiser(String fundraiserId) {
    return _campaigns.where((c) => c.creatorId == fundraiserId).toList();
  }

  List<Map<String, dynamic>> donationTrackingForCampaign(String campaignId) {
    return _donations
        .where((d) => d.campaignId == campaignId)
        .map(
          (d) => {
            'amount': d.amount,
            'donor': {
              'username': d.donorDisplayName ?? 'Supporter',
              'email': '',
            },
          },
        )
        .toList();
  }

  List<DonationModel> donationHistoryForUser(String userId) {
    return _donations.where((d) => d.donorId == userId).toList()
      ..sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
  }

  void recordDonation({
    required String donorId,
    String? donorName,
    required String campaignId,
    required double amount,
  }) {
    final c = campaignById(campaignId);
    final title = c?.title ?? 'Campaign';
    final i = _campaigns.indexWhere((x) => x.id == campaignId);
    if (i >= 0) {
      final old = _campaigns[i];
      _campaigns[i] = CampaignModel(
        id: old.id,
        title: old.title,
        description: old.description,
        goalAmount: old.goalAmount,
        raisedAmount: old.raisedAmount + amount,
        status: old.status,
        category: old.category,
        location: old.location,
        creatorId: old.creatorId,
        coverImageUrl: old.coverImageUrl,
        mediaUrls: old.mediaUrls,
        createdAt: old.createdAt,
        endDate: old.endDate,
        verified: old.verified,
        adminPaused: old.adminPaused,
        fraudScore: old.fraudScore,
        organizerName: old.organizerName,
        updates: old.updates,
      );
    }
    _donations.add(
      DonationModel(
        id: 'd-${DateTime.now().microsecondsSinceEpoch}',
        amount: amount,
        donorId: donorId,
        donorDisplayName: donorName ?? 'Donor',
        campaignId: campaignId,
        campaignTitle: title,
        createdAt: DateTime.now(),
        status: 'completed',
      ),
    );
  }

  void removeCampaign(String id) {
    _campaigns.removeWhere((c) => c.id == id);
  }

  String addCampaign({
    required String title,
    required String description,
    required String category,
    required double goalAmount,
    required DateTime endDate,
    String? location,
    required String creatorId,
    String? organizerName,
    List<String> imageUrls = const [],
  }) {
    final id = '${_nextCampaignNumericId++}';
    final cover = imageUrls.isNotEmpty ? imageUrls.first : null;
    _campaigns.add(
      CampaignModel(
        id: id,
        title: title,
        description: description,
        goalAmount: goalAmount,
        raisedAmount: 0,
        status: 'pending',
        category: category,
        location: location,
        creatorId: creatorId,
        coverImageUrl: cover,
        mediaUrls: imageUrls,
        createdAt: DateTime.now(),
        endDate: endDate,
        verified: false,
        fraudScore: 40,
        organizerName: organizerName,
        updates: const [],
      ),
    );
    return id;
  }

  void replaceCampaign(CampaignModel updated) {
    final i = _campaigns.indexWhere((c) => c.id == updated.id);
    if (i >= 0) _campaigns[i] = updated;
  }

  List<CampaignModel> pendingVerificationCampaigns() {
    return _campaigns.where((c) => !c.verified && c.status == 'pending').toList();
  }

  void approveCampaign(String id) {
    final i = _campaigns.indexWhere((c) => c.id == id);
    if (i < 0) return;
    final c = _campaigns[i];
    _campaigns[i] = CampaignModel(
      id: c.id,
      title: c.title,
      description: c.description,
      goalAmount: c.goalAmount,
      raisedAmount: c.raisedAmount,
      status: 'active',
      category: c.category,
      location: c.location,
      creatorId: c.creatorId,
      coverImageUrl: c.coverImageUrl,
      mediaUrls: c.mediaUrls,
      createdAt: c.createdAt,
      endDate: c.endDate,
      verified: true,
      adminPaused: c.adminPaused,
      fraudScore: 15,
      organizerName: c.organizerName,
      updates: c.updates,
    );
  }

  void rejectCampaign(String id) {
    _campaigns.removeWhere((c) => c.id == id);
  }

  void deleteUser(String id) {
    if (id == '1' || id == '2' || id == '3') {
      throw Exception('Cannot delete seeded demo accounts');
    }
    final i = _users.indexWhere((u) => u.id == id);
    if (i < 0) throw Exception('User not found');
    _passwords.remove(_users[i].email.toLowerCase());
    _users.removeAt(i);
  }

  Map<String, dynamic> adminStats() {
    final pending = _campaigns.where((c) => !c.verified && c.status == 'pending').length;
    final active = _campaigns.where((c) => c.verified && c.status == 'active').length;
    return {
      'pendingReviewCount': pending,
      'activeCampaignsCount': active,
      'totalUsersCount': _users.length,
    };
  }

  Map<String, dynamic> platformAnalytics() {
    final totalRaised = _campaigns.fold<double>(0, (a, c) => a + c.raisedAmount);
    return {
      'platform': {
        'totalDonations': _donations.length,
        'totalRaised': totalRaised,
        'totalCampaigns': _campaigns.length,
      },
    };
  }

  /// Matches `mockChartData` in `mockData.ts` (amounts as donation totals).
  Map<String, dynamic> fundraiserAnalytics(String fundraiserId) {
    final mine = _campaigns.where((c) => c.creatorId == fundraiserId).toList();
    final totalRaised = mine.fold<double>(0, (a, c) => a + c.raisedAmount);
    final donorIds = _donations
        .where((d) => mine.any((c) => c.id == d.campaignId))
        .map((d) => d.donorId)
        .whereType<String>()
        .toSet();
    const chart = [
      {'name': 'Mon', 'donations': 12, 'amount': 450.0},
      {'name': 'Tue', 'donations': 19, 'amount': 620.0},
      {'name': 'Wed', 'donations': 15, 'amount': 380.0},
      {'name': 'Thu', 'donations': 22, 'amount': 910.0},
      {'name': 'Fri', 'donations': 18, 'amount': 720.0},
      {'name': 'Sat', 'donations': 25, 'amount': 1100.0},
      {'name': 'Sun', 'donations': 14, 'amount': 550.0},
    ];
    return {
      'overview': {
        'totalRaised': totalRaised,
        'totalDonors': donorIds.length,
        'totalCampaigns': mine.length,
      },
      'trends': chart.map((e) => {'_id': e['name'], 'amount': e['amount']}).toList(),
      'campaigns': mine.map((c) => {'title': c.title, 'raised': c.raisedAmount}).toList(),
    };
  }

  Map<String, dynamic> adminAnalyticsCharts() {
    const chart = [
      {'name': 'Mon', 'donations': 12},
      {'name': 'Tue', 'donations': 19},
      {'name': 'Wed', 'donations': 15},
      {'name': 'Thu', 'donations': 22},
      {'name': 'Fri', 'donations': 18},
      {'name': 'Sat', 'donations': 25},
      {'name': 'Sun', 'donations': 14},
    ];
    final totalRaised = _campaigns.fold<double>(0, (a, c) => a + c.raisedAmount);
    return {
      'platform': {
        'totalRaised': totalRaised,
        'totalDonations': _donations.length,
        'totalCampaigns': _campaigns.length,
      },
      'userGrowth': chart.map((e) => {'_id': e['name'], 'count': e['donations']}).toList(),
    };
  }

  List<ConversationPreview> conversationPreviewsFor(String myUserId) {
    if (myUserId == '1') {
      final msgs = messagesFor('1', '2');
      final last = msgs.isNotEmpty ? msgs.last : null;
      return [
        ConversationPreview(
          otherUserId: '2',
          name: 'Jane Fundraiser',
          lastMessage: last?.content ?? '',
          lastTime: last?.timestamp,
          unread: 0,
        ),
      ];
    }
    if (myUserId == '2') {
      final msgs = messagesFor('2', '1');
      final last = msgs.isNotEmpty ? msgs.last : null;
      return [
        ConversationPreview(
          otherUserId: '1',
          name: 'John Donor',
          lastMessage: last?.content ?? '',
          lastTime: last?.timestamp,
          unread: 0,
        ),
      ];
    }
    return [];
  }

  List<MessageModel> messagesFor(String myUserId, String otherUserId) {
    final key = _threadKey(myUserId, otherUserId);
    return List<MessageModel>.from(_threads[key] ?? const []);
  }

  void appendMessage(String from, String to, String text) {
    final key = _threadKey(from, to);
    _threads.putIfAbsent(key, () => []);
    _threads[key]!.add(
      MessageModel(
        id: 'local-${DateTime.now().microsecondsSinceEpoch}',
        senderId: from,
        receiverId: to,
        content: text,
        timestamp: DateTime.now(),
      ),
    );
  }
}
