import 'package:flutter/material.dart';
import '../models/employee.dart';
import '../models/placement.dart';
import '../models/store.dart';
import '../services/api_service.dart';
import '../widgets/state_widgets.dart';

class PlacementFormScreen extends StatefulWidget {
  const PlacementFormScreen({super.key});

  @override
  State<PlacementFormScreen> createState() => _PlacementFormScreenState();
}

class _PlacementFormScreenState extends State<PlacementFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();

  bool _isLoadingOptions = true;
  String? _loadError;
  bool _isSaving = false;

  List<Employee> _employees = [];
  List<Store> _stores = [];

  String? _selectedEmployeeId;
  String? _selectedStoreId;

  final TextEditingController _jabatanController = TextEditingController();
  final TextEditingController _tanggalMulaiController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tanggalMulaiController.text = _formatDate(DateTime.now());
    _loadOptions();
  }

  @override
  void dispose() {
    _jabatanController.dispose();
    _tanggalMulaiController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _loadOptions() async {
    setState(() {
      _isLoadingOptions = true;
      _loadError = null;
    });

    try {
      final results = await Future.wait([
        _apiService.getEmployees(),
        _apiService.getStores(),
      ]);

      if (!mounted) return;
      final employees = results[0] as List<Employee>;
      final stores = results[1] as List<Store>;

      setState(() {
        _employees = employees;
        _stores = stores;
        if (_employees.isNotEmpty) {
          _selectedEmployeeId = _employees.first.id;
          _jabatanController.text = _employees.first.jabatan;
        }
        if (_stores.isNotEmpty) {
          _selectedStoreId = _stores.first.id;
        }
        _isLoadingOptions = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = e.toString();
        _isLoadingOptions = false;
      });
    }
  }

  Future<void> _pickDate() async {
    final initial = DateTime.tryParse(_tanggalMulaiController.text.trim()) ??
        DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2015),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _tanggalMulaiController.text = _formatDate(picked);
      });
    }
  }

  Future<void> _submitPlacement() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedEmployeeId == null || _selectedStoreId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih karyawan dan toko terlebih dahulu.')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final placement = Placement(
      id: '',
      employeeId: _selectedEmployeeId!,
      storeId: _selectedStoreId!,
      jabatan: _jabatanController.text.trim(),
      tanggalMulai: _tanggalMulaiController.text.trim(),
    );

    try {
      await _apiService.createPlacement(placement);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Penempatan karyawan berhasil disimpan.')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan penempatan: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Form Penempatan Karyawan'),
      ),
      body: _isLoadingOptions
          ? const LoadingStateView(message: 'Memuat data karyawan & toko...')
          : _loadError != null
              ? ErrorStateView(message: _loadError!, onRetry: _loadOptions)
              : (_employees.isEmpty || _stores.isEmpty)
                  ? EmptyStateView(
                      icon: Icons.warning_amber_rounded,
                      title: 'Data Belum Lengkap',
                      subtitle:
                          'Pastikan minimal sudah ada 1 data karyawan dan 1 data toko sebelum membuat penempatan.',
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            DropdownButtonFormField<String>(
                              value: _selectedEmployeeId,
                              decoration: const InputDecoration(
                                labelText: 'Pilih Karyawan *',
                                prefixIcon: Icon(Icons.person_outline),
                                border: OutlineInputBorder(),
                              ),
                              items: _employees
                                  .map(
                                    (emp) => DropdownMenuItem<String>(
                                      value: emp.id,
                                      child: Text(
                                        '${emp.nama} (${emp.jabatan})',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                setState(() {
                                  _selectedEmployeeId = val;
                                  final matched = _employees.where(
                                    (e) => e.id == val,
                                  );
                                  if (matched.isNotEmpty &&
                                      _jabatanController.text.trim().isEmpty) {
                                    _jabatanController.text =
                                        matched.first.jabatan;
                                  }
                                });
                              },
                              validator: (val) =>
                                  val == null ? 'Karyawan wajib dipilih' : null,
                            ),
                            const SizedBox(height: 14),
                            DropdownButtonFormField<String>(
                              value: _selectedStoreId,
                              decoration: const InputDecoration(
                                labelText: 'Pilih Toko Penempatan *',
                                prefixIcon: Icon(Icons.storefront_outlined),
                                border: OutlineInputBorder(),
                              ),
                              items: _stores
                                  .map(
                                    (st) => DropdownMenuItem<String>(
                                      value: st.id,
                                      child: Text(
                                        st.namaToko,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                setState(() => _selectedStoreId = val);
                              },
                              validator: (val) =>
                                  val == null ? 'Toko wajib dipilih' : null,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _jabatanController,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'Jabatan Penempatan *',
                                hintText: 'Contoh: Kasir / Kepala Toko',
                                prefixIcon: Icon(Icons.badge_outlined),
                                border: OutlineInputBorder(),
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Jabatan wajib diisi';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _tanggalMulaiController,
                              readOnly: true,
                              onTap: _pickDate,
                              decoration: InputDecoration(
                                labelText: 'Tanggal Mulai (YYYY-MM-DD) *',
                                prefixIcon: const Icon(Icons.calendar_today),
                                suffixIcon: IconButton(
                                  icon: const Icon(Icons.edit_calendar),
                                  onPressed: _pickDate,
                                ),
                                border: const OutlineInputBorder(),
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Tanggal mulai wajib diisi';
                                }
                                final regex = RegExp(r'^\d{4}-\d{2}-\d{2}$');
                                if (!regex.hasMatch(val.trim())) {
                                  return 'Gunakan format YYYY-MM-DD';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 24),
                            FilledButton.icon(
                              onPressed: _isSaving ? null : _submitPlacement,
                              icon: _isSaving
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.check_circle_outline),
                              label: Text(
                                _isSaving
                                    ? 'Menyimpan...'
                                    : 'Simpan Penempatan',
                              ),
                              style: FilledButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
    );
  }
}
