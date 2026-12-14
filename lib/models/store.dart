import 'placement.dart';

class Store {
  final String id;
  final String namaToko;
  final String alamat;
  final int kapasitas;
  final List<Placement> placements;

  Store({
    required this.id,
    required this.namaToko,
    required this.alamat,
    required this.kapasitas,
    this.placements = const [],
  });

  factory Store.fromJson(Map<String, dynamic> json) {
    final rawName =
        json['nama toko'] ?? json['nama_toko'] ?? json['namaToko'] ?? '';
    final rawCap = json['kapasitas'];
    int parsedCap = 0;
    if (rawCap is int) {
      parsedCap = rawCap;
    } else if (rawCap is double) {
      parsedCap = rawCap.toInt();
    } else if (rawCap != null) {
      parsedCap = int.tryParse(rawCap.toString()) ?? 0;
    }

    final rawPlacements =
        json['placements'] ?? json['penempatan'] ?? json['karyawan_ditempatkan'];
    final parsedPlacements = <Placement>[];
    if (rawPlacements is List) {
      for (final item in rawPlacements) {
        if (item is Map<String, dynamic>) {
          parsedPlacements.add(Placement.fromJson(item));
        } else if (item is Map) {
          parsedPlacements.add(
            Placement.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return Store(
      id: (json['id'] ?? '').toString(),
      namaToko: rawName.toString(),
      alamat: (json['alamat'] ?? '').toString(),
      kapasitas: parsedCap,
      placements: parsedPlacements,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama toko': namaToko.trim(),
      'alamat': alamat.trim(),
      'kapasitas': kapasitas,
      'placements': placements.map((p) => p.toJson()).toList(),
    };
  }

  Store copyWith({
    String? id,
    String? namaToko,
    String? alamat,
    int? kapasitas,
    List<Placement>? placements,
  }) {
    return Store(
      id: id ?? this.id,
      namaToko: namaToko ?? this.namaToko,
      alamat: alamat ?? this.alamat,
      kapasitas: kapasitas ?? this.kapasitas,
      placements: placements ?? this.placements,
    );
  }
}
