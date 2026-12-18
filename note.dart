class Note {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String body;
  final DateTime updatedAt;

  Note copyWith({String? title, String? body, DateTime? updatedAt}) => Note(
        id: id,
        title: title ?? this.title,
        body: body ?? this.body,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'updatedAt': updatedAt.toIso8601String(),
      };

  /// Кидає [FormatException], якщо JSON має неправильну структуру.
  factory Note.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final updatedAt = json['updatedAt'];
    if (id is! String || id.isEmpty || updatedAt is! String) {
      throw const FormatException('Нотатка має неправильну структуру');
    }
    return Note(
      id: id,
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      updatedAt: DateTime.parse(updatedAt),
    );
  }
}
