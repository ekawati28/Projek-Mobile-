
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../widgets/bottom_navbar_petugas.dart';
import '../auth/login_page.dart';
import 'dashboard_petugas.dart';
import 'tugas_petugas.dart';
import 'riwayat_petugas_page.dart';

class ProfilPetugasPage extends StatefulWidget {
  const ProfilPetugasPage({super.key});

  @override
  State<ProfilPetugasPage> createState() =>
      _ProfilPetugasPageState();
}

class _ProfilPetugasPageState extends State<ProfilPetugasPage> {
  final SupabaseClient supabase = Supabase.instance.client;

  static const Color biru = Color(0xFF2563EB);
  static const Color gelap = Color(0xFF10182F);
  static const Color abu = Color(0xFF8295B2);
  static const Color garis = Color(0xFFE2E9F2);

  bool _isLoading = true;
  bool _sedangLogout = false;
  String? _errorMessage;

  Map<String, dynamic> profil = {};

  @override
  void initState() {
    super.initState();
    _muatProfil();
  }

  // =============================================
  // MENGAMBIL PROFIL PETUGAS DARI SUPABASE
  // =============================================

  Future<void> _muatProfil() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception('Sesi login tidak ditemukan.');
      }

      final pengguna = await supabase
          .from('pengguna')
          .select(
            'id_pengguna, auth_id, nama_pengguna, email, role',
          )
          .eq('auth_id', user.id)
          .single();

      if (pengguna['role'] != 'petugas') {
        throw Exception('Akun bukan petugas.');
      }

      final detail = await supabase
          .from('detail_petugas')
          .select('jabatan, keahlian, no_telepon')
          .eq('id_pengguna', pengguna['id_pengguna'])
          .maybeSingle();

      if (!mounted) return;

      setState(() {
        profil = {
          ...Map<String, dynamic>.from(pengguna),
          'jabatan': detail?['jabatan'] ?? 'Belum diisi',
          'keahlian': detail?['keahlian'] ?? 'Belum diisi',
          'no_telepon': detail?['no_telepon'] ?? '-',
        };

        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });

      debugPrint('Gagal memuat profil petugas: $e');
    }
  }

  // =============================================
  // LOGOUT
  // =============================================

  Future<void> _showLogoutDialog() async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Konfirmasi Keluar',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: gelap,
            ),
          ),
          content: const Text(
            'Apakah Anda yakin ingin keluar dari portal petugas?',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF64748B),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (konfirmasi != true || !mounted) return;

    await _logout();
  }

  Future<void> _logout() async {
    if (_sedangLogout) return;

    setState(() {
      _sedangLogout = true;
    });

    try {
      await supabase.auth.signOut();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => LoginPage(),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _sedangLogout = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal keluar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // =============================================
  // NAVIGASI
  // =============================================
  
  void _onNavbarTap(int index) {
    if (index == 3) return;

    Widget halamanTujuan;

    switch (index) {
      case 0:
        halamanTujuan = const DashboardPetugasPage();
        break;
      case 1:
        halamanTujuan = const TugasPetugas();
        break;
      case 2:
        halamanTujuan = const RiwayatPetugasPage();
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

  // =============================================
  // BUILD
  // =============================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: biru,
                      ),
                    )
                  : _errorMessage != null
                      ? _buildError()
                      : _buildKontenProfil(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavbarPetugas(
        currentIndex: 3,
        onTap: _onNavbarTap,
      ),
    );
  }

  // =============================================
  // HEADER
  // =============================================
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE9EDF4)),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF1FF),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              color: biru,
              size: 25,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Profil Petugas',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: gelap,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Informasi akun dan pekerjaan',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF8295B2),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: const Color(0xFFEAFBF2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.verified_user_rounded,
              color: Color(0xFF16A36A),
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
  // =============================================
  // KONTEN PROFIL
  // =============================================
  Widget _buildKontenProfil() {
    return Container(
      color: const Color(0xFFF5F8FD),
      child: RefreshIndicator(
        color: biru,
        onRefresh: _muatProfil,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildKartuIdentitas(),

              const SizedBox(height: 27),

              const Text(
                'Informasi Pekerjaan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: gelap,
                ),
              ),

              const SizedBox(height: 5),

              const Text(
                'Informasi kontak dan keahlian petugas.',
                style: TextStyle(
                  fontSize: 12,
                  color: abu,
                ),
              ),

              const SizedBox(height: 15),

              _buildKartuInformasi(),

              const SizedBox(height: 24),

              // Tombol keluar.
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: garis),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Akun Anda',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: gelap,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'Pastikan Anda keluar setelah selesai menggunakan portal.',
                      style: TextStyle(
                        fontSize: 11,
                        color: abu,
                      ),
                    ),

                    const SizedBox(height: 15),

                    SizedBox(
                      width: double.infinity,
                      height: 49,
                      child: OutlinedButton.icon(
                        onPressed: _sedangLogout
                            ? null
                            : _showLogoutDialog,
                        icon: _sedangLogout
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFFDC4444),
                                ),
                              )
                            : const Icon(
                                Icons.logout_rounded,
                                size: 19,
                              ),
                        label: Text(
                          _sedangLogout
                              ? 'Sedang Keluar...'
                              : 'Keluar dari Portal Petugas',
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFDC4444),
                          backgroundColor: const Color(0xFFFFF5F5),
                          side: const BorderSide(
                            color: Color(0xFFFFD5D5),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  // =============================================
  // KARTU IDENTITAS
  // =============================================
  Widget _buildKartuIdentitas() {
    final nama =
        profil['nama_pengguna']?.toString() ?? 'Petugas';

    final id =
        profil['id_pengguna']?.toString() ?? '-';

    final jabatan =
        profil['jabatan']?.toString() ?? '-';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF2862E9),
            Color(0xFF17358F),
            Color(0xFF10182F),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(23),
        boxShadow: [
          BoxShadow(
            color: biru.withOpacity(0.20),
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 67,
                height: 67,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.35),
                    width: 1.5,
                  ),
                ),
                child: const Icon(
                  Icons.engineering_rounded,
                  color: Colors.white,
                  size: 38,
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nama,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      'ID Pengguna: $id',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFFBBD6FF),
                        fontWeight: FontWeight.w600,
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
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.circle,
                      size: 7,
                      color: Color(0xFF16A34A),
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Aktif',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF15803D),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Container(
            width: double.infinity,
            height: 1,
            color: Colors.white.withOpacity(0.20),
          ),

          const SizedBox(height: 15),

          Row(
            children: [
              const Icon(
                Icons.build_circle_outlined,
                color: Color(0xFFBBD6FF),
                size: 19,
              ),

              const SizedBox(width: 9),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'JABATAN',
                      style: TextStyle(
                        fontSize: 9,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFBBD6FF),
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      jabatan,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =============================================
  // INFORMASI PEKERJAAN
    // =============================================
  Widget _buildKartuInformasi() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: garis),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E3A5F).withOpacity(0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildInfoRow(
            icon: Icons.email_outlined,
            title: 'Email',
            value: profil['email']?.toString() ?? '-',
          ),

          _buildDivider(),

          _buildInfoRow(
            icon: Icons.handyman_outlined,
            title: 'Keahlian',
            value: profil['keahlian']?.toString() ?? '-',
          ),

          _buildDivider(),

          _buildInfoRow(
            icon: Icons.phone_outlined,
            title: 'Nomor Telepon',
            value: profil['no_telepon']?.toString() ?? '-',
          ),
        ],
      ),
    );
  }
  
  Widget _buildInfoRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: Row(
        children: [
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF4FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              size: 19,
              color: biru,
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF8295B2),
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF26334A),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      thickness: 0.8,
      color: garis,
    );
  }

  // =============================================
  // ERROR
  // =============================================

  Widget _buildError() {
    return Center(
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
              'Gagal Memuat Profil',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              _errorMessage ?? 'Terjadi kesalahan.',
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: _muatProfil,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
