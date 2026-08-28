class Dhikr {
  final String id;
  String name;
  int target;
  int count;
  int colorValue;
  int style; // 1: Sade Yuvarlak, 2: Modern Parmak Zikirmatik, 3: Klasik Tally Sayaç

  Dhikr({
    required this.id,
    required this.name,
    required this.target,
    this.count = 0,
    required this.colorValue,
    this.style = 2,
  });

  int get remaining => (target - count).clamp(0, target);
  bool get isCompleted => count >= target && target > 0;
  double get progress => target > 0 ? (count / target).clamp(0.0, 1.0) : 0.0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'target': target,
        'count': count,
        'colorValue': colorValue,
        'style': style,
      };

  factory Dhikr.fromJson(Map<String, dynamic> json) => Dhikr(
        id: json['id'] as String,
        name: json['name'] as String,
        target: json['target'] as int,
        count: json['count'] as int? ?? 0,
        colorValue: json['colorValue'] as int,
        style: json['style'] as int? ?? 2,
      );

  Dhikr copyWith({
    String? id,
    String? name,
    int? target,
    int? count,
    int? colorValue,
    int? style,
  }) {
    return Dhikr(
      id: id ?? this.id,
      name: name ?? this.name,
      target: target ?? this.target,
      count: count ?? this.count,
      colorValue: colorValue ?? this.colorValue,
      style: style ?? this.style,
    );
  }
}
