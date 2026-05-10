class Item {
  final int id;
  final bool deleted;
  final String type;
  final String by;
  final int time;
  final String text;
  final bool dead;
  final int parent;
  final int poll;
  final List<int> kids;
  final String url;
  final int score;
  final String title;
  final List<int> parts;
  final int descendants;

  Item({
    required this.id,
    this.deleted = false,
    this.type = '',
    this.by = '',
    this.time = 0,
    this.text = '',
    this.dead = false,
    this.parent = 0,
    this.poll = 0,
    this.kids = const [],
    this.url = '',
    this.score = 0,
    this.title = '',
    this.parts = const [],
    this.descendants = 0,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'] ?? 0,
      deleted: json['deleted'] ?? false,
      type: json['type'] ?? '',
      by: json['by'] ?? '',
      time: json['time'] ?? 0,
      text: json['text'] ?? '',
      dead: json['dead'] ?? false,
      parent: json['parent'] ?? 0,
      poll: json['poll'] ?? 0,
      kids: List<int>.from(json['kids'] ?? []),
      url: json['url'] ?? '',
      score: json['score'] ?? 0,
      title: json['title'] ?? '',
      parts: List<int>.from(json['parts'] ?? []),
      descendants: json['descendants'] ?? 0,
    );
  }
}
