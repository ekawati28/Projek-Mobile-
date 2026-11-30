import 'package:flutter/material.dart';
import '../../widgets/bottom_navbar_petugas.dart';
import '../../services/petugas/tugas_petugas_service.dart';

import 'dashboard_petugas.dart';
import 'tugas_petugas.dart';
import 'profil_petugas_page.dart';

class RiwayatPetugasPage extends StatefulWidget {
  const RiwayatPetugasPage({super.key});

  @override
  State<RiwayatPetugasPage> createState() => _RiwayatPetugasPageState();
}

class _RiwayatPetugasPageState extends State<RiwayatPetugasPage> {
  int _selectedTabIndex = 0; // 0: Semua, 1: Selesai, 2: Diproses
  int _selectedNavIndex = 2; // 2: Riwayat aktif
  final TextEditingController _searchController = TextEditingController();

  final TugasPetugasService _service = TugasPetugasService();

  List<Map<String, dynamic>> _riwayatData = [];

  bool _sedangMemuat = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muatRiwayat();
  }

  Future<void> _muatRiwayat() async {
    setState(() {
      _sedangMemuat = true;
      _error = null;
    });

    try {
      final data = await _service.getRiwayatTugas();

      if (!mounted) return;

      setState(() {
        _riwayatData = data;
        _sedangMemuat = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _sedangMemuat = false;
      });
    }
  }

  int get _jumlahSemua => _riwayatData.length;

  int get _jumlahSelesai => _riwayatData
      .where((item) => item['status'] == 'Selesai')
      .length;

  int get _jumlahDiproses => _riwayatData
      .where((item) => item['status'] == 'Diproses')
      .length;

  void _onNavbarTap(int index) {
    if (index == 2) return;

    Widget halamanTujuan;

    switch (index) {
      case 0:
        halamanTujuan = const DashboardPetugasPage();
        break;
      case 1:
        halamanTujuan = const TugasPetugas();
        break;
      case 3:
        halamanTujuan = const ProfilPetugasPage();
        break;
      default:
        return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => halamanTujuan,
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
    
  List<Map<String, dynamic>> get _filteredItems {
    return _riwayatData.where((item) {
      final status = item['status'];

      final matchesTab = _selectedTabIndex == 0 ||
          (_selectedTabIndex == 1 && status == 'Selesai') ||
          (_selectedTabIndex == 2 && status == 'Diproses');

      final query = _searchController.text.toLowerCase().trim();

      final matchesQuery = query.isEmpty ||
          item['kode'].toString().toLowerCase().contains(query) ||
          item['judul'].toString().toLowerCase().contains(query) ||
          item['lokasi'].toString().toLowerCase().contains(query);

      return matchesTab && matchesQuery;
    }).toList();
  }

  void _tampilkanDetailRiwayat(
    Map<String, dynamic> item,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailRiwayatPetugasPage(
          idLaporan: (item['id_laporan'] as num).toInt(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF1D4ED8);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                        onPressed: () {
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          }
                        },
                        icon: const Icon(Icons.arrow_back, color: Colors.black87),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Riwayat Tugas',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Arsip Penyelesaian Fasilitas',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCFCE7),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$_jumlahSelesai Tugas\nTuntas',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF15803D),
                            height: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Cari no tiket, lokasi, Kampus II',
                      hintStyle: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF94A3B8),
                      ),
                      prefixIcon: const Icon(
                        Icons.search,
                        size: 20,
                        color: Color(0xFF94A3B8),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: primaryBlue),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildTabChip(0, 'Semua ($_jumlahSemua)', primaryBlue),
                      const SizedBox(width: 8),
                      _buildTabChip(1, 'Selesai ($_jumlahSelesai)', primaryBlue),
                      const SizedBox(width: 8),
                      _buildTabChip(2, 'Diproses ($_jumlahDiproses)', primaryBlue),
                    ],
                  ),
                ],
              ),
            ),
            
            Expanded(
              child: _sedangMemuat
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF2563EB),
                      ),
                    )
                  : _error != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  color: Colors.red,
                                  size: 40,
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Gagal mengambil riwayat tugas',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _error!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 11),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: _muatRiwayat,
                                  child: const Text('Coba Lagi'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : _filteredItems.isEmpty
                          ? const Center(
                              child: Text(
                                'Belum ada riwayat tugas.',
                                style: TextStyle(
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _muatRiwayat,
                              child: ListView.separated(
                                padding: const EdgeInsets.all(16),
                                itemCount: _filteredItems.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final item = _filteredItems[index];
                                  final selesai = item['status'] == 'Selesai';

                                  return Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: const Color(0xFFE2E8F0),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              item['kode'].toString(),
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: primaryBlue,
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: selesai
                                                    ? const Color(0xFFDCFCE7)
                                                    : const Color(0xFFEDE9FE),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Text(
                                                item['status'].toString(),
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: selesai
                                                      ? const Color(0xFF15803D)
                                                      : const Color(0xFF7C3AED),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          item['judul'].toString(),
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black87,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.location_on_outlined,
                                              size: 14,
                                              color: Color(0xFFEF4444),
                                            ),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                item['lokasi'].toString(),
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  color: Color(0xFF64748B),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF8FAFC),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            item['catatan'].toString().isEmpty
                                                ? 'Tidak ada catatan penyelesaian.'
                                                : 'Catatan: ${item['catatan']}',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Color(0xFF475569),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                item['waktu'].toString(),
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  color: Color(0xFF94A3B8),
                                                ),
                                              ),
                                            ),
                                            InkWell(
                                              onTap: () {
                                                _tampilkanDetailRiwayat(item);
                                              },
                                              child: const Text(
                                                'Detail Riwayat >',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: primaryBlue,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavbarPetugas(
        currentIndex: 2,
        onTap: _onNavbarTap,
      ),
    );
  }

  Widget _buildTabChip(int index, String label, Color primaryBlue) {
    final active = _selectedTabIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedTabIndex = index),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? primaryBlue : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: active ? primaryBlue : const Color(0xFFE2E8F0),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: active ? Colors.white : const Color(0xFF475569),
            ),
          ),
        ),
      ),
    );
  }
}


class DetailRiwayatPetugasPage extends StatefulWidget {
  final int idLaporan;

  const DetailRiwayatPetugasPage({
    super.key,
    required this.idLaporan,
  });

  @override
  State<DetailRiwayatPetugasPage> createState() =>
      _DetailRiwayatPetugasPageState();
}

class _DetailRiwayatPetugasPageState
    extends State<DetailRiwayatPetugasPage> {
  final TugasPetugasService _service = TugasPetugasService();

  late Future<Map<String, dynamic>> _detailFuture;

  static const Color biru = Color(0xFF2563EB);
  static const Color hijau = Color(0xFF059669);
  static const Color teks = Color(0xFF172554);
  static const Color abu = Color(0xFF64748B);

  @override
  void initState() {
    super.initState();
    _detailFuture = _service.getDetailRiwayat(widget.idLaporan);
  }

  String _formatWaktu(dynamic value) {
    if (value == null) return 'Belum tersedia';

    final date = DateTime.tryParse(value.toString());
    if (date == null) return 'Belum tersedia';

    final local = date.toLocal();

    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr',
      'Mei', 'Jun', 'Jul', 'Agu',
      'Sep', 'Okt', 'Nov', 'Des',
    ];

    final jam = local.hour.toString().padLeft(2, '0');
    final menit = local.minute.toString().padLeft(2, '0');

    return '${local.day} ${bulan[local.month - 1]} '
        '${local.year}, $jam:$menit WIT';
  }

  Widget _bagianJudul(String judul, IconData ikon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(ikon, color: biru, size: 18),
          const SizedBox(width: 8),
          Text(
            judul,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: teks,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartu({
    required Widget child,
    Color warna = Colors.white,
    Color border = const Color(0xFFE2E8F0),
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: warna,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: border),
      ),
      child: child,
    );
  }

  Widget _barisInfo(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: abu,
              ),
            ),
          ),
          Expanded(
            child: Text(
              nilai,
              style: const TextStyle(
                fontSize: 11,
                color: teks,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fotoDokumentasi(
    String judul,
    dynamic url,
    dynamic waktu,
  ) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            judul,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: abu,
            ),
          ),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 125,
              width: double.infinity,
              color: const Color(0xFFE2E8F0),
              child: url == null
                  ? const Center(
                      child: Text(
                        'Foto tidak tersedia',
                        style: TextStyle(
                          fontSize: 10,
                          color: abu,
                        ),
                      ),
                    )
                  : Image.network(
                      url.toString(),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) {
                        return const Center(
                          child: Text(
                            'Foto gagal dimuat',
                            style: TextStyle(fontSize: 10),
                          ),
                        );
                      },
                    ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            _formatWaktu(waktu),
            style: const TextStyle(
              fontSize: 9,
              color: abu,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tahapan({
    required String judul,
    required String deskripsi,
    String? waktu,
    bool aktif = false,
    bool terakhir = false,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 22,
            child: Column(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: aktif ? hijau : const Color(0xFFCBD5E1),
                    shape: BoxShape.circle,
                  ),
                ),
                if (!terakhir)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: const Color(0xFFBBF7D0),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 17),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: aktif ? hijau : teks,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    deskripsi,
                    style: const TextStyle(
                      fontSize: 10,
                      color: abu,
                      height: 1.4,
                    ),
                  ),
                  if (waktu != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      waktu,
                      style: const TextStyle(
                        fontSize: 9,
                        color: abu,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _isiDetail(Map<String, dynamic> data) {
    final status = data['status'].toString();
    final selesai = status == 'Selesai';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // INFORMASI LAPORAN
        _kartu(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    data['kode'].toString(),
                    style: const TextStyle(
                      fontSize: 11,
                      color: biru,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  _labelStatus(status),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                data['judul'].toString(),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: teks,
                ),
              ),
              const Divider(height: 22),
              _barisInfo('Kategori:', data['kategori'].toString()),
              _barisInfo('Lokasi:', data['lokasi'].toString()),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // DESKRIPSI KELUHAN
        _kartu(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'DESKRIPSI KELUHAN:',
                style: TextStyle(
                  fontSize: 10,
                  color: abu,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                data['deskripsi'].toString(),
                style: const TextStyle(
                  fontSize: 12,
                  color: teks,
                  height: 1.5,
                ),
              ),
              const Divider(height: 22),
              _barisInfo(
                'Pelapor:',
                data['pelapor'].toString(),
              ),
              _barisInfo(
                'Status:',
                data['status'].toString(),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // AKTIVITAS PENANGANAN
        _kartu(
          warna: const Color(0xFFF0FDF4),
          border: const Color(0xFF86EFAC),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _bagianJudul(
                'AKTIVITAS PENANGANAN',
                Icons.build_outlined,
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: const Color(0xFFBBF7D0),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Catatan Penyelesaian Teknis:',
                      style: TextStyle(
                        fontSize: 10,
                        color: abu,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      data['catatan'].toString().trim().isEmpty
                          ? 'Tidak ada catatan teknis.'
                          : data['catatan'].toString(),
                      style: const TextStyle(
                        fontSize: 12,
                        color: teks,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Divider(height: 22),
                    _barisInfo(
                      'Waktu Selesai:',
                      _formatWaktu(data['waktu_selesai']),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'DOKUMENTASI PERBAIKAN:',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: abu,
                ),
              ),
              const SizedBox(height: 9),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fotoDokumentasi(
                    'SEBELUM',
                    data['foto_sebelum'],
                    data['waktu_foto_sebelum'],
                  ),
                  const SizedBox(width: 10),
                  _fotoDokumentasi(
                    'SESUDAH',
                    data['foto_sesudah'],
                    data['waktu_foto_sesudah'],
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // PETUGAS PENANGGUNG JAWAB
        _kartu(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'PETUGAS PENANGGUNG JAWAB:',
                style: TextStyle(
                  fontSize: 10,
                  color: abu,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const CircleAvatar(
                    radius: 20,
                    backgroundColor: biru,
                    child: Icon(
                      Icons.person,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      data['petugas'].toString(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: teks,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      selesai ? 'Tugas Tuntas' : 'Diproses',
                      style: const TextStyle(
                        fontSize: 9,
                        color: Color(0xFF15803D),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // LINIMASA STATUS
        _kartu(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _bagianJudul(
                'LINIMASA PERUBAHAN STATUS',
                Icons.verified_user_outlined,
              ),
              
              _tahapan(
                judul: '1. Diajukan',
                deskripsi: 'Laporan keluhan fasilitas diterima di sistem.',
                waktu: _formatWaktu(data['waktu_dibuat']),
                aktif: true,
              ),

              _tahapan(
                judul: '2. Diverifikasi',
                deskripsi: 'Laporan diverifikasi dan disetujui admin.',
                waktu: data['waktu_verifikasi'] == null
                    ? null
                    : _formatWaktu(data['waktu_verifikasi']),
                aktif: [
                  'Diverifikasi',
                  'Diproses',
                  'Selesai',
                ].contains(data['status']),
              ),

              _tahapan(
                judul: '3. Diproses',
                deskripsi: 'Petugas melakukan penanganan fasilitas.',
                waktu: data['waktu_mulai_diproses'] == null
                    ? null
                    : _formatWaktu(data['waktu_mulai_diproses']),
                aktif: [
                  'Diproses',
                  'Selesai',
                ].contains(data['status']),
              ),

              _tahapan(
                judul: '4. Selesai',
                deskripsi: 'Penanganan selesai dan laporan ditutup.',
                waktu: data['waktu_selesai'] == null
                    ? null
                    : _formatWaktu(data['waktu_selesai']),
                aktif: data['status'] == 'Selesai',
                terakhir: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _labelStatus(String status) {
    final selesai = status == 'Selesai';

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: selesai
            ? const Color(0xFFDCFCE7)
            : const Color(0xFFEDE9FE),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: selesai ? hijau : const Color(0xFF7C3AED),
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>>(
          future: _detailFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: biru),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 40,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Gagal memuat detail riwayat',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        snapshot.error.toString(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 11),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _detailFuture =
                                _service.getDetailRiwayat(
                              widget.idLaporan,
                            );
                          });
                        },
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final data = snapshot.data!;

            return Column(
              children: [
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(
                    16, 12, 16, 12,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Detail Riwayat',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: teks,
                              ),
                            ),
                            Text(
                              'No. Tiket: ${data['kode']}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: abu,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _labelStatus(
                        data['status'].toString(),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(14),
                    children: [
                      _isiDetail(data),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
