class Event {
  const Event({
    required this.id,
    required this.name,
    required this.date,
    required this.description,
    required this.location,
    required this.ownerId,
    required this.ownerName,
    this.latitude,
    this.longitude,
  });
  final int id, ownerId;
  final String name, description, location, ownerName;
  final DateTime date;
  final double? latitude, longitude;
  factory Event.fromJson(Map<String, dynamic> json) => Event(
    id: json['id'] as int,
    name: json['name'] as String,
    date: DateTime.parse(json['event_date'] as String).toUtc(),
    description: json['description'] as String? ?? '',
    location: json['location'] as String,
    ownerId: json['created_by'] as int,
    ownerName: json['created_by_username'] as String? ?? '',
    latitude: double.tryParse('${json['latitude']}'),
    longitude: double.tryParse('${json['longitude']}'),
  );
}

DateTime eventWib(DateTime instant) =>
    instant.toUtc().add(const Duration(hours: 7));
String eventDateLabel(DateTime instant) {
  final date = eventWib(instant);
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  String two(int n) => n.toString().padLeft(2, '0');
  return '${date.day} ${months[date.month - 1]} ${date.year}, ${two(date.hour)}:${two(date.minute)} WIB';
}
