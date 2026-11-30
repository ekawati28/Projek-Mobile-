
import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

class FotoService {
  final SupabaseClient supabase = Supabase.instance.client;

  // Upload foto laporan mahasiswa.
  Future<String> uploadFoto({
    required Uint8List file,
    required int idLaporan,
    required String namaFile,
  }) async {
    final path = 'laporan_$idLaporan/$namaFile';

    await supabase.storage
        .from('foto-laporan')
        .uploadBinary(path, file);

    return path;
  }

  // Menyimpan foto mahasiswa sebagai foto SEBELUM.
  Future<void> simpanFotoDatabase({
    required int idLaporan,
    required String pathFoto,
  }) async {
    await supabase.from('foto').insert({
      'id_laporan': idLaporan,
      'path_foto': pathFoto,
      'jenis_foto': 'sebelum',
    });
  }

  String getPublicUrl(String pathFoto) {
    return supabase.storage
        .from('foto-laporan')
        .getPublicUrl(pathFoto);
  }

  // Mengambil semua foto sebelum dan sesudah perbaikan.
  Future<List<Map<String, dynamic>>> getFotoUrlByLaporan(
    int idLaporan,
  ) async {
    final data = await supabase
        .from('foto')
        .select(
          'id_foto, path_foto, jenis_foto, ft_waktu_dibuat',
        )
        .eq('id_laporan', idLaporan)
        .order('ft_waktu_dibuat', ascending: true);

    final List<Map<String, dynamic>> hasil = [];

    for (final item in data) {
      final pathFoto = item['path_foto']?.toString().trim();

      if (pathFoto == null || pathFoto.isEmpty) {
        continue;
      }

      final signedUrl = await supabase.storage
          .from('foto-laporan')
          .createSignedUrl(pathFoto, 3600);

      final jenis = item['jenis_foto']?.toString().toLowerCase();

      hasil.add({
        'id_foto': item['id_foto'],
        'jenis_foto': jenis == 'sesudah'
            ? 'sesudah'
            : 'sebelum',
        'path_foto': pathFoto,
        'url_foto': signedUrl,
      });
    }

    return hasil;
  }
}
