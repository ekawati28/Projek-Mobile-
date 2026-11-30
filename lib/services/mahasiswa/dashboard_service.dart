
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/dashboard_model.dart';
import '../../models/laporan_model.dart';

class DashboardService {
  final SupabaseClient supabase = Supabase.instance.client;

  Future<DashboardModel> getDashboard() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('User belum login.');
    }

    // 1. Mengambil profil mahasiswa yang login.
    final profile = await supabase
        .from('pengguna')
        .select()
        .eq('auth_id', user.id)
        .single();

    final idPengguna = profile['id_pengguna'];

    // 2. Mengambil seluruh status laporan mahasiswa.
    final laporan = await supabase
        .from('laporan')
        .select('status')
        .eq('id_pengguna', idPengguna);

    int diajukan = 0;
    int diverifikasi = 0;
    int diproses = 0;
    int selesai = 0;

    for (final item in laporan) {
      switch (item['status']?.toString().trim()) {
        case 'Diajukan':
          diajukan++;
          break;
        case 'Diverifikasi':
          diverifikasi++;
          break;
        case 'Diproses':
          diproses++;
          break;
        case 'Selesai':
          selesai++;
          break;
      }
    }

    // 3. Mengambil tiga laporan terbaru beserta
    // catatan dan waktu penyelesaian dari Petugas.
    final laporanTerbaru = await supabase
        .from('laporan')
        .select('''
          id_laporan,
          lokasi,
          lpr_deskripsi,
          status,
          lpr_waktu_dibuat,
          lpr_catatan_penanganan,
          lpr_waktu_selesai,
          pengguna!inner(nama_pengguna)
        ''')
        .eq('id_pengguna', idPengguna)
        .order('lpr_waktu_dibuat', ascending: false)
        .limit(3);

    // 4. Mengubah data Supabase menjadi LaporanModel.
    final listLaporan = laporanTerbaru
        .map((item) => LaporanModel.fromJson(item))
        .toList();

    // 5. Mengembalikan data dashboard.
    return DashboardModel(
      namaPengguna: profile['nama_pengguna'] ?? 'Mahasiswa',
      diajukan: diajukan,
      diverifikasi: diverifikasi,
      diproses: diproses,
      selesai: selesai,
      laporanTerbaru: listLaporan,
    );
  }
}
