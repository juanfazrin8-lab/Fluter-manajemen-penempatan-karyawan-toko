class Placement {
  final String id;
  final String employeeId;
  final String storeId;
  final String jabatan;
  final String tanggalMulai; // Format YYYY-MM-DD

  Placement({
    required this.id,
    required this.employeeId,
    required this.storeId,
    required this.jabatan,
    required this.tanggalMulai,
  });

  factory Placement.fromJson(Map<String, dynamic> json) {
    final rawEmpId =
        json['employeeld'] ?? json['employeeId'] ?? json['employee_id'] ?? '';
    final rawStoreId =
        json['storeId'] ?? json['store_id'] ?? json['storeld'] ?? '';
    final rawDate = json['tanggal_mulai'] ??
        json['tanggalMulai'] ??
        json['tanggal mulai'] ??
        '';

    return Placement(
      id: (json['id'] ?? '').toString(),
      employeeId: rawEmpId.toString(),
      storeId: rawStoreId.toString(),
      jabatan: (json['jabatan'] ?? '').toString(),
      tanggalMulai: rawDate.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employeeId': employeeId.trim(),
      'storeId': storeId.trim(),
      'jabatan': jabatan.trim(),
      'tanggal_mulai': tanggalMulai.trim(),
    };
  }
}
