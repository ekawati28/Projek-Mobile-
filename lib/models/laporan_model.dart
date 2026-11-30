
class LaporanModel {
  final int idLaporan;
  final String lokasi;
  final String deskripsi;
  final String status;
  final DateTime waktuDibuat;
  final String namaPelapor;

  // Data penyelesaian teknis dari Petugas.
  final String? catatanPenanganan;
  final DateTime? waktuSelesai;

  LaporanModel({
    required this.idLaporan,
    required this.lokasi,
    required this.deskripsi,
    required this.status,
    required this.waktuDibuat,
    required this.namaPelapor,
    this.catatanPenanganan,
    this.waktuSelesai,
  });

  factory LaporanModel.fromJson(Map<String, dynamic> json) {
    return LaporanModel(
      idLaporan: (json['id_laporan'] as num).toInt(),
      lokasi: json['lokasi']?.toString() ?? '-',
      deskripsi: json['lpr_deskripsi']?.toString() ?? '-',
      status: json['status']?.toString() ?? 'Diajukan',

      waktuDibuat: DateTime.parse(
        json['lpr_waktu_dibuat'].toString(),
      ),

      namaPelapor:
          json['pengguna']?['nama_pengguna'] ?? 'Tidak diketahui',

      catatanPenanganan:
          json['lpr_catatan_penanganan']?.toString(),

      waktuSelesai: json['lpr_waktu_selesai'] != null
          ? DateTime.tryParse(
              json['lpr_waktu_selesai'].toString(),
            )
          : null,
    );
  }
}
