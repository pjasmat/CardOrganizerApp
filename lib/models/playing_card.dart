class PlayingCard {
  final int? id;
  final String name;      // e.g., "Ace", "2", ..., "King"
  final String suit;      // "Hearts", "Spades", "Diamonds", "Clubs"
  final String imageUrl;  // using URL for simplicity
  final String? imageBytes; // optional base64 if you do the bonus
  final int? folderId;    // FK -> folders.id
  final DateTime createdAt;

  PlayingCard({
    this.id,
    required this.name,
    required this.suit,
    required this.imageUrl,
    this.imageBytes,
    this.folderId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'suit': suit,
        'imageUrl': imageUrl,
        'imageBytes': imageBytes,
        'folderId': folderId,
        'createdAt': createdAt.toIso8601String(),
      };

  factory PlayingCard.fromMap(Map<String, dynamic> map) => PlayingCard(
        id: map['id'] as int?,
        name: map['name'] as String,
        suit: map['suit'] as String,
        imageUrl: map['imageUrl'] as String,
        imageBytes: map['imageBytes'] as String?,
        folderId: map['folderId'] as int?,
        createdAt: DateTime.parse(map['createdAt'] as String),
      );
}
