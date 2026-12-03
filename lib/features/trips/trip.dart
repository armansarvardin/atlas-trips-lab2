import '../../core/api/json_fields.dart';
import '../../core/api/api_exception.dart';

class Trip {
  const Trip({
    this.id,
    required this.countryCode,
    required this.country,
    required this.date,
    required this.days,
    required this.budget,
    required this.status,
    required this.notes,
  });
  static const statuses = ['Planned', 'Booked', 'Visited'];
  final String? id;
  final String countryCode, country, status, notes;
  final int days;
  final double budget;
  final DateTime date;
  DateTime get lastDay => DateTime(date.year, date.month, date.day + days - 1);
  String get dateLabel => isoDay(date);
  static String isoDay(DateTime date) =>
      date.toIso8601String().split('T').first;
  factory Trip.fromJson(Json j) {
    final rawDate = field<String>(j, 'date', 'trips');
    final date = DateTime.tryParse(rawDate);
    if (date == null || isoDay(date) != rawDate) {
      throw const BadResponseException('trips.date');
    }
    final id = j['id'];
    if (id != null && id is! String && id is! num) {
      throw const BadResponseException('trips.id');
    }
    final status = field<String>(j, 'status', 'trips');
    if (!statuses.contains(status)) {
      throw const BadResponseException('trips.status');
    }
    return Trip(
      id: id?.toString(),
      countryCode: field<String>(j, 'countryCode', 'trips'),
      country: field<String>(j, 'country', 'trips'),
      date: date,
      days: field<num>(j, 'days', 'trips').toInt(),
      budget: field<num>(j, 'budget', 'trips').toDouble(),
      status: status,
      notes: field<String>(j, 'notes', 'trips'),
    );
  }
  Json toJson() => {
    'id': id,
    'countryCode': countryCode,
    'country': country,
    'date': dateLabel,
    'days': days,
    'budget': budget,
    'status': status,
    'notes': notes,
  };
  Trip copyWith({
    String? id,
    String? countryCode,
    String? country,
    DateTime? date,
    int? days,
    double? budget,
    String? status,
    String? notes,
  }) => Trip(
    id: id ?? this.id,
    countryCode: countryCode ?? this.countryCode,
    country: country ?? this.country,
    date: date ?? this.date,
    days: days ?? this.days,
    budget: budget ?? this.budget,
    status: status ?? this.status,
    notes: notes ?? this.notes,
  );
}
