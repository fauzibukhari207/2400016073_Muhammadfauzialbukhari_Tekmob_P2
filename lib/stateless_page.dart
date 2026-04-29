import 'package:flutter/material.dart';
import 'stateful_page.dart';

class StatelessPage extends StatelessWidget {
  const StatelessPage({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    if (hour < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  String _getDate() {
    final now = DateTime.now();
    const days = ['Minggu','Senin','Selasa','Rabu','Kamis','Jumat','Sabtu'];
    const months = ['Januari','Februari','Maret','April','Mei','Juni',
      'Juli','Agustus','September','Oktober','November','Desember'];
    return '${days[now.weekday % 7]}, ${now.day} ${months[now.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF12121A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── WIDGET 1: Row - Header ───────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── WIDGET 2: Text - Sapaan ──────────────────
                      Text(
                        _getGreeting(),
                        style: const TextStyle(
                          color: Color(0xFF7C4DFF),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Fauzi',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                  // ── WIDGET 3: Container - Avatar ─────────────────
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFF7C4DFF).withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF7C4DFF).withValues(alpha: 0.4),
                        width: 1.5,
                      ),
                    ),
                    child: const Center(
                      child: Text(
                        'F',
                        style: TextStyle(
                          color: Color(0xFF7C4DFF),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 6),
              Text(
                _getDate(),
                style: const TextStyle(color: Colors.white38, fontSize: 13),
              ),
              const SizedBox(height: 40),

              // ── Progress Hari Ini ────────────────────────────────
              const Text(
                'Progress Hari Ini',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 16),

              // ── WIDGET 4: Container - Progress Card ──────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E2E),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: const [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '8 dari 18',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -1,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'tugas selesai',
                              style: TextStyle(
                                  color: Colors.white38, fontSize: 13),
                            ),
                          ],
                        ),
                        Text(
                          '44%',
                          style: TextStyle(
                            color: Color(0xFF7C4DFF),
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // ── WIDGET 5: LinearProgressIndicator ───────────
                    ClipRRect(
                      borderRadius: BorderRadius.circular(100),
                      child: const LinearProgressIndicator(
                        value: 0.44,
                        minHeight: 6,
                        backgroundColor: Color(0xFF2A2A3E),
                        valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFF7C4DFF)),
                      ),
                    ),
                    const SizedBox(height: 20),

                    Row(
                      children: [
                        const Icon(Icons.pending_outlined,
                            color: Colors.white38, size: 14),
                        const SizedBox(width: 6),
                        const Text('10 belum selesai',
                            style: TextStyle(
                                color: Colors.white38, fontSize: 12)),
                        const SizedBox(width: 12),
                        const Icon(Icons.flag_outlined,
                            color: Colors.white38, size: 14),
                        const SizedBox(width: 6),
                        const Text('3 prioritas tinggi',
                            style: TextStyle(
                                color: Colors.white38, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // ── Statistik ────────────────────────────────────────
              const Text(
                'Statistik',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 16),

              // ── WIDGET 6: Row - 3 Kartu Statistik ───────────────
              Row(
                children: [
                  _statCard(Icons.check_circle_outline, '8',
                      'Selesai', false),
                  _statCard(Icons.pending_outlined, '10',
                      'Belum Selesai', false),
                  _statCard(Icons.list_alt, '18',
                      'Total Tugas', true),
                ],
              ),

              const SizedBox(height: 32),

              // ── Kategori ─────────────────────────────────────────
              const Text(
                'Kategori',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 16),

              // ── WIDGET 7: ListView.builder - Daftar Kategori ─────
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 4,
                itemBuilder: (context, index) {
                  final labels = ['Kuliah','Pribadi','Belanja','Lainnya'];
                  final counts = ['8 tugas','3 tugas','5 tugas','2 tugas'];
                  final colors = [
                    const Color(0xFF7C4DFF),
                    const Color(0xFF03DAC6),
                    const Color(0xFFFFB74D),
                    const Color(0xFF90A4AE),
                  ];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E2E),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    // ── WIDGET 8: Row - Item Kategori ────────────
                    child: Row(
                      children: [
                        Container(
                          width: 4,
                          height: 36,
                          decoration: BoxDecoration(
                            color: colors[index],
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            labels[index],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(counts[index],
                            style: const TextStyle(
                                color: Colors.white38, fontSize: 13)),
                        const SizedBox(width: 12),
                        // ── WIDGET 9: Icon - Chevron ─────────────
                        const Icon(Icons.chevron_right,
                            color: Colors.white24, size: 20),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 32),

              // ── WIDGET 10: ElevatedButton - Navigasi ─────────────
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const StatefulPage()),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C4DFF),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Lihat Semua Tugas',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  // ── WIDGET 11: Helper - Kartu Statistik ───────────────────
  Widget _statCard(IconData icon, String value, String label, bool isLast) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.only(right: isLast ? 0 : 10),
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2E),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── WIDGET 12: Icon - Ikon Statistik ──────────────
            Icon(icon, color: const Color(0xFF7C4DFF), size: 20),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(color: Colors.white38, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}