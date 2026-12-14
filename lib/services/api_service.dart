import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/employee.dart';
import '../models/placement.dart';
import '../models/store.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiService {
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Map<String, String> get _headers => {
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
      };

  Future<List<dynamic>> _getList(String url) async {
    try {
      final response = await _client
          .get(Uri.parse(url), headers: _headers)
          .timeout(ApiConfig.timeoutDuration);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.trim().isEmpty) return [];
        final decoded = jsonDecode(response.body);
        if (decoded is List) return decoded;
        throw ApiException('Format respons tidak sesuai (diharapkan List).');
      } else {
        throw ApiException(
          'Gagal memuat data (Kode: ${response.statusCode})',
          statusCode: response.statusCode,
        );
      }
    } on TimeoutException {
      throw ApiException('Koneksi ke server melebihi batas waktu.');
    } on http.ClientException {
      throw ApiException(
        'Tidak dapat terhubung ke internet atau server MockAPI.',
      );
    } on FormatException {
      throw ApiException('Gagal memproses data JSON dari server.');
    }
  }

  Future<Map<String, dynamic>> _postItem(
    String url,
    Map<String, dynamic> payload,
  ) async {
    try {
      final response = await _client
          .post(
            Uri.parse(url),
            headers: _headers,
            body: jsonEncode(payload),
          )
          .timeout(ApiConfig.timeoutDuration);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.trim().isEmpty) return payload;
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) return decoded;
        return payload;
      } else {
        throw ApiException(
          'Gagal menyimpan data (Kode: ${response.statusCode})',
          statusCode: response.statusCode,
        );
      }
    } on TimeoutException {
      throw ApiException('Waktu permintaan habis saat menyimpan data.');
    } on http.ClientException {
      throw ApiException('Gagal terhubung ke server saat menyimpan data.');
    } on FormatException {
      throw ApiException('Gagal memproses respons JSON dari server.');
    }
  }

  Future<Map<String, dynamic>> _putItem(
    String url,
    Map<String, dynamic> payload,
  ) async {
    try {
      final response = await _client
          .put(
            Uri.parse(url),
            headers: _headers,
            body: jsonEncode(payload),
          )
          .timeout(ApiConfig.timeoutDuration);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.trim().isEmpty) return payload;
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) return decoded;
        return payload;
      } else {
        throw ApiException(
          'Gagal memperbarui data (Kode: ${response.statusCode})',
          statusCode: response.statusCode,
        );
      }
    } on TimeoutException {
      throw ApiException('Waktu permintaan habis saat memperbarui data.');
    } on http.ClientException {
      throw ApiException('Gagal terhubung ke server saat memperbarui data.');
    } on FormatException {
      throw ApiException('Gagal memproses respons JSON dari server.');
    }
  }

  Future<void> _deleteItem(String url) async {
    try {
      final response = await _client
          .delete(Uri.parse(url), headers: _headers)
          .timeout(ApiConfig.timeoutDuration);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          'Gagal menghapus data (Kode: ${response.statusCode})',
          statusCode: response.statusCode,
        );
      }
    } on TimeoutException {
      throw ApiException('Waktu permintaan habis saat menghapus data.');
    } on http.ClientException {
      throw ApiException('Gagal terhubung ke server saat menghapus data.');
    }
  }

  // ================= EMPLOYEES (/employees) =================

  Future<List<Employee>> getEmployees() async {
    final list = await _getList(ApiConfig.employeesEndpoint);
    return list
        .whereType<Map<String, dynamic>>()
        .map(Employee.fromJson)
        .toList();
  }

  Future<Employee> createEmployee(Employee employee) async {
    final created = await _postItem(
      ApiConfig.employeesEndpoint,
      employee.toJson(),
    );
    return Employee.fromJson(created);
  }

  Future<Employee> updateEmployee(Employee employee) async {
    final updated = await _putItem(
      '${ApiConfig.employeesEndpoint}/${employee.id}',
      employee.toJson(),
    );
    return Employee.fromJson(updated);
  }

  Future<void> deleteEmployee(String id) async {
    await _deleteItem('${ApiConfig.employeesEndpoint}/$id');
  }

  // ================= STORES (/stores) =================

  Future<List<Store>> getStores() async {
    final list = await _getList(ApiConfig.storesEndpoint);
    return list.whereType<Map<String, dynamic>>().map(Store.fromJson).toList();
  }

  Future<Store> createStore(Store store) async {
    final created = await _postItem(
      ApiConfig.storesEndpoint,
      store.toJson(),
    );
    return Store.fromJson(created);
  }

  Future<Store> updateStore(Store store) async {
    final updated = await _putItem(
      '${ApiConfig.storesEndpoint}/${store.id}',
      store.toJson(),
    );
    return Store.fromJson(updated);
  }

  Future<void> deleteStore(String id) async {
    await _deleteItem('${ApiConfig.storesEndpoint}/$id');
  }

  // ================= PLACEMENTS (Disimpan di dalam /stores) =================

  Future<List<Placement>> getPlacements() async {
    final stores = await getStores();
    final allPlacements = <Placement>[];
    for (final store in stores) {
      for (final p in store.placements) {
        allPlacements.add(
          Placement(
            id: p.id.isNotEmpty
                ? p.id
                : '${store.id}_${p.employeeId}_${p.tanggalMulai}',
            employeeId: p.employeeId,
            storeId: p.storeId.isNotEmpty ? p.storeId : store.id,
            jabatan: p.jabatan,
            tanggalMulai: p.tanggalMulai,
          ),
        );
      }
    }
    return allPlacements;
  }

  Future<Placement> createPlacement(Placement placement) async {
    final stores = await getStores();
    final targetStore = stores.firstWhere(
      (s) => s.id == placement.storeId,
      orElse: () => throw ApiException('Toko tujuan tidak ditemukan.'),
    );

    final newId = DateTime.now().millisecondsSinceEpoch.toString();
    final newPlacement = Placement(
      id: newId,
      employeeId: placement.employeeId,
      storeId: targetStore.id,
      jabatan: placement.jabatan,
      tanggalMulai: placement.tanggalMulai,
    );

    final updatedStore = targetStore.copyWith(
      placements: [...targetStore.placements, newPlacement],
    );
    await updateStore(updatedStore);
    return newPlacement;
  }

  Future<void> deletePlacement(Placement placement) async {
    final stores = await getStores();
    final targetStore = stores.firstWhere(
      (s) => s.id == placement.storeId,
      orElse: () => throw ApiException('Toko penempatan tidak ditemukan.'),
    );

    final remaining = targetStore.placements.where((p) {
      final pId = p.id.isNotEmpty
          ? p.id
          : '${targetStore.id}_${p.employeeId}_${p.tanggalMulai}';
      return pId != placement.id;
    }).toList();

    final updatedStore = targetStore.copyWith(placements: remaining);
    await updateStore(updatedStore);
  }
}
