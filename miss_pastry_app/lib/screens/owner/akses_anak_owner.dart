import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AksesAnakOwnerScreen extends StatefulWidget {
  const AksesAnakOwnerScreen({super.key});

  @override
  State<AksesAnakOwnerScreen> createState() => _AksesAnakOwnerScreenState();
}

class _AksesAnakOwnerScreenState extends State<AksesAnakOwnerScreen> {
  static const Color _bgCream = Color(0xFFFDF5F5);
  static const Color _primaryPeach = Color(0xFFC76B54);
  static const Color _textDark = Color(0xFF2C1A16);
  static const Color _textBrown = Color(0xFF8B5A50);
  static const Color _pastelGreen = Color(0xFFE3F2E1);
  static const Color _pastelGreenText = Color(0xFF2E7D32);
  static const Color _borderSoft = Color(0xFFF2E2DF);

  // Data dummy sementara (nanti diintegrasikan ke API/database)
  bool _lihatLaporanKeuangan = false; // Default: OFF
  bool _lihatResepDanTakaran = true; // Default: ON

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgCream,
      appBar: AppBar(
        backgroundColor: _bgCream,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: _textDark),
        title: Text(
          'Izin Akses Anak Owner',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: _textDark,
          ),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontalPadding = constraints.maxWidth > 600 ? 32.0 : 16.0;
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 16,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 540),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kelola hak akses operasional untuk Anak Owner di Miss Pastry.',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: _textBrown,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: _borderSoft),
                          boxShadow: [
                            BoxShadow(
                              color: _primaryPeach.withValues(alpha: 0.08),
                              blurRadius: 14,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Satu kartu profil: Raka Melati
                            Row(
                              children: [
                                Container(
                                  width: 54,
                                  height: 54,
                                  decoration: const BoxDecoration(
                                    color: _pastelGreen,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      'RM',
                                      style: GoogleFonts.poppins(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: _pastelGreenText,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Raka Melati',
                                        style: GoogleFonts.poppins(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: _textDark,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _pastelGreen,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          'Anak Owner',
                                          style: GoogleFonts.poppins(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w500,
                                            color: _pastelGreenText,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Divider(height: 1, color: _borderSoft),
                            ),
                            Text(
                              'Pengaturan Izin Akses',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: _textDark,
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Toggle 1: Lihat Laporan Keuangan (Default: OFF)
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              activeThumbColor: Colors.white,
                              activeTrackColor: _primaryPeach,
                              title: Text(
                                'Lihat Laporan Keuangan',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: _textDark,
                                ),
                              ),
                              subtitle: Text(
                                _lihatLaporanKeuangan
                                    ? 'Aktif • Dapat melihat pemasukan & laba'
                                    : 'Nonaktif • Hanya Owner yang dapat melihat',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: _textBrown,
                                ),
                              ),
                              value: _lihatLaporanKeuangan,
                              onChanged: (value) {
                                setState(() {
                                  _lihatLaporanKeuangan = value;
                                });
                              },
                            ),
                            const Divider(height: 12, color: _borderSoft),
                            // Toggle 2: Lihat Resep & Takaran (Default: ON)
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              activeThumbColor: Colors.white,
                              activeTrackColor: _primaryPeach,
                              title: Text(
                                'Lihat Resep & Takaran',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: _textDark,
                                ),
                              ),
                              subtitle: Text(
                                _lihatResepDanTakaran
                                    ? 'Aktif • Dapat melihat takaran bahan produksi'
                                    : 'Nonaktif • Akses resep disembunyikan',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: _textBrown,
                                ),
                              ),
                              value: _lihatResepDanTakaran,
                              onChanged: (value) {
                                setState(() {
                                  _lihatResepDanTakaran = value;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
