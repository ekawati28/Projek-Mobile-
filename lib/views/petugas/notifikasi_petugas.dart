import 'package:flutter/material.dart';

import 'detail_tugas_petugas.dart';
import '../../services/petugas/notifikasi_service.dart';

const Color blue = Color(0xFF2563EB);
const Color dark = Color(0xFF0F172A);
const Color muted = Color(0xFF64748B);
const Color border = Color(0xFFE2E8F0);

class NotifikasiPetugas extends StatefulWidget {
  const NotifikasiPetugas({super.key});

  @override
  State<NotifikasiPetugas> createState() =>
      _NotifikasiPetugasState();
}

class _NotifikasiPetugasState extends State<NotifikasiPetugas> {
  int filterAktif = 0;

  final NotifikasiService notifikasiService = NotifikasiService();

  List<Map<String, dynamic>> notifikasi = [];

  bool sedangMemuat = true;
  String? pesanError;

  @override
  void initState() {
    super.initState();
    muatNotifikasi();
  }

  Future<void> muatNotifikasi() async {
    try {
      final hasil = await notifikasiService.getNotifikasiPetugas();

      if (!mounted) return;

      setState(() {
        notifikasi = hasil;
        sedangMemuat = false;
        pesanError = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        sedangMemuat = false;
        pesanError = e.toString();
      });
    }
  }

  int get belumDibaca =>
      notifikasi.where((n) => n['baca'] == false).length;

  List<Map<String, dynamic>> get daftarTampil {
    if (filterAktif == 1) {
      return notifikasi.where((n) => n['baca'] == false).toList();
    }

    return notifikasi;
  }

  Future<void> bacaSemua() async {
    try {
      await notifikasiService.tandaiSemuaDibaca();
      await muatNotifikasi();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui notifikasi: $e')),
      );
    }
  }

  Future<void> tandaiDibaca(
    Map<String, dynamic> item,
  ) async {
    if (item['baca'] == true) return;

    try {
      final id = (item['id_notifikasi'] as num).toInt();

      await notifikasiService.tandaiSudahDibaca(id);

      if (!mounted) return;

      setState(() {
        item['baca'] = true;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membaca notifikasi: $e')),
      );
    }
  }
    
  Future<void> bukaDetail(Map<String, dynamic> item) async {
    try {
      // Ambil ID notifikasi.
      final idNotifikasi =
          (item['id_notifikasi'] as num).toInt();

      // Ambil ID laporan sebenarnya.
      final idLaporan =
          (item['id_laporan'] as num).toInt();

      // Tandai sudah dibaca di Supabase.
      await notifikasiService.tandaiSudahDibaca(
        idNotifikasi,
      );

      if (!mounted) return;

      setState(() {
        item['baca'] = true;
      });

      // Ambil detail laporan asli dari Supabase.
      final tugas = await notifikasiService.getDetailTugas(
        idLaporan,
      );

      if (!mounted) return;

      // Buka halaman detail tugas.
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DetailTugasPetugas(
            tugas: tugas,
          ),
        ),
      );

      // Muat ulang notifikasi setelah kembali.
      if (mounted) {
        await muatNotifikasi();
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal membuka detail tugas: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            header(),
            tabFilter(),
            const Divider(
              height: 1,
              color: border,
            ),
            Expanded(
              child: daftarNotifikasi(),
            ),
          ],
        ),
      ),
    );
  }

  // HEADER
  Widget header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              shape: BoxShape.circle,
              border: Border.all(color: border),
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              onPressed: () => Navigator.maybePop(context),
              icon: const Icon(
                Icons.arrow_back_rounded,
                size: 21,
                color: Color(0xFF334155),
              ),
            ),
          ),

          const SizedBox(width: 10),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Notifikasi Petugas',
                  style: TextStyle(
                    fontSize: 18,
                    height: 1.15,
                    fontWeight: FontWeight.bold,
                    color: dark,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Penugasan &\npembaruan penanganan sarpras',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.35,
                    color: muted,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(
            width: 52,
            child: TextButton(
              onPressed: belumDibaca == 0 ? null : bacaSemua,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 30),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.done_all_rounded,
                    size: 17,
                  ),
                  Text(
                    'Baca\nSemua',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.1,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // TAB FILTER
  Widget tabFilter() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
      child: Row(
        children: [
          tabItem(0, 'Semua', notifikasi.length),
          const SizedBox(width: 6),
          tabItem(1, 'Belum Dibaca', belumDibaca),
        ],
      ),
    );
  }

  Widget tabItem(int index, String label, int jumlah) {
    final aktif = filterAktif == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            filterAktif = index;
          });
        },
        child: Container(
          height: 36,
          decoration: BoxDecoration(
            color: aktif ? blue : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: aktif ? Colors.white : dark,
                ),
              ),
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: aktif
                      ? Colors.white.withValues(alpha: 0.2)
                      : index == 1 && jumlah > 0
                          ? const Color(0xFFFFE4E6)
                          : const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$jumlah',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: aktif
                        ? Colors.white
                        : index == 1 && jumlah > 0
                            ? const Color(0xFFDC2626)
                            : muted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // DAFTAR NOTIFIKASI
  Widget daftarNotifikasi() {
    return Container(
      color: const Color(0xFFFAFCFF),
      child: sedangMemuat
    ? const Center(
        child: CircularProgressIndicator(),
      )
    : pesanError != null
        ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(pesanError!),
                TextButton(
                  onPressed: () {
                    setState(() {
                      sedangMemuat = true;
                    });
                    muatNotifikasi();
                  },
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          )
        : daftarTampil.isEmpty
            ? const Center(
                child: Text('Belum ada notifikasi.'),
              )
            : RefreshIndicator(
                onRefresh: muatNotifikasi,
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  itemCount: daftarTampil.length,
                  itemBuilder: (context, index) {
                    return kartuNotifikasi(daftarTampil[index]);
                  },
                ),
              ),
    );
  }

  IconData ikonNotifikasi(String judul) {
    final teks = judul.toLowerCase();

    if (teks.contains('tugas')) {
      return Icons.assignment_outlined;
    }

    if (teks.contains('selesai')) {
      return Icons.check_circle_outline;
    }

    if (teks.contains('laporan')) {
      return Icons.description_outlined;
    }

    return Icons.notifications_outlined;
  }

  String formatWaktu(String? waktu) {
    if (waktu == null) return '-';

    final tanggal = DateTime.tryParse(waktu)?.toLocal();

    if (tanggal == null) return '-';

    return '${tanggal.day}/${tanggal.month}/${tanggal.year} '
        '${tanggal.hour.toString().padLeft(2, '0')}:'
        '${tanggal.minute.toString().padLeft(2, '0')}';
  }

  // KARTU NOTIFIKASI  
  Widget kartuNotifikasi(Map<String, dynamic> item) {
    final bool dibaca = item['baca'] == true;

    final String judul =
        item['judul']?.toString() ?? '-';

    final String pesan =
        item['pesan']?.toString() ?? '-';

    final int idLaporan =
        (item['id_laporan'] as num).toInt();

    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: dibaca ? Colors.white : const Color(0xFFF8FBFF),
        border: Border.all(
          color: dibaca
              ? const Color(0xFFE2E8F0)
              : const Color(0xFFBFDBFE),
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: dibaca
                  ? const Color(0xFFF1F5F9)
                  : const Color(0xFFDBEAFE),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              ikonNotifikasi(judul),
              color: const Color(0xFF2563EB),
              size: 15,
            ),
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        judul,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: dark,
                        ),
                      ),
                    ),
                    if (!dibaca)
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: blue,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 3),

                Text(
                  pesan,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    height: 1.35,
                    color: muted,
                  ),
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        border: Border.all(
                          color: const Color(0xFFBFDBFE),
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '#CR-$idLaporan',
                        style: const TextStyle(
                          fontSize: 10,
                          color: blue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    const SizedBox(width: 5),

                    Expanded(
                      child: Text(
                        formatWaktu(
                          item['not_waktu_dibuat']?.toString(),
                        ),
                        style: const TextStyle(
                          fontSize: 10,
                          color: muted,
                        ),
                      ),
                    ),

                    TextButton(
                      onPressed: () => bukaDetail(item),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 30),
                        tapTargetSize:
                            MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Detail Tugas',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 13,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}