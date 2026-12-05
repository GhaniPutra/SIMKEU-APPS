class EventCustomerModel {
  final int id;
  final String name;
  final String? phone;
  final String? eventName;

  const EventCustomerModel({
    required this.id,
    required this.name,
    this.phone,
    this.eventName,
  });

  factory EventCustomerModel.fromJson(Map<String, dynamic> json) {
    final event = json['event'] as Map<String, dynamic>?;
    final phone = json['phone']?.toString().trim();

    return EventCustomerModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      phone: phone == null || phone.isEmpty ? null : phone,
      eventName: event?['name'] as String?,
    );
  }
}
