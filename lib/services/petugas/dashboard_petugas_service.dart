import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';

class DashboardPetugasService {
  final SupabaseClient supabase = Supabase.instance.client;

  // Mengambil identitas petugas yang sedang login.
  Future<Map<String, dynamic>> _getPetugasLogin() async {
    final user = supabase.auth.currentUser;

    debugPrint('USER LOGIN: ${user?.id}');
    debugPrint(
      'SESSION: ${supabase.auth.currentSession != null}',
    );

    if (user == null) {
      throw Exception('Petugas belum login.');
    }

    final pengguna = await supabase
        .from('pengguna')
        .select('id_pengguna, auth_id, nama_pengguna, email, role')
        .eq('auth_id', user.id)
        .maybeSingle();

    if (pengguna == null || pengguna['role'] != 'petugas') {
      throw Exception('Akun bukan petugas.');
    }

    return Map<String, dynamic>.from(pengguna);
  }

  // Mengambil seluruh data dashboard petugas.
  Future<Map<String, dynamic>> getDashboardPetugas() async {
    // 1. Identitas petugas.
    final pengguna = await _getPetugasLogin();

    final int idPetugas =
        (pengguna['id_pengguna'] as num).toInt();

    // 2. Mengambil profil petugas.
    final detail = await supabase
        .from('detail_petugas')
        .select('jabatan, keahlian, no_telepon')
        .eq('id_pengguna', idPetugas)
        .maybeSingle();

    // 3. Mengambil penugasan milik petugas login.
    final penugasan = await supabase
        .from('penugasan')
        .select('id_penugasan, id_laporan, waktu_penugasan')
        .eq('id_petugas', idPetugas)
        .order('waktu_penugasan', ascending: false);

    // 4. Mengambil detail laporan yang ditugaskan.
    final List<Map<String, dynamic>> daftarTugas = [];

    if (penugasan.isNotEmpty) {
      final idLaporan = penugasan
          .map((item) => item['id_laporan'])
          .toSet()
          .toList();

      final laporan = await supabase
        .from('laporan')
        .select(
          'id_laporan, judul, lokasi, id_kategori, '
          'lpr_deskripsi, status, lpr_waktu_dibuat',
        )
        .inFilter('id_laporan', idLaporan);
      
      // Mengambil nama kategori dari tabel kategori.
      final idKategori = laporan
          .map((item) => item['id_kategori'])
          .where((id) => id != null)
          .map((id) => (id as num).toInt())
          .toSet()
          .toList();

      final kategori = idKategori.isEmpty
          ? <Map<String, dynamic>>[]
          : await supabase
              .from('kategori')
              .select('id_kategori, nama_kategori')
              .inFilter('id_kategori', idKategori);

      // Mapping ID kategori dengan nama kategori.
      final Map<int, String> dataKategori = {
        for (final item in kategori)
          (item['id_kategori'] as num).toInt():
              item['nama_kategori'].toString(),
      };

      final Map<dynamic, Map<String, dynamic>> dataLaporan = {
        for (final item in laporan)
          item['id_laporan']: Map<String, dynamic>.from(item),
      };

      for (final item in penugasan) {
        final laporanItem = dataLaporan[item['id_laporan']];

        if (laporanItem == null) continue;

        final idKategoriLaporan =
            laporanItem['id_kategori'] == null
                ? null
                : (laporanItem['id_kategori'] as num).toInt();

        daftarTugas.add({
          ...laporanItem,

          'kategori': idKategoriLaporan == null
              ? '-'
              : dataKategori[idKategoriLaporan] ?? '-',

          'id_penugasan': item['id_penugasan'],
          'waktu_penugasan': item['waktu_penugasan'],
        });
      }
    }

    // 5. Menghitung jumlah tugas berdasarkan status.
    int tugasBaru = 0;
    int tugasDiproses = 0;
    int tugasSelesai = 0;

    for (final tugas in daftarTugas) {
      switch (tugas['status']?.toString()) {
        case 'Diverifikasi':
          tugasBaru++;
          break;
        case 'Diproses':
          tugasDiproses++;
          break;
        case 'Selesai':
          tugasSelesai++;
          break;
      }
    }

    // 6. Mengambil tugas aktif untuk dashboard.
    final tugasAktif = daftarTugas.where((tugas) {
      final status = tugas['status']?.toString();

      return status == 'Diverifikasi' ||
          status == 'Diproses';
    }).toList();

    return {
      'id_pengguna': idPetugas,
      'nama': pengguna['nama_pengguna'] ?? 'Petugas',
      'email': pengguna['email'] ?? '-',
      'jabatan': detail?['jabatan'] ?? 'Belum diisi',
      'keahlian': detail?['keahlian'] ?? 'Belum diisi',
      'no_telepon': detail?['no_telepon'] ?? '-',

      'tugas_baru': tugasBaru,
      'tugas_diproses': tugasDiproses,
      'tugas_selesai': tugasSelesai,

      'daftar_tugas': tugasAktif,
    };
  }
}
