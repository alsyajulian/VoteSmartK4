import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:votesmartk4/models/user_model.dart';

class ProfileScreen extends StatefulWidget {
    final String title;
  final int kandidatId;
  final String nama;
  final String visi;
  final List<String> misi;
  final String kategori;
  final UserModel? user; // ← ganti jadi nullable
  final bool canVote;    // ← TAMBAHKAN INI

  const ProfileScreen({
    super.key,
    required this.title,
    required this.kandidatId,
    required this.nama,
    required this.visi,
    required this.misi,
    required this.kategori,
    this.user,            // ← nullable
    this.canVote = true,  // ← default true (bisa voting)
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _selectedTab = 0;
  bool _isVoting = false;

final String _baseUrl = 'http://localhost:8080/latihanvotesmartk4_api';

  /// TODO: Ganti ini dengan user yang login (bisa pakai Provider/global nanti)
  /// Untuk sementara, kita pakai user Adellia (id=1)

  Future<void> _submitVote() async {
    setState(() {
      _isVoting = true;
    });

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/vote.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': widget.user!.id,
          'kandidat_id': widget.kandidatId,
          'kategori': widget.kategori,
        }),
      );

      final data = jsonDecode(response.body);

      if (!mounted) return;

      if (data['success']) {
        Navigator.pop(context); // tutup dialog
        Navigator.pop(context, {
          'voted': true,
          'kategori': widget.kategori,
          'nama': widget.nama,
        });
      } else {
        Navigator.pop(context); // tutup dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('⚠️ ${data['message']}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal terhubung ke server'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isVoting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 50, bottom: 30),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF01367A), Color(0xFF0245A3), Color(0xFF0355C4)],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16, bottom: 20),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                Text(
                  widget.title,
                  style: GoogleFonts.inter(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadius.circular(60),
                  child: Image.asset(
                    'assets/images/kandidat1.png',
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(60),
                          border: Border.all(color: Colors.white.withOpacity(0.4), width: 3),
                        ),
                        child: Icon(Icons.person, size: 50, color: Colors.white.withOpacity(0.7)),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  widget.nama,
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Tab
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              color: const Color(0xFFE3EBF6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _buildTab(label: 'Visi', index: 0),
                _buildTab(label: 'Misi', index: 1),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Konten
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _selectedTab == 0
                    ? _buildVisiContent()
                    : _buildMisiContent(),
              ),
            ),
          ),

          // ── Tombol Voting (hanya muncul kalau canVote = true) ──
          if (widget.canVote)
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isVoting ? null : _showConfirmDialog,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0245A3),
                    disabledBackgroundColor: const Color(0xFF0245A3).withOpacity(0.5),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isVoting
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.how_to_vote_rounded, size: 20),
                            const SizedBox(width: 10),
                            Text(
                              'Voting',
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showConfirmDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Konfirmasi', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        content: Text(
          'Apakah kamu yakin memilih ${widget.nama}?',
          style: GoogleFonts.inter(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Batal', style: GoogleFonts.inter(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: _submitVote,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0245A3),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(
              'Ya, Pilih',
              style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab({required String label, required int index}) {
    bool isActive = _selectedTab == index;
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _selectedTab = index),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: isActive ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              boxShadow: isActive ? [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8)] : null,
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: isActive ? const Color(0xFF0245A3) : const Color(0xFF0245A3).withOpacity(0.5),
                fontSize: 15,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVisiContent() {
    return Container(
      key: const ValueKey('visi'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF0245A3).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.visibility_rounded, color: Color(0xFF0245A3), size: 20),
              ),
              const SizedBox(width: 12),
              Text('Visi', style: GoogleFonts.inter(color: const Color(0xFF0245A3), fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const Divider(height: 24, color: Color(0xFFE3EBF6)),
          Text(widget.visi, style: GoogleFonts.inter(color: const Color(0xFF1A1A2E), fontSize: 15, height: 1.6), textAlign: TextAlign.justify),
        ],
      ),
    );
  }

  Widget _buildMisiContent() {
    return Container(
      key: const ValueKey('misi'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF0245A3).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.track_changes_rounded, color: Color(0xFF0245A3), size: 20),
              ),
              const SizedBox(width: 12),
              Text('Misi', style: GoogleFonts.inter(color: const Color(0xFF0245A3), fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const Divider(height: 24, color: Color(0xFFE3EBF6)),
          ...widget.misi.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('- ', style: GoogleFonts.inter(color: const Color(0xFF0245A3), fontSize: 15, fontWeight: FontWeight.bold)),
                    Expanded(child: Text(item, style: GoogleFonts.inter(color: const Color(0xFF1A1A2E), fontSize: 15, height: 1.5))),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}