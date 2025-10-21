class Folder {
  final int? id;
  final String name;
  final String? previewImage;
  final DateTime createdAt;

  Folder({
    this.id,
    required this.name,
    this.previewImage,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'previewImage': previewImage,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Folder.fromMap(Map<String, dynamic> map) => Folder(
        id: map['id'] as int?,
        name: map['name'] as String,
        previewImage: map['previewImage'] as String?,
        createdAt: DateTime.parse(map['createdAt'] as String),
      );
}
