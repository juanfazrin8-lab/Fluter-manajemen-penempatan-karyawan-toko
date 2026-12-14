import 'package:flutter/material.dart';
import '../models/employee.dart';
import '../models/placement.dart';
import '../models/store.dart';
import '../services/api_service.dart';
import '../widgets/state_widgets.dart';
import 'store_form_screen.dart';

class StoreDetailScreen extends StatefulWidget {
  final Store store;

  const StoreDetailScreen({super.key, required this.store});

  @override
  State<StoreDetailScreen> createState() => _StoreDetailScreenState();
}

class _StoreDetailScreenState extends State<StoreDetailScreen> {
  final ApiService _apiService = ApiService();

  late Store _store;
  bool _isLoading = true;
  bool _hasChanged = false;
  List<Placement> _storePlacements = [];
  Map<String, Employee> _employeeMap = {};

  @override
  void initState() {
    super.initState();
    _store = widget.store;
    _loadStoreDetails();
  }

  Future<void> _loadStoreDetails() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        _apiService.getEmployees(),
        _apiService.getStores(),
      ]);

      final allEmployees = results[0] as List<Employee>;
      final allStores = results[1] as List<Store>;

      final updatedStore = allStores.firstWhere(
        (s) => s.id == _store.id,
        orElse: () => _store,
      );

      if (!mounted) return;
      setState(() {
        _store = updatedStore;
        _storePlacements = updatedStore.placements;
        _employeeMap = {for (final e in allEmployees) e.id: e};
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.pop(context, _hasChanged);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_store.namaToko),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context, _hasChanged),
          ),
          actions: [
            IconButton(
              tooltip: 'Edit Toko',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                final updated = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => StoreFormScreen(store: _store),
                  ),
                );
                if (updated == true) {
                  _hasChanged = true;
                  _loadStoreDetails();
                }
              },
            ),
          ],
        ),
        body: _isLoading
            ? const LoadingStateView(message: 'Memuat detail toko...')
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _store.namaToko,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.location_on_outlined, size: 20),
                              const SizedBox(width: 8),
                              Expanded(child: Text(_store.alamat)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(Icons.groups_outlined, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'Kapasitas: ${_store.kapasitas} karyawan '
                                '(Terisi: ${_storePlacements.length})',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Karyawan Ditempatkan (${_storePlacements.length})',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  if (_storePlacements.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(18),
                        child: Text(
                          'Belum ada karyawan yang ditempatkan di toko ini.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  else
                    ..._storePlacements.map((p) {
                      final emp = _employeeMap[p.employeeId];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.person_outline),
                          ),
                          title: Text(emp?.nama ?? 'Karyawan #${p.employeeId}'),
                          subtitle: Text('Jabatan: ${p.jabatan}'),
                          trailing: Text(p.tanggalMulai),
                        ),
                      );
                    }),
                ],
              ),
      ),
    );
  }
}
