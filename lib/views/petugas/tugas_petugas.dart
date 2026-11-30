import 'package:flutter/material.dart';
import 'detail_tugas_petugas.dart';
import '../../widgets/bottom_navbar_petugas.dart';
import 'dashboard_petugas.dart';
import 'riwayat_petugas_page.dart';
import 'profil_petugas_page.dart';
import '../../services/petugas/tugas_petugas_service.dart';

class TugasPetugas extends StatefulWidget {
  const TugasPetugas({super.key});

  @override
  State<TugasPetugas> createState() => _TugasPetugasState();
}

class _TugasPetugasState extends State<TugasPetugas> {
  int _selectedTab = 0;

  String _formatTanggal(dynamic waktu) {
    if (waktu == null) return '-';

    final tanggal = DateTime.tryParse(waktu.toString());
    if (tanggal == null) return waktu.toString();

    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr',
      'Mei', 'Jun', 'Jul', 'Agu',
      'Sep', 'Okt', 'Nov', 'Des',
    ];

    return '${tanggal.day} '
        '${bulan[tanggal.month - 1]} '
        '${tanggal.year}';
  }

  final TugasPetugasService _service = TugasPetugasService();

  List<Map<String, dynamic>> _semuaTugas = [];

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _muatTugas();
  }

  Future<void> _muatTugas() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await _service.getDaftarTugas();

      if (!mounted) return;

      setState(() {
        _semuaTugas = List<Map<String, dynamic>>.from(data);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });

      debugPrint('Gagal mengambil tugas petugas: $e');
    }
  }

  List<Map<String, dynamic>> get _tugasBaru {
    return _semuaTugas
        .where((tugas) => tugas['status'] == 'Diverifikasi')
        .toList();
  }

  List<Map<String, dynamic>> get _tugasDiproses {
    return _semuaTugas.where((tugas) => tugas['status'] == 'Diproses').toList();
  }

  void _onNavbarTap(int index) {
    if (index == 1) return;

    Widget halamanTujuan;

    switch (index) {
      case 0:
        halamanTujuan = const DashboardPetugasPage();
        break;
      case 2:
        halamanTujuan = const RiwayatPetugasPage();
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

  Future<void> _bukaDetail(Map<String, dynamic> tugas) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailTugasPetugas(tugas: tugas),
      ),
    );

    if (!mounted) return;

    await _muatTugas();
  }

  @override
  Widget build(BuildContext context) {
    final tugasBaru = _tugasBaru;
    final tugasDiproses = _tugasDiproses;
    final daftarTugas = _selectedTab == 0 ? tugasBaru : tugasDiproses;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildBackButton(),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Laporan Masuk',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Daftar penugasan perbaikan fasilitas',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        Text(
                          'Kampus III',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    _buildTab(
                      index: 0,
                      title: 'Tugas Baru',
                      jumlah: tugasBaru.length,
                    ),
                    _buildTab(
                      index: 1,
                      title: 'Sedang Diproses',
                      jumlah: tugasDiproses.length,
                    ),
                  ],
                ),
              ),
            ),
            Container(
              height: 1,
              color: const Color(0xFFE2E8F0),
            ),
            Expanded(
              child: Container(
                color: const Color(0xFFF8FAFC),
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF2563EB),
                        ),
                      )
                    : _errorMessage != null
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.error_outline,
                                    size: 42,
                                    color: Colors.red,
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Gagal Memuat Tugas',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _errorMessage!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton(
                                    onPressed: _muatTugas,
                                    child: const Text('Coba Lagi'),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _muatTugas,
                            child: daftarTugas.isEmpty
                                ? ListView(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    children: [
                                      SizedBox(
                                        height: 300,
                                        child: _buildEmptyState(),
                                      ),
                                    ],
                                  )
                                : ListView.builder(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    padding: const EdgeInsets.fromLTRB(
                                      16, 14, 16, 24,
                                    ),
                                    itemCount: daftarTugas.length,
                                    itemBuilder: (context, index) {
                                      return _buildTaskCard(
                                        daftarTugas[index],
                                      );
                                    },
                                  ),
                          ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavbarPetugas(
        currentIndex: 1,
        onTap: _onNavbarTap,
      ),
    );
  }

  Widget _buildBackButton() {
    return Container(
      width: 38,
      height: 38,
      decoration: const BoxDecoration(
        color: Color(0xFFF1F5F9),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        onPressed: () {
          Navigator.maybePop(context);
        },
        padding: EdgeInsets.zero,
        icon: const Icon(
          Icons.arrow_back_rounded,
          size: 19,
          color: Color(0xFF334155),
        ),
      ),
    );
  }

  Widget _buildTab({
    required int index,
    required String title,
    required int jumlah,
  }) {
    final bool aktif = _selectedTab == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTab = index;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
          decoration: BoxDecoration(
            color: aktif ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: aktif
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            '$title ($jumlah)',
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: aktif ? FontWeight.bold : FontWeight.w600,
              color: aktif ? const Color(0xFF2563EB) : const Color(0xFF64748B),
            ),
          ),
        ),
      ),
    );
  }
    
  Widget _buildTaskCard(Map<String, dynamic> tugas) {
    final String id = tugas['id']?.toString() ?? '-';
    final String status = tugas['status']?.toString() ?? 'Diajukan';
    final String judul = tugas['judul']?.toString() ?? 'Tanpa judul';
    final String lokasi = tugas['lokasi']?.toString() ?? '-';
    final String kategori = tugas['kategori']?.toString() ?? '-';
    final String tanggal = _formatTanggal(tugas['tanggal']);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _bukaDetail(tugas),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // BARIS 1: ID dan Status
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        id,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2563EB),
                        ),
                      ),
                    ),
                    _buildPill(
                      status,
                      _statusTextColor(status),
                      _statusBackgroundColor(status),
                    ),
                  ],
                ),

                const SizedBox(height: 9),

                // BARIS 2: Judul
                Text(
                  judul,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),

                const SizedBox(height: 11),

                // BARIS 3: Lokasi kiri, Kategori rata kanan
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoLine(
                        Icons.location_on_outlined,
                        lokasi,
                        iconColor: const Color(0xFFEF4444),
                      ),
                    ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.local_offer_outlined,
                              size: 14,
                              color: Color(0xFF94A3B8),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              kategori,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF475569),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 9),

                // BARIS 4: Waktu dan Detail
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoLine(
                        Icons.calendar_today_outlined,
                        tanggal,
                      ),
                    ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Text(
                              'Detail',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2563EB),
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 17,
                              color: Color(0xFF2563EB),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPill(String text, Color foreground, Color background) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.bold,
          color: foreground,
        ),
      ),
    );
  }

  Widget _buildInfoLine(
    IconData icon,
    String text, {
    Color iconColor = const Color(0xFF94A3B8),
  }) {
    return Row(
      children: [
        Icon(icon, size: 14, color: iconColor),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: Color(0xFF475569),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.assignment_outlined,
              size: 44,
              color: Color(0xFFCBD5E1),
            ),
            const SizedBox(height: 12),
            Text(
              _selectedTab == 0
                  ? 'Belum ada tugas baru.'
                  : 'Belum ada tugas yang sedang diproses.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _statusTextColor(String status) {
    switch (status) {
      case 'Diproses':
        return const Color(0xFF7C3AED);
      case 'Selesai':
        return const Color(0xFF15803D);
      default:
        return const Color(0xFFB45309);
    }
  }

  Color _statusBackgroundColor(String status) {
    switch (status) {
      case 'Diproses':
        return const Color(0xFFF5F3FF);
      case 'Selesai':
        return const Color(0xFFDCFCE7);
      default:
        return const Color(0xFFFEF3C7);
    }
  }
}
