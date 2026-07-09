import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'main.dart';

class FormPendaftaranPage extends StatefulWidget {
  final Map? dataEdit;
  const FormPendaftaranPage({super.key, this.dataEdit});

  @override
  State<FormPendaftaranPage> createState() => _FormPendaftaranPageState();
}

class _FormPendaftaranPageState extends State<FormPendaftaranPage> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _usia = TextEditingController();
  final _tglLahir = TextEditingController();

  String _jenisKelamin = 'Laki-Laki';
  String _status = 'Lajang';
  bool _isSaving = false;

  List<dynamic> _listProvinsi = [];
  List<dynamic> _listKabupaten = [];
  List<dynamic> _listKecamatan = [];

  String? _provinsiId;
  String? _provinsiNama;
  String? _kabupatenId;
  String? _kabupatenNama;
  String? _kecamatanId;
  String? _kecamatanNama;

  bool _isLoadingProvinsi = false;
  bool _isLoadingKabupaten = false;
  bool _isLoadingKecamatan = false;

  final Map<String, bool> _hobi = {
    'Berenang': false,
    'Sepak Bola': false,
    'Bulu Tangkis': false,
    'Ngoding': false,
  };

  @override
  void initState() {
    super.initState();
    _fetchProvinsi();

    if (widget.dataEdit != null) {
      _nama.text = widget.dataEdit!['nama'] ?? '';

      String emailBawaan = widget.dataEdit!['email'] ?? '';
      if (emailBawaan.endsWith('@gmail.com')) {
        _email.text = emailBawaan.replaceAll('@gmail.com', '');
      } else {
        _email.text = emailBawaan;
      }

      _usia.text = widget.dataEdit!['usia']?.toString() ?? '';
      _tglLahir.text = widget.dataEdit!['tanggal_lahir'] ?? '';
      _jenisKelamin = widget.dataEdit!['jenis_kelamin'] ?? 'Laki-Laki';
      _status = widget.dataEdit!['status'] ?? 'Lajang';

      if (widget.dataEdit!['hobi'] != null) {
        String hobiString = widget.dataEdit!['hobi'];
        List<String> hobiList = hobiString.split(', ');
        for (var h in hobiList) {
          if (_hobi.containsKey(h)) _hobi[h] = true;
        }
      }
    }
  }

  Future<void> _fetchProvinsi() async {
    setState(() => _isLoadingProvinsi = true);
    try {
      final response = await http.get(
        Uri.parse(
          'https://emsifa.github.io/api-wilayah-indonesia/api/provinces.json',
        ),
      );
      if (response.statusCode == 200) {
        setState(() => _listProvinsi = json.decode(response.body));
      }
    } catch (e) {
      debugPrint("Error Provinsi: $e");
    } finally {
      setState(() => _isLoadingProvinsi = false);
    }
  }

  Future<void> _fetchKabupaten(String provId) async {
    setState(() => _isLoadingKabupaten = true);
    try {
      final response = await http.get(
        Uri.parse(
          'https://emsifa.github.io/api-wilayah-indonesia/api/regencies/$provId.json',
        ),
      );
      if (response.statusCode == 200) {
        setState(() => _listKabupaten = json.decode(response.body));
      }
    } catch (e) {
      debugPrint("Error Kabupaten: $e");
    } finally {
      setState(() => _isLoadingKabupaten = false);
    }
  }

  Future<void> _fetchKecamatan(String kabId) async {
    setState(() => _isLoadingKecamatan = true);
    try {
      final response = await http.get(
        Uri.parse(
          'https://emsifa.github.io/api-wilayah-indonesia/api/districts/$kabId.json',
        ),
      );
      if (response.statusCode == 200) {
        setState(() => _listKecamatan = json.decode(response.body));
      }
    } catch (e) {
      debugPrint("Error Kecamatan: $e");
    } finally {
      setState(() => _isLoadingKecamatan = false);
    }
  }

  Future<void> _pilihTanggal() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
      firstDate: DateTime(1970),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.navy,
              onPrimary: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _tglLahir.text = picked.toString().split(' ')[0];
        _usia.text = (DateTime.now().year - picked.year).toString();
      });
    }
  }

  Future<void> simpan() async {
    if (!_formKey.currentState!.validate()) return;

    if (_provinsiNama == null ||
        _kabupatenNama == null ||
        _kecamatanNama == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilihan wilayah asal belum lengkap'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    List<String> hobiTerpilih = [];
    _hobi.forEach((key, value) {
      if (value) hobiTerpilih.add(key);
    });

    String emailInput = _email.text.trim();
    if (!emailInput.contains('@') && emailInput.isNotEmpty) {
      emailInput = '$emailInput@gmail.com';
    }

    String alamatLengkapGabungan =
        "Kec. $_kecamatanNama, $_kabupatenNama, Prov. $_provinsiNama";

    final payload = {
      'nama': _nama.text,
      'email': emailInput,
      'usia': int.tryParse(_usia.text) ?? 0,
      'tanggal_lahir': _tglLahir.text,
      'alamat': alamatLengkapGabungan,
      'jenis_kelamin': _jenisKelamin,
      'status': _status,
      'hobi': hobiTerpilih.join(', '),
    };

    try {
      http.Response response;
      if (widget.dataEdit == null) {
        response = await http.post(
          Uri.parse('http://127.0.0.1:8000/api/pendaftaran'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode(payload),
        );
      } else {
        final id = widget.dataEdit!['id'];
        response = await http.put(
          Uri.parse('http://127.0.0.1:8000/api/pendaftaran/$id'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode(payload),
        );
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Data berhasil disimpan'),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context, true);
        }
      }
    } catch (e) {
      debugPrint("Error Simpan: $e");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      // ==================== PERBAIKAN: APPBAR LEBIH KECIL / TIPIS ====================
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(
          42.0,
        ), // Dipangkas dari 56.0 ke 42.0
        child: AppBar(
          title: Text(
            widget.dataEdit == null ? 'Form Pendaftaran' : 'Ubah Data',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15, // Ukuran font disesuaikan agar proporsional
              letterSpacing: 0.1,
            ),
          ),
          centerTitle: true,
          backgroundColor: AppColors.navy,
          iconTheme: const IconThemeData(
            color: Colors.white,
            size: 18,
          ), // Icon back dikecilkan sedikit
          elevation: 0,
        ),
      ),
      // ==============================================================================
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildSectionCard(
                title: "Informasi Identitas",
                subtitle: "Masukkan nama lengkap dan identitas akun Anda",
                icon: Icons.badge_outlined,
                children: [
                  _buildInputField(_nama, 'Nama Lengkap', Icons.badge_outlined),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _email,
                    onChanged: (val) => setState(() {}),
                    style: const TextStyle(
                      fontSize: 14.5,
                      color: AppColors.textPrimary,
                    ),
                    decoration:
                        _buildInputStyle(
                          'Username',
                          Icons.alternate_email_rounded,
                        ).copyWith(
                          suffixText:
                              !_email.text.contains('@') &&
                                  _email.text.isNotEmpty
                              ? '@gmail.com'
                              : null,
                          suffixStyle: const TextStyle(
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                    validator: (val) =>
                        val!.isEmpty ? 'Username tidak boleh kosong' : null,
                  ),
                ],
              ),
              const SizedBox(height: 18),

              _buildSectionCard(
                title: "Kelahiran & Usia",
                subtitle: "Penentuan usia pendaftar dihitung secara otomatis",
                icon: Icons.calendar_today_outlined,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextFormField(
                          controller: _tglLahir,
                          readOnly: true,
                          onTap: _pilihTanggal,
                          style: const TextStyle(
                            fontSize: 14.5,
                            color: AppColors.textPrimary,
                          ),
                          decoration: _buildInputStyle(
                            'Tanggal Lahir',
                            Icons.calendar_month_outlined,
                          ),
                          validator: (val) =>
                              val!.isEmpty ? 'Pilih tanggal lahir' : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: _usia,
                          enabled: false,
                          style: const TextStyle(
                            fontSize: 14.5,
                            color: AppColors.textPrimary,
                          ),
                          decoration: _buildInputStyle(
                            'Usia',
                            Icons.timelapse_outlined,
                          ).copyWith(fillColor: const Color(0xFFEDF2F7)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),

              _buildSectionCard(
                title: "Alamat Domisili",
                subtitle: "Tentukan wilayah asal administrasi domisili Anda",
                icon: Icons.map_outlined,
                children: [
                  DropdownButtonFormField<String>(
                    value: _provinsiId,
                    isExpanded: true,
                    hint: const Text(
                      'Pilih Provinsi',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    style: const TextStyle(
                      fontSize: 14.5,
                      color: AppColors.textPrimary,
                    ),
                    decoration: _buildDropdownDecoration(),
                    items: _listProvinsi
                        .map(
                          (prov) => DropdownMenuItem(
                            value: prov['id'].toString(),
                            child: Text(prov['name']),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        var prov = _listProvinsi.firstWhere(
                          (p) => p['id'].toString() == val,
                        );
                        setState(() {
                          _provinsiId = val;
                          _provinsiNama = prov['name'];
                          _kabupatenId = null;
                          _kecamatanId = null;
                        });
                        _fetchKabupaten(val);
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    value: _kabupatenId,
                    isExpanded: true,
                    hint: Text(
                      _isLoadingKabupaten ? 'Memuat...' : 'Pilih Kabupaten',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    style: const TextStyle(
                      fontSize: 14.5,
                      color: AppColors.textPrimary,
                    ),
                    decoration: _buildDropdownDecoration(
                      isDisabled: _provinsiId == null,
                    ),
                    items: _listKabupaten
                        .map(
                          (kab) => DropdownMenuItem(
                            value: kab['id'].toString(),
                            child: Text(kab['name']),
                          ),
                        )
                        .toList(),
                    onChanged: _provinsiId == null
                        ? null
                        : (val) {
                            if (val != null) {
                              var kab = _listKabupaten.firstWhere(
                                (k) => k['id'].toString() == val,
                              );
                              setState(() {
                                _kabupatenId = val;
                                _kabupatenNama = kab['name'];
                                _kecamatanId = null;
                              });
                              _fetchKecamatan(val);
                            }
                          },
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    value: _kecamatanId,
                    isExpanded: true,
                    hint: Text(
                      _isLoadingKecamatan ? 'Memuat...' : 'Pilih Kecamatan',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    style: const TextStyle(
                      fontSize: 14.5,
                      color: AppColors.textPrimary,
                    ),
                    decoration: _buildDropdownDecoration(
                      isDisabled: _kabupatenId == null,
                    ),
                    items: _listKecamatan
                        .map(
                          (kec) => DropdownMenuItem(
                            value: kec['id'].toString(),
                            child: Text(kec['name']),
                          ),
                        )
                        .toList(),
                    onChanged: _kabupatenId == null
                        ? null
                        : (val) {
                            if (val != null) {
                              var kec = _listKecamatan.firstWhere(
                                (kc) => kc['id'].toString() == val,
                              );
                              setState(() {
                                _kecamatanId = val;
                                _kecamatanNama = kec['name'];
                              });
                            }
                          },
                  ),
                ],
              ),
              const SizedBox(height: 18),

              _buildSectionCard(
                title: "Karakteristik & Hobi",
                subtitle: "Lengkapi preferensi serta status personal pendaftar",
                icon: Icons.tune_rounded,
                children: [
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _buildRadio(
                            'Laki-Laki',
                            Icons.male_rounded,
                            AppColors.navy,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildRadio(
                            'Perempuan',
                            Icons.female_rounded,
                            AppColors.gold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    value: _status,
                    isExpanded: true,
                    style: const TextStyle(
                      fontSize: 14.5,
                      color: AppColors.textPrimary,
                    ),
                    decoration: _buildDropdownDecoration(),
                    items: ['Lajang', 'Menikah', 'Cerai']
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (val) => setState(() => _status = val!),
                  ),
                  const SizedBox(height: 16),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Hobi Pilihan',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _hobi.keys.map((h) => _buildChip(h)).toList(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 36),

              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: OutlinedButton(
                        onPressed: _isSaving
                            ? null
                            : () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textSecondary,
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Batal',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Container(
                      height: 52,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: const LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [AppColors.navy, AppColors.navyLight],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.navy.withOpacity(0.15),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: _isSaving ? null : simpan,
                        child: _isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : const Text(
                                'Simpan Data',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== CORE HELPER WIDGETS ====================

  Widget _buildSectionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withOpacity(0.03),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.navy.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 18, color: AppColors.navy),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15.5,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(color: Color(0xFFF1F5F9), height: 32, thickness: 1),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInputField(
    TextEditingController controller,
    String label,
    IconData icon,
  ) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(fontSize: 14.5, color: AppColors.textPrimary),
      decoration: _buildInputStyle(label, icon),
      validator: (val) => val!.isEmpty ? '$label tidak boleh kosong' : null,
    );
  }

  InputDecoration _buildInputStyle(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 13.5,
      ),
      prefixIcon: Icon(icon, size: 19, color: AppColors.textSecondary),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.navy, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.error, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
    );
  }

  InputDecoration _buildDropdownDecoration({bool isDisabled = false}) {
    return InputDecoration(
      filled: true,
      fillColor: isDisabled ? const Color(0xFFEDF2F7) : const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.navy, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.error, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
    );
  }

  Widget _buildRadio(String value, IconData icon, Color activeColor) {
    bool isSelected = _jenisKelamin == value;
    return GestureDetector(
      onTap: () => setState(() => _jenisKelamin = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor.withOpacity(0.06)
              : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? activeColor : const Color(0xFFE2E8F0),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? activeColor : AppColors.textSecondary,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              value,
              style: TextStyle(
                color: isSelected ? activeColor : AppColors.textPrimary,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChip(String label) {
    bool isSelected = _hobi[label]!;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          color: isSelected ? AppColors.navy : AppColors.textPrimary,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
      selected: isSelected,
      selectedColor: AppColors.navy.withOpacity(0.08),
      checkmarkColor: AppColors.navy,
      backgroundColor: const Color(0xFFF8FAFC),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? AppColors.navy : const Color(0xFFE2E8F0),
          width: isSelected ? 1.5 : 1,
        ),
      ),
      onSelected: (val) => setState(() => _hobi[label] = val),
    );
  }
}
