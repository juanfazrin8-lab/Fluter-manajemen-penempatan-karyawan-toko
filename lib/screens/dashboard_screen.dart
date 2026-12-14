import 'package:flutter/material.dart';
import '../models/employee.dart';
import '../models/placement.dart';
import '../models/store.dart';
import '../services/api_service.dart';
import '../widgets/state_widgets.dart';
import 'placement_form_screen.dart';

class DashboardScreen extends StatefulWidget {
  final ValueChanged<int> onNavigateTab;

  const DashboardScreen({super.key, required this.onNavigateTab});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ApiService _apiService = ApiService();

  bool _isLoading = true;
  String? _errorMessage;

  List<Employee> _employees = [];
  List<Store> _stores = [];
  List<Placement> _placements = [];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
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
        _employees = employees;
        _stores = stores;
        _placements = placements;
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

  String _findEmployeeName(String employeeId) {
    for (final emp in _employees) {
      if (emp.id == employeeId) return emp.nama;
    }
    return 'Karyawan #$employeeId';
  }

  String _findStoreName(String storeId) {
    for (final st in _stores) {
      if (st.id == storeId) return st.namaToko;
    }
    return 'Toko #$storeId';
  }

  @override
  Widget build(BuildContext context) {
    final activeEmployees = _employees.where((e) => e.isAktif).length;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'AturToko',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              'Manajemen Penempatan Karyawan Toko',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh Data',
            onPressed: _loadDashboardData,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _isLoading
          ? const LoadingStateView(message: 'Memuat ringkasan data...')
          : _errorMessage != null
              ? ErrorStateView(
                  message: _errorMessage!,
                  onRetry: _loadDashboardData,
                )
              : RefreshIndicator(
                  onRefresh: _loadDashboardData,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Theme.of(context).colorScheme.primary,
                              Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withValues(alpha: 0.8),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Ringkasan Operasional',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Karyawan aktif: $activeEmployees dari ${_employees.length} orang',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            FilledButton.tonal(
                              onPressed: () async {
                                final created = await Navigator.push<bool>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const PlacementFormScreen(),
                                  ),
                                );
                                if (created == true) {
                                  _loadDashboardData();
                                }
                              },
                              child: const Text('+ Tempatkan'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _SummaryCard(
                              title: 'Karyawan',
                              count: _employees.length.toString(),
                              icon: Icons.people_rounded,
                              color: Colors.blue,
                              onTap: () => widget.onNavigateTab(1),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _SummaryCard(
                              title: 'Toko',
                              count: _stores.length.toString(),
                              icon: Icons.storefront_rounded,
                              color: Colors.teal,
                              onTap: () => widget.onNavigateTab(2),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _SummaryCard(
                              title: 'Penempatan',
                              count: _placements.length.toString(),
                              icon: Icons.assignment_ind_rounded,
                              color: Colors.indigo,
                              onTap: () => widget.onNavigateTab(3),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Penempatan Terbaru',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          TextButton(
                            onPressed: () => widget.onNavigateTab(3),
                            child: const Text('Lihat Semua'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (_placements.isEmpty)
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Text(
                              'Belum ada data penempatan karyawan.',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      else
                        ..._placements.reversed.take(5).map((p) {
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Theme.of(context)
                                    .colorScheme
                                    .primaryContainer,
                                child: Icon(
                                  Icons.work_outline_rounded,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                              title: Text(
                                _findEmployeeName(p.employeeId),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                '${_findStoreName(p.storeId)} • ${p.jabatan}',
                              ),
                              trailing: Text(
                                p.tanggalMulai,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String count;
  final IconData icon;
  final MaterialColor color;
  final VoidCallback onTap;

  const _SummaryCard({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Ink(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.shade50,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.shade100),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color.shade700, size: 26),
            const SizedBox(height: 10),
            Text(
              count,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color.shade900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
