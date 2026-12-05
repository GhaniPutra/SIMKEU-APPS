class EventModel {
  final int id;
  final String name;
  final DateTime startDate;
  final DateTime endDate;
  final int promotionCount;

  const EventModel({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.promotionCount,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) => EventModel(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String,
        startDate: DateTime.parse(json['start_date'] as String),
        endDate: DateTime.parse(json['end_date'] as String),
        promotionCount: (json['promotions'] as List<dynamic>? ?? []).length,
      );
}
