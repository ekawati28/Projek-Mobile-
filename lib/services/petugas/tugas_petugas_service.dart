import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';

class TugasPetugasService {
  final SupabaseClient supabase = Supabase.instance.client;

  // Mengambil identitas petugas yang sedang login.
  Future<Map<String, dynamic>> _getPetugasLogin() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Petugas belum login.');
    }

    final pengguna = await supabase
        .from('pengguna')
        .select('id_pengguna, nama_pengguna, role')
        .eq('auth_id', user.id)
        .maybeSingle();

    if (pengguna == null || pengguna['role'] != 'petugas') {
      throw Exception('Akun bukan petugas.');
    }

    return Map<String, dynamic>.from(pengguna);
  }

  // Mengambil seluruh tugas milik petugas login.
  Future<List<Map<String, dynamic>>> getDaftarTugas() async {
    final pengguna = await _getPetugasLogin();

    final int idPetugas =
        (pengguna['id_pengguna'] as num).toInt();

    // 1. Mengambil penugasan petugas.
    final penugasan = await supabase
        .from('penugasan')
        .select(
          'id_penugasan, id_laporan, id_petugas, waktu_penugasan',
        )
        .eq('id_petugas', idPetugas)
        .order('waktu_penugasan', ascending: false);

    if (penugasan.isEmpty) return [];

    // 2. Mengambil ID laporan.
    final idLaporan = penugasan
        .map((item) => item['id_laporan'])
        .toSet()
        .toList();

    // 3. Mengambil detail laporan.
    final laporan = await supabase
        .from('laporan')
        .select(
          'id_laporan, judul, lokasi, id_kategori, '
          'lpr_deskripsi, status, lpr_waktu_dibuat',
        )
        .inFilter('id_laporan', idLaporan);

    if (laporan.isEmpty) return [];

    // 4. Mengambil ID kategori.
    final idKategori = laporan
        .map((item) => item['id_kategori'])
        .where((id) => id != null)
        .map((id) => (id as num).toInt())
        .toSet()
        .toList();

    // 5. Mengambil nama kategori dari tabel kategori.
    final kategori = idKategori.isEmpty
        ? <Map<String, dynamic>>[]
        : await supabase
            .from('kategori')
            .select('id_kategori, nama_kategori')
            .inFilter('id_kategori', idKategori);

    // 6. Membuat mapping kategori.
    final Map<int, String> dataKategori = {
      for (final item in kategori)
        (item['id_kategori'] as num).toInt():
            item['nama_kategori'].toString(),
    };

    // 7. Mapping laporan berdasarkan ID.
    final Map<dynamic, Map<String, dynamic>> dataLaporan = {
      for (final item in laporan)
        item['id_laporan']: Map<String, dynamic>.from(item),
    };

    // 8. Menggabungkan seluruh data.
    final List<Map<String, dynamic>> hasil = [];

    for (final item in penugasan) {
      final laporanItem = dataLaporan[item['id_laporan']];

      if (laporanItem == null) continue;

      final id = laporanItem['id_laporan'];
      final waktu = laporanItem['lpr_waktu_dibuat'];

      final idKategoriLaporan =
          laporanItem['id_kategori'] == null
              ? null
              : (laporanItem['id_kategori'] as num).toInt();

      final namaKategori = idKategoriLaporan == null
          ? '-'
          : dataKategori[idKategoriLaporan] ?? '-';

      hasil.add({
        'id_penugasan': item['id_penugasan'],
        'id_laporan': id,
        'id_petugas': item['id_petugas'],
        'waktu_penugasan': item['waktu_penugasan'],

        'id': '#CR-$id',
        'judul': laporanItem['judul'] ?? 'Tanpa judul',
        'lokasi': laporanItem['lokasi'] ?? '-',

        // Nama kategori, bukan ID kategori.
        'kategori': namaKategori,

        'deskripsi': laporanItem['lpr_deskripsi'] ?? '-',
        'status': laporanItem['status'] ?? 'Diajukan',
        'prioritas': 'Normal',
        'petugas': pengguna['nama_pengguna'] ?? 'Petugas',
        'tanggal': _formatTanggal(waktu),
        'lokasiKampus': 'Kampus III',
      });
    }

    return hasil;
  }

  // Format tanggal laporan.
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


  // Mengubah status laporan oleh petugas yang ditugaskan.
  Future<void> ubahStatusLaporan({
    required int idLaporan,
    required String statusBaru,
  }) async {
    final pengguna = await _getPetugasLogin();

    final int idPetugas =
        (pengguna['id_pengguna'] as num).toInt();

    // Memastikan laporan memang ditugaskan kepada petugas ini.
    final penugasan = await supabase
        .from('penugasan')
        .select('id_penugasan')
        .eq('id_laporan', idLaporan)
        .eq('id_petugas', idPetugas)
        .maybeSingle();

    if (penugasan == null) {
      throw Exception('Laporan bukan tugas petugas ini.');
    }

    // Mengambil status laporan saat ini.
    final laporan = await supabase
        .from('laporan')
        .select('status')
        .eq('id_laporan', idLaporan)
        .single();

    final String statusLama = laporan['status'];

    // Memastikan urutan perubahan status.
    final bool valid =
        (statusLama == 'Diverifikasi' &&
            statusBaru == 'Diproses') ||
        (statusLama == 'Diproses' &&
            statusBaru == 'Selesai');

    if (!valid) {
      throw Exception(
        'Perubahan status tidak sesuai urutan.',
      );
    }

        
    final sekarang = DateTime.now().toUtc().toIso8601String();

    final Map<String, dynamic> perubahan = {
      'status': statusBaru,
      'lpr_waktu_diperbarui': sekarang,
    };

    // Catat waktu ketika petugas mulai bekerja.
    if (statusBaru == 'Diproses') {
      perubahan['lpr_waktu_mulai_diproses'] = sekarang;
    }

    final hasil = await supabase
        .from('laporan')
        .update(perubahan)
        .eq('id_laporan', idLaporan)
        .eq('status', statusLama)
        .select('id_laporan, status')
        .maybeSingle();

    if (hasil == null) {
      throw Exception(
        'Status gagal diperbarui. Muat ulang laporan.',
      );
    }

  }

  Future<void> selesaikanLaporan({
    required int idLaporan,
    required Uint8List fotoBytes,
    required String catatan,
    String ekstensi = 'jpg',
  }) async {
    final pengguna = await _getPetugasLogin();

    final int idPetugas =
        (pengguna['id_pengguna'] as num).toInt();

    // Pastikan laporan memang ditugaskan kepada petugas.
    final penugasan = await supabase
        .from('penugasan')
        .select('id_penugasan')
        .eq('id_laporan', idLaporan)
        .eq('id_petugas', idPetugas)
        .maybeSingle();

    if (penugasan == null) {
      throw Exception('Laporan bukan tugas petugas ini.');
    }

    // Pastikan status laporan sedang Diproses.
    final laporan = await supabase
        .from('laporan')
        .select('status')
        .eq('id_laporan', idLaporan)
        .single();

    if (laporan['status'] != 'Diproses') {
      throw Exception('Laporan belum dalam status Diproses.');
    }

    final sekarang = DateTime.now().toUtc();
    final namaEkstensi =
        ekstensi.toLowerCase() == 'png' ? 'png' : 'jpg';

    final pathFoto =
        'laporan_$idLaporan/hasil_${sekarang.microsecondsSinceEpoch}.$namaEkstensi';

    // 1. Upload foto ke Storage.
    await supabase.storage
        .from('foto-laporan')
        .uploadBinary(
          pathFoto,
          fotoBytes,
          fileOptions: FileOptions(
            contentType: namaEkstensi == 'png'
                ? 'image/png'
                : 'image/jpeg',
            upsert: false,
          ),
        );

    // 2. Simpan informasi foto ke tabel foto.
    await supabase.from('foto').insert({
      'id_laporan': idLaporan,
      'path_foto': pathFoto,
      'jenis_foto': 'sesudah',
    });

    // 3. Simpan catatan dan ubah status laporan.
    final hasil = await supabase
        .from('laporan')
        .update({
          'status': 'Selesai',
          'lpr_catatan_penanganan':
              catatan.trim().isEmpty ? null : catatan.trim(),
          'lpr_waktu_diperbarui': sekarang.toIso8601String(),
          'lpr_waktu_selesai': sekarang.toIso8601String(),
        })
        .eq('id_laporan', idLaporan)
        .eq('status', 'Diproses')
        .select('id_laporan, status')
        .maybeSingle();

    if (hasil == null) {
      throw Exception('Gagal memperbarui status laporan.');
    }
  }


  // Mengambil riwayat tugas petugas login.
  Future<List<Map<String, dynamic>>> getRiwayatTugas() async {
    final pengguna = await _getPetugasLogin();

    final int idPetugas =
        (pengguna['id_pengguna'] as num).toInt();

    // Ambil penugasan petugas.
    final penugasan = await supabase
        .from('penugasan')
        .select('id_penugasan, id_laporan, waktu_penugasan')
        .eq('id_petugas', idPetugas)
        .order('waktu_penugasan', ascending: false);

    if (penugasan.isEmpty) return [];

    final idLaporan = penugasan
        .map((item) => item['id_laporan'])
        .toSet()
        .toList();

    // Ambil data laporan beserta hasil penyelesaian.
    final laporan = await supabase
        .from('laporan')
        .select(
          'id_laporan, judul, lokasi, id_kategori, '
          'status, lpr_deskripsi, lpr_waktu_dibuat, '
          'lpr_waktu_selesai, lpr_catatan_penanganan',
        )
        .inFilter('id_laporan', idLaporan);

    final Map<dynamic, Map<String, dynamic>> dataLaporan = {
      for (final item in laporan)
        item['id_laporan']: Map<String, dynamic>.from(item),
    };

    final List<Map<String, dynamic>> hasil = [];

    for (final item in penugasan) {
      final laporanItem = dataLaporan[item['id_laporan']];

      if (laporanItem == null) continue;

      final status = laporanItem['status']?.toString() ?? '';

      // Riwayat hanya berisi tugas Diproses dan Selesai.
      if (status != 'Selesai' && status != 'Diproses') {
        continue;
      }

      final id = laporanItem['id_laporan'];
      final waktu = laporanItem['lpr_waktu_selesai']
          ?? laporanItem['lpr_waktu_dibuat'];

      hasil.add({
        'id_laporan': id,
        'id_penugasan': item['id_penugasan'],
        'kode': '#CR-$id',
        'status': status,
        'judul': laporanItem['judul'] ?? 'Tanpa judul',
        'lokasi': laporanItem['lokasi'] ?? '-',
        'kategori': laporanItem['id_kategori']?.toString() ?? '-',
        'catatan': laporanItem['lpr_catatan_penanganan'] ?? '',
        'waktu': _formatTanggalWaktu(waktu),
        'waktu_selesai': laporanItem['lpr_waktu_selesai'],
        'waktu_penugasan': item['waktu_penugasan'],
        'petugas': pengguna['nama_pengguna'] ?? 'Petugas',
      });
    }

    return hasil;
  }

  // Format tanggal dan waktu.
  String _formatTanggalWaktu(dynamic waktu) {
    if (waktu == null) return '-';

    final tanggal = DateTime.tryParse(waktu.toString());

    if (tanggal == null) return '-';

    final lokal = tanggal.toLocal();

    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr',
      'Mei', 'Jun', 'Jul', 'Agu',
      'Sep', 'Okt', 'Nov', 'Des',
    ];

    final jam = lokal.hour.toString().padLeft(2, '0');
    final menit = lokal.minute.toString().padLeft(2, '0');

    return '${lokal.day} ${bulan[lokal.month - 1]} '
        '${lokal.year}, $jam:$menit';
  }


  Future<Map<String, dynamic>> getDetailRiwayat(
    int idLaporan,
  ) async {
    final pengguna = await _getPetugasLogin();

    final int idPetugas =
        (pengguna['id_pengguna'] as num).toInt();

    // Pastikan laporan merupakan tugas petugas login.
    final penugasan = await supabase
        .from('penugasan')
        .select('id_penugasan, id_petugas, waktu_penugasan')
        .eq('id_laporan', idLaporan)
        .eq('id_petugas', idPetugas)
        .maybeSingle();

    if (penugasan == null) {
      throw Exception('Laporan bukan tugas petugas ini.');
    }

    // Ambil informasi laporan.
    final laporan = await supabase
        .from('laporan')
        .select(
          'id_laporan, id_pengguna, id_kategori, judul, '
          'lokasi, lpr_deskripsi, status, '
          'lpr_waktu_dibuat, lpr_waktu_diperbarui, '
          'lpr_waktu_diverifikasi, '
          'lpr_waktu_mulai_diproses, '
          'lpr_waktu_selesai, lpr_catatan_penanganan',
        )
        .eq('id_laporan', idLaporan)
        .single();
    
    // Mengambil nama kategori berdasarkan ID kategori.
    String namaKategori = '-';

    if (laporan['id_kategori'] != null) {
      final kategori = await supabase
          .from('kategori')
          .select('nama_kategori')
          .eq('id_kategori', laporan['id_kategori'])
          .maybeSingle();

      namaKategori =
          kategori?['nama_kategori']?.toString() ?? '-';
    }

    // Ambil identitas pelapor.
    final pelapor = await supabase
        .from('pengguna')
        .select('id_pengguna, nama_pengguna')
        .eq('id_pengguna', laporan['id_pengguna'])
        .maybeSingle();


    if (pelapor == null) {
      throw Exception(
        'Data pelapor tidak ditemukan atau akses membaca profil pelapor ditolak.',
      );
    }

    // Ambil foto laporan.
    final daftarFoto = await supabase
        .from('foto')
        .select(
          'id_foto, id_laporan, path_foto, jenis_foto, ft_waktu_dibuat',
        )
        .eq('id_laporan', idLaporan)
        .order('ft_waktu_dibuat', ascending: true);

    String? fotoSebelum;
    String? fotoSesudah;
    dynamic waktuFotoSebelum;
    dynamic waktuFotoSesudah;

    
    for (final foto in daftarFoto) {
      final String path = foto['path_foto'].toString();
      final jenis = foto['jenis_foto']?.toString();

      try {
        final String url = await supabase.storage
            .from('foto-laporan')
            .createSignedUrl(path, 3600);

        if (jenis == 'sesudah') {
          fotoSesudah = url;
          waktuFotoSesudah = foto['ft_waktu_dibuat'];
        } else {
          fotoSebelum = url;
          waktuFotoSebelum = foto['ft_waktu_dibuat'];
        }
      } catch (e) {
        debugPrint(
          'Gagal mengambil foto $jenis laporan $idLaporan: $e',
        );
      }
    }

        
    return {
      'id_laporan': idLaporan,
      'kode': '#CR-$idLaporan',

      'judul': laporan['judul'] ?? 'Tanpa judul',
      'lokasi': laporan['lokasi'] ?? '-',
      'kategori': namaKategori,
      'deskripsi': laporan['lpr_deskripsi'] ?? '-',

      // Status aktual dari database.
      'status': laporan['status'] ?? '-',

      // Identitas pelapor.
      'pelapor': pelapor?['nama_pengguna'] ?? 'Tidak diketahui',

      // Identitas petugas.
      'petugas': pengguna['nama_pengguna'] ?? 'Petugas',

      // Waktu setiap tahapan.
      'waktu_dibuat': laporan['lpr_waktu_dibuat'],
      'waktu_verifikasi': laporan['lpr_waktu_diverifikasi'],
      'waktu_mulai_diproses':
          laporan['lpr_waktu_mulai_diproses'],
      'waktu_selesai': laporan['lpr_waktu_selesai'],

      // Waktu penugasan.
      'waktu_penugasan': penugasan['waktu_penugasan'],

      // Catatan teknis.
      'catatan': laporan['lpr_catatan_penanganan'] ?? '',

      // Foto dokumentasi.
      'foto_sebelum': fotoSebelum,
      'foto_sesudah': fotoSesudah,
      'waktu_foto_sebelum': waktuFotoSebelum,
      'waktu_foto_sesudah': waktuFotoSesudah,
    };
  }
}