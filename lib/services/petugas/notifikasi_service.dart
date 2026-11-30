
import 'package:supabase_flutter/supabase_flutter.dart';

class NotifikasiService {
  final SupabaseClient supabase = Supabase.instance.client;

  // Mengambil ID pengguna yang sedang login.
  Future<int> _getIdPengguna() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Pengguna belum login.');
    }

    final data = await supabase
        .from('pengguna')
        .select('id_pengguna')
        .eq('auth_id', user.id)
        .single();

    return (data['id_pengguna'] as num).toInt();
  }

  // Mengambil seluruh notifikasi milik Petugas.
  Future<List<Map<String, dynamic>>> getNotifikasiPetugas() async {
    final idPengguna = await _getIdPengguna();

    final data = await supabase
        .from('notifikasi')
        .select('''
          id_notifikasi,
          id_pengguna,
          id_laporan,
          judul,
          pesan,
          baca,
          not_waktu_dibuat
        ''')
        .eq('id_pengguna', idPengguna)
        .order('not_waktu_dibuat', ascending: false);

    return data
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  // Menghitung notifikasi yang belum dibaca.
  Future<int> getJumlahBelumDibaca() async {
    final idPengguna = await _getIdPengguna();

    final data = await supabase
        .from('notifikasi')
        .select('id_notifikasi')
        .eq('id_pengguna', idPengguna)
        .eq('baca', false);

    return data.length;
  }

  // Menandai satu notifikasi sebagai sudah dibaca.
  Future<void> tandaiSudahDibaca(int idNotifikasi) async {
    final idPengguna = await _getIdPengguna();

    await supabase
        .from('notifikasi')
        .update({'baca': true})
        .eq('id_notifikasi', idNotifikasi)
        .eq('id_pengguna', idPengguna);
  }

  // Menandai seluruh notifikasi sebagai sudah dibaca.
  Future<void> tandaiSemuaDibaca() async {
    final idPengguna = await _getIdPengguna();

    await supabase
        .from('notifikasi')
        .update({'baca': true})
        .eq('id_pengguna', idPengguna)
        .eq('baca', false);
  }

  Future<Map<String, dynamic>> getDetailTugas(
    int idLaporan,
  ) async {
    // Mengambil data laporan asli.
    final laporan = await supabase
        .from('laporan')
        .select('''
          id_laporan,
          judul,
          lokasi,
          lpr_deskripsi,
          status,
          lpr_waktu_dibuat,
          id_kategori
        ''')
        .eq('id_laporan', idLaporan)
        .single();

    // Mengambil nama kategori.
    final kategori = await supabase
        .from('kategori')
        .select('nama_kategori')
        .eq('id_kategori', laporan['id_kategori'])
        .maybeSingle();

    // Mengambil penugasan terbaru.
    final penugasan = await supabase
        .from('penugasan')
        .select('id_petugas')
        .eq('id_laporan', idLaporan)
        .order('waktu_penugasan', ascending: false)
        .limit(1)
        .maybeSingle();

    String namaPetugas = '-';

    if (penugasan != null) {
      final petugas = await supabase
          .from('pengguna')
          .select('nama_pengguna')
          .eq('id_pengguna', penugasan['id_petugas'])
          .maybeSingle();

      namaPetugas =
          petugas?['nama_pengguna']?.toString() ?? '-';
    }

    final waktu = laporan['lpr_waktu_dibuat']?.toString();

    final tanggal = waktu != null
        ? DateTime.tryParse(waktu)?.toLocal()
        : null;

    final tanggalFormat = tanggal == null
        ? '-'
        : '${tanggal.day}/${tanggal.month}/${tanggal.year}';

    return {
      'id': '#CR-$idLaporan',
      'id_laporan': idLaporan,
      'status': laporan['status']?.toString() ?? 'Diajukan',
      'judul': laporan['judul']?.toString() ?? '-',
      'lokasi': laporan['lokasi']?.toString() ?? '-',
      'kategori': kategori?['nama_kategori']?.toString() ?? '-',
      'tanggal': tanggalFormat,
      'deskripsi': laporan['lpr_deskripsi']?.toString() ?? '-',
      'petugas': namaPetugas,
      'fotoLabel': laporan['judul']?.toString() ?? '-',
      'waktuFoto': tanggalFormat,
    };
  }

}
