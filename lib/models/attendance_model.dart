class AttendanceModel {
  final int id;
  final String date;
  final String? checkIn;
  final String? checkOut;
  final String status;

  AttendanceModel({
    required this.id,
    required this.date,
    this.checkIn,
    this.checkOut,
    required this.status,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      id: json['id'],
      date: json['date'],
      checkIn: json['check_in'],
      checkOut: json['check_out'],
      status: json['status'] ?? 'hadir',
    );
  }
}
