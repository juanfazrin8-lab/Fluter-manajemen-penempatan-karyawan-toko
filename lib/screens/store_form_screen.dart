import 'package:flutter/material.dart';
import '../models/store.dart';
import '../services/api_service.dart';

class StoreFormScreen extends StatefulWidget {
  final Store? store;

  const StoreFormScreen({super.key, this.store});

  @override
  State<StoreFormScreen> createState() => _StoreFormScreenState();
}

class _StoreFormScreenState extends State<StoreFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();

  late final TextEditingController _namaTokoController;
  late final TextEditingController _alamatController;
  late final TextEditingController _kapasitasController;

  bool _isSaving = false;

  bool get _isEditMode => widget.store != null;

  @override
  void initState() {
    super.initState();
    final st = widget.store;
    _namaTokoController = TextEditingController(text: st?.namaToko ?? '');
    _alamatController = TextEditingController(text: st?.alamat ?? '');
    _kapasitasController = TextEditingController(
      text: st != null ? st.kapasitas.toString() : '',
    );
  }

  @override
  void dispose() {
    _namaTokoController.dispose();
    _alamatController.dispose();
    _kapasitasController.dispose();
    super.dispose();
  }

  Future<void> _saveStore() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final kapasitas = int.parse(_kapasitasController.text.trim());
    final payload = Store(
      id: widget.store?.id ?? '',
      namaToko: _namaTokoController.text.trim(),
      alamat: _alamatController.text.trim(),
      kapasitas: kapasitas,
    );

    try {
      if (_isEditMode) {
        await _apiService.updateStore(payload);
      } else {
        await _apiService.createStore(payload);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditMode
                ? 'Informasi toko berhasil diperbarui.'
                : 'Toko baru berhasil ditambahkan.',
          ),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan toko: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Toko' : 'Tambah Toko'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _namaTokoController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama Toko *',
                  hintText: 'Contoh: AturToko Cabang Sudirman',
                  prefixIcon: Icon(Icons.storefront_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Nama toko wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _alamatController,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Alamat Toko *',
                  hintText: 'Contoh: Jl. Jend. Sudirman No. 45, Jakarta',
                  prefixIcon: Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Alamat toko wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _kapasitasController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Kapasitas Karyawan *',
                  hintText: 'Contoh: 15',
                  prefixIcon: Icon(Icons.groups_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Kapasitas wajib diisi';
                  }
                  final parsed = int.tryParse(val.trim());
                  if (parsed == null || parsed <= 0) {
                    return 'Kapasitas harus berupa angka lebih dari 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _isSaving ? null : _saveStore,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save_rounded),
                label: Text(
                  _isSaving
                      ? 'Menyimpan...'
                      : (_isEditMode ? 'Simpan Perubahan' : 'Simpan Toko'),
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
