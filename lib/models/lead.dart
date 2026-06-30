/// 线索阶段：决定转化漏斗
class LeadStage {
  static const String newLead = '新线索';
  static const String contacted = '已联系';
  static const String visited = '已到店';
  static const String deal = '已成交';
  static const String lost = '已流失';

  static const List<String> funnelOrder = [
    newLead,
    contacted,
    visited,
    deal,
  ];

  static const List<String> all = [
    newLead,
    contacted,
    visited,
    deal,
    lost,
  ];
}

class Lead {
  final int? id;
  final int? activityId;
  final String name;
  final String phone;
  final String channel;
  final String stage;
  final String note;
  final String createdAt;
  final String? nextFollowAt;

  Lead({
    this.id,
    this.activityId,
    required this.name,
    this.phone = '',
    this.channel = '',
    this.stage = LeadStage.newLead,
    this.note = '',
    required this.createdAt,
    this.nextFollowAt,
  });

  Lead copyWith({
    String? name,
    String? phone,
    String? channel,
    String? stage,
    String? note,
    String? nextFollowAt,
  }) =>
      Lead(
        id: id,
        activityId: activityId,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        channel: channel ?? this.channel,
        stage: stage ?? this.stage,
        note: note ?? this.note,
        createdAt: createdAt,
        nextFollowAt: nextFollowAt ?? this.nextFollowAt,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'activity_id': activityId,
        'name': name,
        'phone': phone,
        'channel': channel,
        'stage': stage,
        'note': note,
        'created_at': createdAt,
        'next_follow_at': nextFollowAt,
      };

  factory Lead.fromMap(Map<String, dynamic> m) => Lead(
        id: m['id'] as int?,
        activityId: m['activity_id'] as int?,
        name: m['name'] as String? ?? '',
        phone: m['phone'] as String? ?? '',
        channel: m['channel'] as String? ?? '',
        stage: m['stage'] as String? ?? LeadStage.newLead,
        note: m['note'] as String? ?? '',
        createdAt: m['created_at'] as String? ?? '',
        nextFollowAt: m['next_follow_at'] as String?,
      );
}
