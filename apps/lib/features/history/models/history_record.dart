import '../../contis/models/conti_detail.dart';

class HistoryRecord {
  final String id;
  final String? contiId;
  final DateTime? worshipDate;
  final DateTime? createdAt;
  final ContiDetail? conti;

  const HistoryRecord({
    required this.id,
    this.contiId,
    this.worshipDate,
    this.createdAt,
    this.conti,
  });

  factory HistoryRecord.fromJson(Map<String, dynamic> json) {
    final conti = json['conti'] as Map<String, dynamic>?;
    return HistoryRecord(
      id: json['id'] as String,
      contiId: json['contiId'] as String?,
      worshipDate: _parseDate(json['worshipDate'] as String?),
      createdAt: _parseDate(json['createdAt'] as String?)?.toLocal(),
      conti: conti == null ? null : ContiDetail.fromJson(conti),
    );
  }

  static DateTime? _parseDate(String? value) =>
      value == null ? null : DateTime.tryParse(value);
}
