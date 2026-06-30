class Activity {
  final int? id;
  final String title;
  final String type;
  final String description;
  final String formUrl;
  final String createdAt;

  Activity({
    this.id,
    required this.title,
    this.type = '试听课',
    this.description = '',
    this.formUrl = '',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'type': type,
        'description': description,
        'form_url': formUrl,
        'created_at': createdAt,
      };

  factory Activity.fromMap(Map<String, dynamic> m) => Activity(
        id: m['id'] as int?,
        title: m['title'] as String? ?? '',
        type: m['type'] as String? ?? '试听课',
        description: m['description'] as String? ?? '',
        formUrl: m['form_url'] as String? ?? '',
        createdAt: m['created_at'] as String? ?? '',
      );
}
