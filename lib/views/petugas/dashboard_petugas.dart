import 'package:flutter/material.dart';
import '../../widgets/bottom_navbar_petugas.dart';
import '../../services/petugas/dashboard_petugas_service.dart';
import 'tugas_petugas.dart';
import 'detail_tugas_petugas.dart';
import 'profil_petugas_page.dart';
import 'riwayat_petugas_page.dart';
import 'notifikasi_petugas.dart';
import '../../services/petugas/notifikasi_service.dart';

class DashboardPetugasPage extends StatefulWidget {
  const DashboardPetugasPage({super.key});

  @override
  State<DashboardPetugasPage> createState() => _DashboardPetugasPageState();
}

class _DashboardPetugasPageState extends State<DashboardPetugasPage> {
  final DashboardPetugasService _service = DashboardPetugasService();
  final NotifikasiService _notifikasiService = NotifikasiService();

  String nama = 'Memuat...';
  String jabatan = 'Memuat...';

  int jumlahNotifikasi = 0;
  int tugasBaru = 0;
  int tugasDiproses = 0;
  int tugasSelesai = 0;

  List<Map<String, dynamic>> daftarTugas = [];

  bool _isLoading = true;
  String? _errorMessage;

  int _selectedIndex = 0;

  static const Color _biru = Color(0xFF1D4ED8);
  static const Color _teksGelap = Color(0xFF1E293B);
  static const Color _teksAbu = Color(0xFF64748B);

  @override
  void initState() {
    super.initState();
    _muatDashboard();
  }

  Future<void> _muatDashboard() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      // 1. Mengambil data dashboard petugas.
      final data = await _service.getDashboardPetugas();

      // 2. Mengambil jumlah notifikasi yang belum dibaca.
      int jumlahNotif = 0;

      try {
        jumlahNotif =
            await _notifikasiService.getJumlahBelumDibaca();
      } catch (e) {
        debugPrint('Gagal mengambil jumlah notifikasi: $e');
      }

      if (!mounted) return;

      // 3. Memasukkan seluruh data ke dashboard.
      setState(() {
        nama = data['nama']?.toString() ?? 'Petugas';
        jabatan = data['jabatan']?.toString() ?? 'Belum diisi';

        tugasBaru = data['tugas_baru'] ?? 0;
        tugasDiproses = data['tugas_diproses'] ?? 0;
        tugasSelesai = data['tugas_selesai'] ?? 0;

        jumlahNotifikasi = jumlahNotif;

        daftarTugas = List<Map<String, dynamic>>.from(
          data['daftar_tugas'] ?? [],
        );

        _isLoading = false;
      });

      debugPrint('Jumlah notifikasi belum dibaca: $jumlahNotifikasi');

    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });

      debugPrint('Gagal memuat dashboard petugas: $e');
    }
  }

  Future<void> _bukaSemuaTugas() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const TugasPetugas(),
      ),
    );

    if (!mounted) return;
    await _muatDashboard();
  }

  Future<void> _bukaProfil() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ProfilPetugasPage(),
      ),
    );

    if (!mounted) return;

    await _muatDashboard();
  }

  Future<void> _bukaNotifikasi() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const NotifikasiPetugas(),
      ),
    );

    if (!mounted) return;

    await _muatDashboard();
  }

  Future<void> _bukaDetailTugas(
    Map<String, dynamic> tugas,
  ) async {
    final detailTugas = <String, dynamic>{
      ...tugas,
      'id': '#CR-${tugas['id_laporan']}',
      'judul': tugas['judul'] ?? 'Tanpa judul',
      'deskripsi': tugas['lpr_deskripsi'] ?? '-',
      'kategori': tugas['kategori'] ?? '-',
      'petugas': nama,
      'prioritas': tugas['prioritas'] ?? 'Normal',
      'tanggal': _formatTanggal(
        tugas['lpr_waktu_dibuat'],
      ),
    };

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailTugasPetugas(
          tugas: detailTugas,
        ),
      ),
    );

    if (!mounted) return;
    await _muatDashboard();
  }

  String _formatTanggal(dynamic waktu) {
    if (waktu == null) return '-';

    final tanggal = DateTime.tryParse(waktu.toString());
    if (tanggal == null) return '-';

    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr',
      'Mei', 'Jun', 'Jul', 'Agu',
      'Sep', 'Okt', 'Nov', 'Des',
    ];

    return '${tanggal.day} ${bulan[tanggal.month - 1]} ${tanggal.year}';
  }

  
  void _onNavbarTap(int index) {
    if (index == 0) {
      _muatDashboard();
      return;
    }

  Widget halamanTujuan;
    switch (index) {
      case 1:
        halamanTujuan = const TugasPetugas();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _isLoading
    ? const Center(
        child: CircularProgressIndicator(
          color: _biru,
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
                    color: Colors.red,
                    size: 45,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Gagal Memuat Dashboard',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _errorMessage!,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _muatDashboard,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          )
        : SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              _buildStatusLapangan(),
              const SizedBox(height: 24),
              Text(
                'Ringkasan Status Tugas ($nama)',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: _teksGelap,
                ),
              ),
              const SizedBox(height: 12),
              _buildRingkasan(),
              const SizedBox(height: 24),
              _buildDaftarTugasHeader(),
              const SizedBox(height: 12),
              daftarTugas.isEmpty ? _buildTugasKosong() : _buildListTugas(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavbarPetugas(
        currentIndex: 0,
        onTap: _onNavbarTap,
      ),
    );
  }

  // ---------------- HEADER ----------------
  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo, $nama 👋',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: _teksGelap,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                jabatan,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _biru,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Stack(
          clipBehavior: Clip.none,
          children: [
            InkWell(
              onTap: _bukaNotifikasi,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFE2E8F0),
                  ),
                ),
                child: const Icon(
                  Icons.notifications_none_rounded,
                  color: _teksGelap,
                  size: 26,
                ),
              ),
            ),
            if (jumlahNotifikasi > 0)
              Positioned(
                top: -6,
                right: -6,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF87171),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Colors.white,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    '$jumlahNotifikasi',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  // ---------------- KARTU STATUS LAPANGAN ----------------
  Widget _buildStatusLapangan() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _biru,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: _biru.withOpacity(0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'STATUS LAPANGAN',
                style: TextStyle(
                  color: Color(0xFFBFDBFE),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Siaga Pemeliharaan Fasilitas',
            style: TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            daftarTugas.isEmpty
                ? 'Belum ada tugas baru yang ditugaskan Admin Sarpras ke akun $nama.'
                : 'Kamu memiliki ${daftarTugas.length} tugas aktif yang perlu ditangani.',
            style: const TextStyle(
              color: Color(0xFFDBEAFE),
              fontSize: 13,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- RINGKASAN 3 KARTU ----------------
  Widget _buildRingkasan() {
    return Row(
      children: [
        Expanded(
          child: _kartuAngka(
            jumlah: tugasBaru,
            label: 'Tugas\nBaru',
            warna: const Color(0xFF1D4ED8),
            warnaBg: const Color(0xFFEFF6FF),
            warnaBorder: const Color(0xFFBFDBFE),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _kartuAngka(
            jumlah: tugasDiproses,
            label: 'Diproses',
            warna: const Color(0xFF7E22CE),
            warnaBg: const Color(0xFFFAF5FF),
            warnaBorder: const Color(0xFFE9D5FF),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _kartuAngka(
            jumlah: tugasSelesai,
            label: 'Selesai',
            warna: const Color(0xFF047857),
            warnaBg: const Color(0xFFECFDF5),
            warnaBorder: const Color(0xFFA7F3D0),
          ),
        ),
      ],
    );
  }

  Widget _kartuAngka({
    required int jumlah,
    required String label,
    required Color warna,
    required Color warnaBg,
    required Color warnaBorder,
  }) {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        color: warnaBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: warnaBorder),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$jumlah',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: warna,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: warna,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- DAFTAR TUGAS ----------------
  Widget _buildDaftarTugasHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Daftar Tugas Ditugaskan',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: _teksGelap,
          ),
        ),
        GestureDetector(
          onTap: _bukaSemuaTugas,
          child: const Text(
            'Buka Semua',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: _biru,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTugasKosong() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Text(
            'Tidak Ada Tugas Aktif',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: _teksGelap,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Laporan fasilitas akan muncul di akun $nama setelah diverifikasi dan ditugaskan oleh Admin Sarpras.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: _teksAbu,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListTugas() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: daftarTugas.length > 3
          ? 3
          : daftarTugas.length,
      separatorBuilder: (_, __) =>
          const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final tugas = daftarTugas[index];

        final judul =
            tugas['judul']?.toString() ?? 'Tanpa judul';

        final lokasi =
            tugas['lokasi']?.toString() ?? '-';
        
        final kategori =
            tugas['kategori']?.toString() ?? '-';

        final status =
            tugas['status']?.toString() ?? '-';

        final id =
            tugas['id_laporan'];

        return Material(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _bukaDetailTugas(tugas),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFFE2E8F0),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '#CR-$id',
                  style: const TextStyle(
                    color: _biru,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                judul,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: _teksGelap,
                ),
              ),
              
              const SizedBox(height: 6),

              Row(
                children: [
                  const Icon(
                    Icons.category_outlined,
                    size: 14,
                    color: _teksAbu,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    kategori,
                    style: const TextStyle(
                      fontSize: 12,
                      color: _teksAbu,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: _teksAbu,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      lokasi,
                      style: const TextStyle(
                        color: _teksAbu,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Text(
                    status,
                    style: const TextStyle(
                      color: _biru,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        ),
      );
      },
    );
  }
}
