import 'package:flutter/material.dart';
import '../models/employee.dart';
import '../models/placement.dart';
import '../models/store.dart';
import '../services/api_service.dart';
import '../widgets/state_widgets.dart';
import 'placement_form_screen.dart';

class PlacementListScreen extends StatefulWidget {
  const PlacementListScreen({super.key});

  @override
  State<PlacementListScreen> createState() => _PlacementListScreenState();
}

class _PlacementListScreenState extends State<PlacementListScreen> {
  final ApiService _apiService = ApiService();

  bool _isLoading = true;
  String? _errorMessage;

  List<Placement> _placements = [];
  Map<String, Employee> _employeeById = {};
  Map<String, Store> _storeById = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        _apiService.getEmployees(),
        _apiService.getStores(),
      ]);

      final employees = results[0] as List<Employee>;
      final stores = results[1] as List<Store>;

      final placements = <Placement>[];
      for (final st in stores) {
        for (final p in st.placements) {
          placements.add(
            Placement(
              id: p.id.isNotEmpty
                  ? p.id
                  : '${st.id}_${p.employeeId}_${p.tanggalMulai}',
              employeeId: p.employeeId,
              storeId: p.storeId.isNotEmpty ? p.storeId : st.id,
              jabatan: p.jabatan,
              tanggalMulai: p.tanggalMulai,
            ),
          );
        }
      }

      if (!mounted) return;
      setState(() {
        _placements = placements;
        _employeeById = {for (final e in employees) e.id: e};
        _storeById = {for (final s in stores) s.id: s};
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _openCreatePlacement() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const PlacementFormScreen(),
      ),
    );
    if (created == true) {
      _loadData();
    }
  }

  Future<void> _deletePlacement(Placement placement) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Penempatan'),
        content: const Text(
          'Apakah Anda yakin ingin menghapus data penempatan ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _apiService.deletePlacement(placement);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data penempatan berhasil dihapus.')),
      );
      _loadData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus penempatan: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Penempatan'),
        actions: [
          IconButton(
            onPressed: _loadData,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Muat Ulang',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreatePlacement,
        icon: const Icon(Icons.add_task_rounded),
        label: const Text('Tempatkan'),
      ),
      body: _isLoading
          ? const LoadingStateView(message: 'Memuat riwayat penempatan...')
          : _errorMessage != null
              ? ErrorStateView(
                  message: _errorMessage!,
                  onRetry: _loadData,
                )
              : _placements.isEmpty
                  ? EmptyStateView(
                      icon: Icons.assignment_ind_outlined,
                      title: 'Belum Ada Penempatan',
                      subtitle:
                          'Tempatkan karyawan ke cabang toko melalui tombol di bawah.',
                      actionLabel: 'Buat Penempatan',
                      onAction: _openCreatePlacement,
                    )
                  : RefreshIndicator(
                      onRefresh: _loadData,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                        itemCount: _placements.length,
                        itemBuilder: (context, index) {
                          final p = _placements[index];
                          final emp = _employeeById[p.employeeId];
                          final store = _storeById[p.storeId];

                          final empName =
                              emp?.nama ?? 'Karyawan (ID: ${p.employeeId})';
                          final storeName =
                              store?.namaToko ?? 'Toko (ID: ${p.storeId})';

                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              leading: CircleAvatar(
                                backgroundColor: Theme.of(context)
                                    .colorScheme
                                    .primaryContainer,
                                child: Icon(
                                  Icons.store_mall_directory_outlined,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                              title: Text(
                                empName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 3),
                                  Text('Toko: $storeName'),
                                  Text('Jabatan: ${p.jabatan}'),
                                  Text(
                                    'Mulai: ${p.tanggalMulai}',
                                    style: TextStyle(
                                      color: Colors.grey[700],
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              trailing: IconButton(
                                tooltip: 'Hapus Penempatan',
                                icon: Icon(
                                  Icons.delete_outline,
                                  color: Theme.of(context).colorScheme.error,
                                ),
                                onPressed: () => _deletePlacement(p),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
