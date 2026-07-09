import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'form_pendaftaran.dart';
import 'main.dart'; // Mengimpor AppColors agar warna sinkron dengan seluruh aplikasi

class HalamanLog extends StatefulWidget {
  const HalamanLog({super.key});

  @override
  State<HalamanLog> createState() => _HalamanLogState();
}

class _HalamanLogState extends State<HalamanLog>
    with SingleTickerProviderStateMixin {
  List _dataMaster = [];
  List _dataFiltered = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String _selectedFilterGender = 'Semua';

  int _totalPendaftar = 0;
  int _totalLaki = 0;
  int _totalPerempuan = 0;

  late final AnimationController _refreshSpinController;

  @override
  void initState() {
    super.initState();
    _refreshSpinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    fetchData();
  }

  @override
  void dispose() {
    _refreshSpinController.dispose();
    super.dispose();
  }

  Future<void> fetchData() async {
    setState(() => _isLoading = true);
    _refreshSpinController.forward(from: 0);
    try {
      final response = await http.get(
        Uri.parse('http://127.0.0.1:8000/api/pendaftaran'),
      );
      if (response.statusCode == 200) {
        final decodedData = json.decode(response.body);
        setState(() {
          _dataMaster = decodedData is List ? decodedData : [];
          _applyFilterAndSearch();
        });
      }
    } catch (e) {
      debugPrint("Error API: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _applyFilterAndSearch() {
    List hasil = _dataMaster;

    _totalPendaftar = _dataMaster.length;
    _totalLaki = _dataMaster
        .where((e) => e['jenis_kelamin'] == 'Laki-Laki')
        .length;
    _totalPerempuan = _dataMaster
        .where((e) => e['jenis_kelamin'] == 'Perempuan')
        .length;

    if (_selectedFilterGender != 'Semua') {
      hasil = hasil
          .where((e) => e['jenis_kelamin'] == _selectedFilterGender)
          .toList();
    }

    if (_searchQuery.isNotEmpty) {
      hasil = hasil.where((e) {
        final nama = (e['nama'] ?? '').toString().toLowerCase();
        final alamat = (e['alamat'] ?? '').toString().toLowerCase();
        final hobi = (e['hobi'] ?? '').toString().toLowerCase();
        return nama.contains(_searchQuery) ||
            alamat.contains(_searchQuery) ||
            hobi.contains(_searchQuery);
      }).toList();
    }

    setState(() {
      _dataFiltered = hasil;
    });
  }

  Future<void> deleteData(dynamic id) async {
    try {
      final response = await http.delete(
        Uri.parse('http://127.0.0.1:8000/api/pendaftaran/$id'),
      );
      if (response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Satu rekaman data pendaftaran berhasil dihapus'),
              backgroundColor: AppColors.navy,
            ),
          );
        }
        fetchData();
      }
    } catch (e) {
      debugPrint("Error Delete: $e");
    }
  }

  String _getInisial(String? nama) {
    if (nama == null || nama.trim().isEmpty) return '?';
    final parts = nama.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  Color _getWarnaAvatar(String? nama) {
    const palet = [
      AppColors.navy,
      AppColors.navyLight,
      AppColors.gold,
      Color(0xFF5B8C6E),
      Color(0xFF6B7280),
    ];
    if (nama == null || nama.isEmpty) return palet[0];
    final idx = nama.codeUnits.fold<int>(0, (a, b) => a + b) % palet.length;
    return palet[idx];
  }

  @override
  Widget build(BuildContext context) {
    double lakiPersen = _totalPendaftar == 0
        ? 0.0
        : (_totalLaki / _totalPendaftar);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        toolbarHeight: 50, // Memperpendek tinggi header agar lebih compact
        title: const Text(
          'Ringkasan Data Pendaftaran',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
            fontSize: 15.5, // Ukuran font header diperkecil agar proporsional
            letterSpacing: 0.1,
          ),
        ),
        centerTitle: true,
        backgroundColor: AppColors.navy,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Muat ulang data',
            iconSize: 20, // Ukuran icon refresh diperkecil sedikit
            icon: RotationTransition(
              turns: _refreshSpinController,
              child: const Icon(Icons.refresh_rounded, color: Colors.white),
            ),
            onPressed: fetchData,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // Kartu Statistik: Grafik Bundar & Deskripsi Kanan
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AppColors.navy.withOpacity(0.05),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                // Sisi Kiri: Grafik Bundar
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 80,
                      height: 80,
                      child: CircularProgressIndicator(
                        value: _totalPendaftar == 0 ? 0 : 1.0,
                        strokeWidth: 9,
                        backgroundColor: Colors.transparent,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.goldSoft,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 80,
                      height: 80,
                      child: CircularProgressIndicator(
                        value: lakiPersen,
                        strokeWidth: 9,
                        backgroundColor: Colors.transparent,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.navy,
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$_totalPendaftar',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(width: 24),

                // Sisi Kanan: Deskripsi
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Komposisi Gender',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildStatDescRow(
                        color: AppColors.navy,
                        label: 'Laki-Laki',
                        count: '$_totalLaki',
                        percentage: '${(lakiPersen * 100).toStringAsFixed(0)}%',
                      ),
                      const SizedBox(height: 6),
                      _buildStatDescRow(
                        color: AppColors.goldSoft,
                        label: 'Perempuan',
                        count: '$_totalPerempuan',
                        percentage:
                            '${((_totalPendaftar == 0 ? 0.0 : 1.0 - lakiPersen) * 100).toStringAsFixed(0)}%',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Bar Pencarian & Filter
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: TextField(
                      onChanged: (val) {
                        _searchQuery = val.toLowerCase();
                        _applyFilterAndSearch();
                      },
                      style: const TextStyle(fontSize: 13.5),
                      decoration: const InputDecoration(
                        hintText: 'Cari nama, wilayah, hobi...',
                        hintStyle: TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          size: 19,
                          color: AppColors.navy,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedFilterGender,
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: AppColors.navy,
                      ),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                      items: ['Semua', 'Laki-Laki', 'Perempuan']
                          .map(
                            (g) => DropdownMenuItem(value: g, child: Text(g)),
                          )
                          .toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedFilterGender = val!;
                          _applyFilterAndSearch();
                        });
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // List Tampilan Utama Data
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.navy,
                      strokeWidth: 2.5,
                    ),
                  )
                : _dataFiltered.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 46,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Data pendaftaran kosong',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13.5,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                    itemCount: _dataFiltered.length,
                    itemBuilder: (context, index) {
                      final item = _dataFiltered[index];
                      final String nama = item['nama'] ?? '-';
                      final Color warnaAvatar = _getWarnaAvatar(item['nama']);

                      return _AnimatedListEntry(
                        index: index,
                        child: Dismissible(
                          key: Key(item['id'].toString()),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            padding: const EdgeInsets.only(right: 22),
                            alignment: Alignment.centerRight,
                            decoration: BoxDecoration(
                              color: AppColors.error,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Icon(
                              Icons.delete_sweep_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          onDismissed: (direction) => deleteData(item['id']),
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: const Color(0xFFF1F5F9),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.navy.withOpacity(0.03),
                                  blurRadius: 16,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 42,
                                      height: 42,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: warnaAvatar.withOpacity(0.12),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: warnaAvatar.withOpacity(0.30),
                                        ),
                                      ),
                                      child: Text(
                                        _getInisial(item['nama']),
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                          color: warnaAvatar,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            nama,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 15.5,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            item['email'] ?? '-',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        InkWell(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          onTap: () async {
                                            bool? urusBalik =
                                                await Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        FormPendaftaranPage(
                                                          dataEdit: item,
                                                        ),
                                                  ),
                                                );
                                            if (urusBalik == true) fetchData();
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.all(7),
                                            decoration: BoxDecoration(
                                              color: AppColors.navy.withOpacity(
                                                0.08,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: const Icon(
                                              Icons.edit_outlined,
                                              size: 16,
                                              color: AppColors.navy,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        InkWell(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          onTap: () => deleteData(item['id']),
                                          child: Container(
                                            padding: const EdgeInsets.all(7),
                                            decoration: BoxDecoration(
                                              color: AppColors.error
                                                  .withOpacity(0.10),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: const Icon(
                                              Icons.delete_outline_rounded,
                                              size: 16,
                                              color: AppColors.error,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const Divider(
                                  color: Color(0xFFF8FAFC),
                                  height: 20,
                                ),
                                _buildItemRow(
                                  'Kelahiran',
                                  "${item['tanggal_lahir'] ?? '-'} (${item['usia'] ?? '-'} Tahun)",
                                ),
                                _buildItemRow(
                                  'Status',
                                  "${item['jenis_kelamin'] ?? '-'} / ${item['status'] ?? '-'}",
                                ),
                                _buildItemRow('Alamat', item['alamat'] ?? '-'),
                                _buildItemRow('Hobi', item['hobi'] ?? '-'),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.navy,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: () async {
          bool? urusBalik = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const FormPendaftaranPage(),
            ),
          );
          if (urusBalik == true) fetchData();
        },
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Tambah',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _buildStatDescRow({
    required Color color,
    required String label,
    required String count,
    required String percentage,
  }) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Text(
          '$count ($percentage)',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildItemRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
                fontSize: 12.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedListEntry extends StatefulWidget {
  final int index;
  final Widget child;
  const _AnimatedListEntry({required this.index, required this.child});

  @override
  State<_AnimatedListEntry> createState() => _AnimatedListEntryState();
}

class _AnimatedListEntryState extends State<_AnimatedListEntry>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    final delay = Duration(milliseconds: 30 * (widget.index % 8));
    Future.delayed(delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
