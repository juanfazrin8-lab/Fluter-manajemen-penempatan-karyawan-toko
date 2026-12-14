class Employee {
  final String id;
  final String nama;
  final String nik;
  final String jabatan;
  final String noHp;
  final String status; // 'Aktif' atau 'Tidak Aktif'

  Employee({
    required this.id,
    required this.nama,
    required this.nik,
    required this.jabatan,
    required this.noHp,
    required this.status,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    final rawPhone = json['no hp'] ?? json['no_hp'] ?? json['noHp'] ?? '';
    return Employee(
      id: (json['id'] ?? '').toString(),
      nama: (json['nama'] ?? '').toString(),
      nik: (json['nik'] ?? '').toString(),
      jabatan: (json['jabatan'] ?? '').toString(),
      noHp: rawPhone.toString(),
      status: (json['status'] ?? 'Aktif').toString().trim().isEmpty
          ? 'Aktif'
          : (json['status'] ?? 'Aktif').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama': nama.trim(),
      'nik': nik.trim(),
      'jabatan': jabatan.trim(),
      'no hp': noHp.trim(),
      'status': status,
    };
  }

  bool get isAktif => status.toLowerCase() == 'aktif';

  Employee copyWith({
    String? id,
    String? nama,
    String? nik,
    String? jabatan,
    String? noHp,
    String? status,
  }) {
    return Employee(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      nik: nik ?? this.nik,
      jabatan: jabatan ?? this.jabatan,
      noHp: noHp ?? this.noHp,
      status: status ?? this.status,
    );
  }
}
