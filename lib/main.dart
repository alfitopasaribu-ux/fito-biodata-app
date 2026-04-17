import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;

void main() => runApp(const MyApp());

// ═══════════════════════════════════════════════
// APP
// ═══════════════════════════════════════════════
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Profil Mahasiswa',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'monospace',
        scaffoldBackgroundColor: const Color(0xFF090B1A),
        // ignore: prefer_const_constructors
        colorScheme: ColorScheme.dark(
          primary: const Color(0xFF7C4DFF),
          secondary: const Color(0xFF00E5FF),
          surface: const Color(0xFF0D1033),
        ),
      ),
      home: const AppShell(),
    );
  }
}

// ═══════════════════════════════════════════════
// MODEL
// ═══════════════════════════════════════════════
class ProfilModel {
  String nama;
  String nim;
  String prodi;
  String angkatan;
  String email;
  String phone;
  String lokasi;
  String alamatLengkap;
  Uint8List? fotoBytes;
  List<Uint8List> galeri;
  LatLng? koordinat;

  ProfilModel({
    this.nama = '',
    this.nim = '',
    this.prodi = '',
    this.angkatan = '',
    this.email = '',
    this.phone = '',
    this.lokasi = '',
    this.alamatLengkap = '',
    this.fotoBytes,
    List<Uint8List>? galeri,
    this.koordinat,
  }) : galeri = galeri ?? [];

  bool get isEmpty => nama.isEmpty && nim.isEmpty;
}

// ═══════════════════════════════════════════════
// APP SHELL — Bottom Nav + State Management
// ═══════════════════════════════════════════════
class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;
  ProfilModel _profil = ProfilModel();

  void _updateProfil(ProfilModel p) => setState(() => _profil = p);

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(profil: _profil, onEdit: () => _bukaInputProfil(context)),
      ProfilePage(profil: _profil, onEdit: () => _bukaInputProfil(context)),
      const AboutPage(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF090B1A),
      body: Stack(
        children: [
          const GalaxyBackground(),
          pages[_tab],
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Future<void> _bukaInputProfil(BuildContext context) async {
    final result = await Navigator.push<ProfilModel>(
      context,
      MaterialPageRoute(
        builder: (_) => InputProfilPage(profil: _profil),
      ),
    );
    if (result != null) _updateProfil(result);
  }

  Widget _buildBottomNav() {
    const items = [
      {'icon': Icons.home_rounded, 'label': 'Home'},
      {'icon': Icons.person_rounded, 'label': 'Profile'},
      {'icon': Icons.info_rounded, 'label': 'About'},
    ];

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0D1033), Color(0xFF1A0A3D)],
        ),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.08))),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (i) {
              final selected = _tab == i;
              return GestureDetector(
                onTap: () => setState(() => _tab = i),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: selected
                      ? BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF7C4DFF).withOpacity(0.3),
                              const Color(0xFF00E5FF).withOpacity(0.1),
                            ],
                          ),
                        )
                      : null,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        items[i]['icon'] as IconData,
                        color: selected
                            ? const Color(0xFF00E5FF)
                            : Colors.white38,
                        size: 22,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        items[i]['label'] as String,
                        style: TextStyle(
                          fontSize: 10,
                          color: selected
                              ? const Color(0xFF00E5FF)
                              : Colors.white38,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════
// GALAXY BACKGROUND — Partikel bintang animasi
// ═══════════════════════════════════════════════
class GalaxyBackground extends StatefulWidget {
  const GalaxyBackground({super.key});
  @override
  State<GalaxyBackground> createState() => _GalaxyBackgroundState();
}

class _GalaxyBackgroundState extends State<GalaxyBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  final List<_Star> _stars = [];
  final Random _rng = Random();

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < 80; i++) {
      _stars.add(_Star(
        x: _rng.nextDouble(),
        y: _rng.nextDouble(),
        size: _rng.nextDouble() * 3 + 1,
        speed: _rng.nextDouble() * 0.0003 + 0.0001,
        color: _randomStarColor(),
        opacity: _rng.nextDouble() * 0.7 + 0.3,
      ));
    }
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )..repeat();
    _ctrl.addListener(() => setState(() {
          for (final s in _stars) {
            s.y -= s.speed;
            if (s.y < 0) {
              s.y = 1.0;
              s.x = _rng.nextDouble();
            }
          }
        }));
  }

  Color _randomStarColor() {
    final colors = [
      Colors.white,
      const Color(0xFF00E5FF),
      const Color(0xFF7C4DFF),
      const Color(0xFFFF4081),
      const Color(0xFFFFD740),
      const Color(0xFF69FF47),
    ];
    return colors[_rng.nextInt(colors.length)];
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: CustomPaint(painter: _StarPainter(_stars)),
    );
  }
}

class _Star {
  double x, y, size, speed, opacity;
  Color color;
  _Star({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.color,
    required this.opacity,
  });
}

class _StarPainter extends CustomPainter {
  final List<_Star> stars;
  _StarPainter(this.stars);

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in stars) {
      final paint = Paint()
        ..color = s.color.withOpacity(s.opacity)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
          Offset(s.x * size.width, s.y * size.height), s.size / 2, paint);
    }
  }

  @override
  bool shouldRepaint(_StarPainter old) => true;
}

// ═══════════════════════════════════════════════
// GALAXY CARD — Reusable card
// ═══════════════════════════════════════════════
class GalaxyCard extends StatelessWidget {
  final Widget child;
  final Color accentColor;
  final EdgeInsets? padding;

  const GalaxyCard({
    super.key,
    required this.child,
    this.accentColor = const Color(0xFF00E5FF),
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accentColor.withOpacity(0.12),
            const Color(0xFF090B1A).withOpacity(0.85),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withOpacity(0.25), width: 1),
      ),
      child: child,
    );
  }
}

// ═══════════════════════════════════════════════
// HOME PAGE
// ═══════════════════════════════════════════════
class HomePage extends StatelessWidget {
  final ProfilModel profil;
  final VoidCallback onEdit;
  const HomePage({super.key, required this.profil, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // AppBar style
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7C4DFF), Color(0xFF00E5FF)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.home_rounded,
                        color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Home',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  if (!profil.isEmpty)
                    GestureDetector(
                      onTap: onEdit,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          border: Border.all(
                              color: const Color(0xFF7C4DFF), width: 1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.edit_rounded,
                                color: Color(0xFF7C4DFF), size: 14),
                            SizedBox(width: 6),
                            Text('Edit',
                                style: TextStyle(
                                    color: Color(0xFF7C4DFF), fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            if (profil.isEmpty)
              _buildEmptyState(context)
            else
              _buildContent(context),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 100),
        child: Column(
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF7C4DFF).withOpacity(0.3),
                    const Color(0xFF00E5FF).withOpacity(0.1),
                  ],
                ),
                border: Border.all(
                    color: const Color(0xFF7C4DFF).withOpacity(0.5)),
              ),
              child: const Icon(Icons.person_add_rounded,
                  color: Color(0xFF7C4DFF), size: 48),
            ),
            const SizedBox(height: 20),
            const Text(
              'Belum ada data profil',
              style: TextStyle(
                  color: Colors.white70,
                  fontSize: 18,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap tombol di bawah untuk mengisi biodata',
              style: TextStyle(color: Colors.white38, fontSize: 13),
            ),
            const SizedBox(height: 28),
            GestureDetector(
              onTap: onEdit,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 28, vertical: 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7C4DFF), Color(0xFF00E5FF)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF7C4DFF).withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Text(
                  'Isi Biodata Sekarang',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Welcome card
        GalaxyCard(
          accentColor: const Color(0xFF00E5FF),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _GlitchText(
                text: 'welcome home ${profil.nama.split(' ').first.toLowerCase()}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Halo, saya ${profil.nama}.',
                style: const TextStyle(
                    color: Colors.white70, fontSize: 14, height: 1.5),
              ),
              if (profil.prodi.isNotEmpty)
                Text(
                  'Mahasiswa ${profil.prodi} angkatan ${profil.angkatan}.',
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 14, height: 1.5),
                ),
            ],
          ),
        ),

        const SizedBox(height: 16),
        const Text(
          'Info Singkat',
          style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),

        // Info grid 2x2
        Row(
          children: [
            Expanded(
              child: GalaxyCard(
                accentColor: const Color(0xFF00E5FF),
                child: _InfoTile(
                  icon: Icons.badge_rounded,
                  label: 'NIM',
                  value: profil.nim,
                  color: const Color(0xFF00E5FF),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GalaxyCard(
                accentColor: const Color(0xFF7C4DFF),
                child: _InfoTile(
                  icon: Icons.school_rounded,
                  label: 'Prodi',
                  value: profil.prodi,
                  color: const Color(0xFF7C4DFF),
                ),
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: GalaxyCard(
                accentColor: const Color(0xFFFF4081),
                child: _InfoTile(
                  icon: Icons.location_on_rounded,
                  label: 'Lokasi',
                  value: profil.lokasi.isNotEmpty
                      ? profil.lokasi
                      : 'Belum diisi',
                  color: const Color(0xFFFF4081),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GalaxyCard(
                accentColor: const Color(0xFF69FF47),
                child: _InfoTile(
                  icon: Icons.phone_rounded,
                  label: 'Phone',
                  value: profil.phone,
                  color: const Color(0xFF69FF47),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),
        Center(
          child: Text(
            '✦ Tap ikon di bawah untuk navigasi',
            style: TextStyle(
                color: Colors.white.withOpacity(0.25), fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _InfoTile(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 6),
        Text(label,
            style: TextStyle(
                color: color, fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(
          value.isEmpty ? '-' : value,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════
// PROFILE PAGE
// ═══════════════════════════════════════════════
class ProfilePage extends StatefulWidget {
  final ProfilModel profil;
  final VoidCallback onEdit;
  const ProfilePage({super.key, required this.profil, required this.onEdit});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  bool _flipped = false;
  late AnimationController _flipCtrl;
  late Animation<double> _flipAnim;

  @override
  void initState() {
    super.initState();
    _flipCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _flipAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _flipCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _flipCtrl.dispose();
    super.dispose();
  }

  void _toggleFlip() {
    setState(() => _flipped = !_flipped);
    _flipped ? _flipCtrl.forward() : _flipCtrl.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.profil;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
        child: Column(
          children: [
            // AppBar style
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7C4DFF), Color(0xFF00E5FF)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.person_rounded,
                        color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Profile',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: widget.onEdit,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: const Color(0xFF7C4DFF), width: 1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.edit_rounded,
                              color: Color(0xFF7C4DFF), size: 14),
                          SizedBox(width: 6),
                          Text('Edit',
                              style: TextStyle(
                                  color: Color(0xFF7C4DFF), fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (p.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 80),
                child: Column(
                  children: [
                    Icon(Icons.person_off_rounded,
                        color: Colors.white24, size: 64),
                    const SizedBox(height: 16),
                    const Text('Profil belum diisi',
                        style:
                            TextStyle(color: Colors.white38, fontSize: 16)),
                  ],
                ),
              )
            else ...[
              // Foto profil dengan glow
              _buildFotoGlow(p),
              const SizedBox(height: 16),

              // Nama + email
              _GlitchText(
                text: p.nama,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(p.email,
                  style: const TextStyle(
                      color: Color(0xFF7C4DFF), fontSize: 13)),
              const SizedBox(height: 20),

              // Flip card
              GestureDetector(
                onTap: _toggleFlip,
                child: AnimatedBuilder(
                  animation: _flipAnim,
                  builder: (_, __) {
                    final angle = _flipAnim.value * pi;
                    final showFront = angle < pi / 2;
                    return Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..rotateY(angle),
                      child: showFront
                          ? _buildCardFront(p)
                          : Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.identity()..rotateY(pi),
                              child: _buildCardBack(p),
                            ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '🪪 Tap kartu untuk info lebih',
                style: TextStyle(
                    color: Colors.white.withOpacity(0.3), fontSize: 12),
              ),

              const SizedBox(height: 20),

              // Peta OSM
              _buildPeta(p),

              // Galeri
              if (p.galeri.isNotEmpty) _buildGaleri(p),

              const SizedBox(height: 20),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFotoGlow(ProfilModel p) {
    return Container(
      width: 110,
      height: 110,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFF7C4DFF), Color(0xFF00E5FF), Color(0xFFFF4081)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C4DFF).withOpacity(0.6),
            blurRadius: 30,
            spreadRadius: 2,
          ),
        ],
      ),
      padding: const EdgeInsets.all(3),
      child: CircleAvatar(
        radius: 52,
        backgroundColor: const Color(0xFF0D1033),
        backgroundImage:
            p.fotoBytes != null ? MemoryImage(p.fotoBytes!) : null,
        child: p.fotoBytes == null
            ? const Icon(Icons.person_rounded,
                size: 52, color: Colors.white54)
            : null,
      ),
    );
  }

  Widget _buildCardFront(ProfilModel p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF00E5FF).withOpacity(0.1),
            const Color(0xFF0D1033),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: const Color(0xFF00E5FF).withOpacity(0.3), width: 1),
      ),
      child: Column(
        children: [
          Container(
            height: 2,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF00E5FF), Color(0xFFFF4081)],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _CardRow(icon: Icons.badge_rounded, text: 'NIM: ${p.nim}', color: const Color(0xFF00E5FF)),
          _CardRow(icon: Icons.school_rounded, text: p.prodi, color: const Color(0xFF7C4DFF)),
          _CardRow(icon: Icons.email_rounded, text: p.email, color: const Color(0xFFFF4081)),
          _CardRow(icon: Icons.phone_rounded, text: p.phone, color: const Color(0xFF69FF47)),
          _CardRow(icon: Icons.location_on_rounded, text: p.lokasi.isNotEmpty ? p.lokasi : '-', color: const Color(0xFFFFD740)),
          const SizedBox(height: 12),
          Container(
            height: 2,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFFD740), Color(0xFF00E5FF)],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardBack(ProfilModel p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF7C4DFF).withOpacity(0.15),
            const Color(0xFF0D1033),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: const Color(0xFF7C4DFF).withOpacity(0.3), width: 1),
      ),
      child: Column(
        children: [
          const Text('✦ Info Tambahan',
              style: TextStyle(
                  color: Color(0xFF7C4DFF),
                  fontSize: 16,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          _CardRow(icon: Icons.calendar_today_rounded, text: 'Angkatan ${p.angkatan}', color: const Color(0xFF00E5FF)),
          _CardRow(icon: Icons.home_rounded, text: p.alamatLengkap.isNotEmpty ? p.alamatLengkap : p.lokasi, color: const Color(0xFFFF4081)),
          const SizedBox(height: 8),
          Text(
            '${p.galeri.length} foto di galeri',
            style: const TextStyle(color: Colors.white38, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildPeta(ProfilModel p) {
    final koordinat = p.koordinat ?? const LatLng(-8.7120097, 115.2005811);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Lokasi Alamat',
          style: TextStyle(
              color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                  color: const Color(0xFF00E5FF).withOpacity(0.3), width: 1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: SizedBox(
              height: 200,
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: koordinat,
                  initialZoom: 16,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.profil',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: koordinat,
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.location_on,
                          color: Color(0xFF7C4DFF),
                          size: 36,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            const Icon(Icons.location_on_rounded,
                size: 12, color: Color(0xFF7C4DFF)),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                p.lokasi.isNotEmpty ? p.lokasi : 'Gang Taruna, Pemogan, Bali',
                style: const TextStyle(
                    fontSize: 11, color: Colors.white38),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGaleri(ProfilModel p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        const Text(
          'Galeri Foto',
          style: TextStyle(
              color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: p.galeri.length,
          itemBuilder: (context, i) => GestureDetector(
            onTap: () => _lihatFoto(context, i, p),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.memory(p.galeri[i], fit: BoxFit.cover),
            ),
          ),
        ),
      ],
    );
  }

  void _lihatFoto(BuildContext context, int index, ProfilModel p) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            Center(
                child: InteractiveViewer(
                    child: Image.memory(p.galeri[index]))),
            Positioned(
              top: 16,
              right: 16,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                      color: Colors.white24, shape: BoxShape.circle),
                  child: const Icon(Icons.close,
                      color: Colors.white, size: 22),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  const _CardRow({required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text,
                style:
                    const TextStyle(color: Colors.white, fontSize: 14)),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════
// ABOUT PAGE
// ═══════════════════════════════════════════════
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7C4DFF), Color(0xFF00E5FF)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.info_rounded,
                        color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  const Text('About',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ),

            // Logo
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF7C4DFF), Color(0xFF00E5FF)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF7C4DFF).withOpacity(0.5),
                    blurRadius: 30,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(Icons.person_rounded,
                  color: Colors.white, size: 48),
            ),
            const SizedBox(height: 16),
            const Text(
              'Profil Mahasiswa App',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            const Text(
              'Versi 1.0.0',
              style: TextStyle(color: Color(0xFF00E5FF), fontSize: 13),
            ),
            const SizedBox(height: 24),

            GalaxyCard(
              accentColor: const Color(0xFF00E5FF),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Deskripsi',
                      style: TextStyle(
                          color: Color(0xFF00E5FF),
                          fontSize: 14,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.description_rounded,
                          color: Color(0xFF00E5FF), size: 20),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Aplikasi profil mahasiswa berbasis Flutter dengan animasi galaxy, efek glitch, typewriter, dan flip card interaktif.',
                          style:
                              TextStyle(color: Colors.white70, height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            GalaxyCard(
              accentColor: const Color(0xFF7C4DFF),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Teknologi',
                      style: TextStyle(
                          color: Color(0xFF7C4DFF),
                          fontSize: 14,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.code_rounded,
                          color: Color(0xFF7C4DFF), size: 20),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Flutter • Dart',
                              style: TextStyle(color: Colors.white70)),
                          Text('Galaxy Particle Animation',
                              style: TextStyle(color: Colors.white70)),
                          Text('Glitch & Typewriter Effect',
                              style: TextStyle(color: Colors.white70)),
                          Text('Flip Card 3D',
                              style: TextStyle(color: Colors.white70)),
                          Text('OpenStreetMap (flutter_map)',
                              style: TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            GalaxyCard(
              accentColor: const Color(0xFFFF4081),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Developer',
                      style: TextStyle(
                          color: Color(0xFFFF4081),
                          fontSize: 14,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.person_rounded,
                          color: Color(0xFFFF4081), size: 20),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Alfito Natanael Pasaribu',
                              style: TextStyle(color: Colors.white70)),
                          Text('NIM: 230010142',
                              style: TextStyle(color: Colors.white70)),
                          Text('Sistem Komputer — 2023',
                              style: TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════
// GLITCH TEXT EFFECT
// ═══════════════════════════════════════════════
class _GlitchText extends StatefulWidget {
  final String text;
  final TextStyle style;
  const _GlitchText({required this.text, required this.style});

  @override
  State<_GlitchText> createState() => _GlitchTextState();
}

class _GlitchTextState extends State<_GlitchText> {
  Timer? _timer;
  String _display = '';
  int _idx = 0;
  static const _chars =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
  final Random _rng = Random();

  @override
  void initState() {
    super.initState();
    _startTypewriter();
  }

  void _startTypewriter() {
    _display = '';
    _idx = 0;
    _timer = Timer.periodic(const Duration(milliseconds: 60), (t) {
      if (_idx >= widget.text.length) {
        setState(() => _display = widget.text);
        t.cancel();
        return;
      }
      setState(() {
        _display = widget.text.substring(0, _idx) +
            _chars[_rng.nextInt(_chars.length)];
      });
      _idx++;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _display.isEmpty ? widget.text : _display,
      style: widget.style,
    );
  }
}

// ═══════════════════════════════════════════════
// INPUT PROFIL PAGE — Form biodata lengkap
// ═══════════════════════════════════════════════
class InputProfilPage extends StatefulWidget {
  final ProfilModel profil;
  const InputProfilPage({super.key, required this.profil});

  @override
  State<InputProfilPage> createState() => _InputProfilPageState();
}

class _InputProfilPageState extends State<InputProfilPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaCtrl;
  late TextEditingController _nimCtrl;
  late TextEditingController _prodiCtrl;
  late TextEditingController _angkatanCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _alamatCtrl;

  Uint8List? _fotoBytes;
  final List<Uint8List> _galeri = [];
  final ImagePicker _picker = ImagePicker();
  final MapController _mapCtrl = MapController();

  static const LatLng _defaultLatLng = LatLng(-8.7120097, 115.2005811);
  LatLng _koordinat = _defaultLatLng;
  String _labelLokasi = 'Gang Taruna, Pemogan, Bali';
  bool _isGeocoding = false;
  DateTime? _lastTyped;

  static const List<String> _namaBulan = [
    '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  @override
  void initState() {
    super.initState();
    final p = widget.profil;
    _namaCtrl = TextEditingController(text: p.nama);
    _nimCtrl = TextEditingController(text: p.nim);
    _prodiCtrl = TextEditingController(text: p.prodi);
    _angkatanCtrl = TextEditingController(text: p.angkatan);
    _emailCtrl = TextEditingController(text: p.email);
    _phoneCtrl = TextEditingController(text: p.phone);
    _alamatCtrl = TextEditingController(text: p.alamatLengkap);
    _fotoBytes = p.fotoBytes;
    _galeri.addAll(p.galeri);
    if (p.koordinat != null) _koordinat = p.koordinat!;
    if (p.lokasi.isNotEmpty) _labelLokasi = p.lokasi;
    _alamatCtrl.addListener(_onAlamatChanged);
  }

  @override
  void dispose() {
    _alamatCtrl.removeListener(_onAlamatChanged);
    for (final c in [_namaCtrl, _nimCtrl, _prodiCtrl, _angkatanCtrl, _emailCtrl, _phoneCtrl, _alamatCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  void _onAlamatChanged() {
    final teks = _alamatCtrl.text.trim();
    if (teks.isEmpty) {
      setState(() {
        _koordinat = _defaultLatLng;
        _labelLokasi = 'Gang Taruna, Pemogan, Bali';
        _isGeocoding = false;
      });
      _mapCtrl.move(_defaultLatLng, 17);
      return;
    }
    _lastTyped = DateTime.now();
    final thisTyped = _lastTyped;
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (_lastTyped == thisTyped && mounted) _cariLokasi(teks);
    });
  }

  Future<void> _cariLokasi(String alamat) async {
    if (alamat.length < 5) return;
    setState(() => _isGeocoding = true);
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/search'
        '?q=${Uri.encodeComponent(alamat)}&format=json&limit=1&addressdetails=1',
      );
      final res = await http.get(uri, headers: {
        'User-Agent': 'ProfilMahasiswaApp/1.0',
        'Accept-Language': 'id,en',
      }).timeout(const Duration(seconds: 8));
      if (!mounted) return;
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        if (data.isNotEmpty) {
          final lat = double.parse(data[0]['lat'].toString());
          final lon = double.parse(data[0]['lon'].toString());
          final display = data[0]['display_name'] as String;
          final label = display.split(', ').take(3).join(', ');
          final loc = LatLng(lat, lon);
          setState(() {
            _koordinat = loc;
            _labelLokasi = label;
            _isGeocoding = false;
          });
          _mapCtrl.move(loc, 16);
        } else {
          setState(() {
            _labelLokasi = 'Lokasi tidak ditemukan';
            _isGeocoding = false;
          });
        }
      }
    } catch (_) {
      if (mounted) setState(() => _isGeocoding = false);
    }
  }

  Future<void> _ambilFoto(ImageSource source) async {
    final XFile? f = await _picker.pickImage(
        source: source, imageQuality: 85, maxWidth: 800);
    if (f != null) {
      final bytes = await f.readAsBytes();
      setState(() => _fotoBytes = bytes);
    }
  }

  Future<void> _tambahGaleri() async {
    final files = await _picker.pickMultiImage(imageQuality: 85);
    for (final f in files) {
      final bytes = await f.readAsBytes();
      if (mounted) setState(() => _galeri.add(bytes));
    }
  }

  Future<void> _pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2004, 1, 26),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      cancelText: 'Batal',
      confirmText: 'Pilih',
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
              primary: Color(0xFF7C4DFF),
              surface: Color(0xFF0D1033)),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      _angkatanCtrl.text =
          '${picked.day} ${_namaBulan[picked.month]} ${picked.year}';
    }
  }

  void _simpan() {
    if (_formKey.currentState!.validate()) {
      final hasil = ProfilModel(
        nama: _namaCtrl.text.trim(),
        nim: _nimCtrl.text.trim(),
        prodi: _prodiCtrl.text.trim(),
        angkatan: _angkatanCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        lokasi: _labelLokasi,
        alamatLengkap: _alamatCtrl.text.trim(),
        fotoBytes: _fotoBytes,
        galeri: List.from(_galeri),
        koordinat: _koordinat,
      );
      Navigator.pop(context, hasil);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090B1A),
      body: Stack(
        children: [
          const GalaxyBackground(),
          SafeArea(
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF7C4DFF).withOpacity(0.3),
                        const Color(0xFF090B1A),
                      ],
                    ),
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: const Color(0xFF7C4DFF).withOpacity(0.5)),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.arrow_back_rounded,
                              color: Colors.white, size: 20),
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Text(
                        'Input Biodata',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),

                // Form
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          // ── Foto Profil ──────────
                          Center(
                            child: Column(
                              children: [
                                GestureDetector(
                                  onTap: () => _ambilFoto(ImageSource.gallery),
                                  child: Container(
                                    width: 110,
                                    height: 110,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: const LinearGradient(
                                        colors: [Color(0xFF7C4DFF), Color(0xFF00E5FF)],
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF7C4DFF).withOpacity(0.4),
                                          blurRadius: 20,
                                        ),
                                      ],
                                    ),
                                    padding: const EdgeInsets.all(3),
                                    child: CircleAvatar(
                                      backgroundColor: const Color(0xFF0D1033),
                                      backgroundImage: _fotoBytes != null
                                          ? MemoryImage(_fotoBytes!)
                                          : null,
                                      child: _fotoBytes == null
                                          ? const Icon(Icons.add_a_photo_rounded,
                                              color: Colors.white54, size: 36)
                                          : null,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    _OutlineBtn(
                                      icon: Icons.camera_alt_rounded,
                                      label: 'Kamera',
                                      onTap: () => _ambilFoto(ImageSource.camera),
                                    ),
                                    const SizedBox(width: 12),
                                    _OutlineBtn(
                                      icon: Icons.photo_library_rounded,
                                      label: 'Galeri',
                                      onTap: () => _ambilFoto(ImageSource.gallery),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),
                          _sectionLabel('Data Diri'),
                          const SizedBox(height: 10),

                          _buildField(_namaCtrl, 'Nama Lengkap', Icons.person_rounded),
                          _buildField(_nimCtrl, 'NIM', Icons.badge_rounded),
                          _buildField(_prodiCtrl, 'Program Studi', Icons.school_rounded),

                          // Angkatan/tanggal
                          _GalaxyTextField(
                            controller: _angkatanCtrl,
                            label: 'Angkatan / Tanggal Lahir',
                            prefixIcon: Icons.calendar_today_rounded,
                            readOnly: false,
                            suffixIcon: GestureDetector(
                              onTap: _pilihTanggal,
                              child: const Icon(Icons.edit_calendar_rounded,
                                  color: Color(0xFF7C4DFF), size: 20),
                            ),
                            validator: (v) => (v == null || v.isEmpty)
                                ? 'Wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: 10),

                          _buildField(_emailCtrl, 'Email', Icons.email_rounded,
                              type: TextInputType.emailAddress),
                          _buildField(_phoneCtrl, 'Nomor Telepon', Icons.phone_rounded,
                              type: TextInputType.phone),

                          const SizedBox(height: 6),
                          _sectionLabel('Alamat'),
                          const SizedBox(height: 10),

                          // Alamat + geocoding
                          _GalaxyTextField(
                            controller: _alamatCtrl,
                            label: 'Alamat Lengkap',
                            prefixIcon: Icons.home_rounded,
                            maxLines: 2,
                            suffixIcon: _isGeocoding
                                ? const Padding(
                                    padding: EdgeInsets.all(10),
                                    child: SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Color(0xFF00E5FF),
                                      ),
                                    ),
                                  )
                                : const Icon(Icons.search_rounded,
                                    color: Colors.white38, size: 20),
                            helperText: 'Ketik alamat → peta otomatis pindah',
                            validator: (v) => (v == null || v.isEmpty)
                                ? 'Wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: 8),

                          // Peta
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                    color: const Color(0xFF00E5FF).withOpacity(0.3)),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: SizedBox(
                                height: 170,
                                child: FlutterMap(
                                  mapController: _mapCtrl,
                                  options: MapOptions(
                                    initialCenter: _defaultLatLng,
                                    initialZoom: 17,
                                  ),
                                  children: [
                                    TileLayer(
                                      urlTemplate:
                                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                      userAgentPackageName: 'com.example.profil',
                                    ),
                                    MarkerLayer(markers: [
                                      Marker(
                                        point: _koordinat,
                                        width: 36,
                                        height: 36,
                                        child: const Icon(Icons.location_on,
                                            color: Color(0xFF7C4DFF), size: 32),
                                      ),
                                    ]),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                _isGeocoding ? Icons.sync : Icons.info_outline,
                                size: 12,
                                color: _isGeocoding
                                    ? const Color(0xFF00E5FF)
                                    : Colors.white38,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  _isGeocoding
                                      ? 'Mencari lokasi...'
                                      : _labelLokasi,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: _isGeocoding
                                        ? const Color(0xFF00E5FF)
                                        : Colors.white38,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),
                          _sectionLabel('Galeri Foto'),
                          const SizedBox(height: 10),

                          // Galeri
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              _OutlineBtn(
                                icon: Icons.add_photo_alternate_rounded,
                                label: 'Tambah Foto',
                                onTap: _tambahGaleri,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          if (_galeri.isEmpty)
                            Container(
                              height: 80,
                              decoration: BoxDecoration(
                                border: Border.all(
                                    color: Colors.white12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Center(
                                child: Text('Belum ada foto',
                                    style: TextStyle(
                                        color: Colors.white24, fontSize: 13)),
                              ),
                            )
                          else
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 8,
                              ),
                              itemCount: _galeri.length,
                              itemBuilder: (ctx, i) => Stack(
                                fit: StackFit.expand,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.memory(_galeri[i],
                                        fit: BoxFit.cover),
                                  ),
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: GestureDetector(
                                      onTap: () => setState(
                                          () => _galeri.removeAt(i)),
                                      child: Container(
                                        width: 22,
                                        height: 22,
                                        decoration: const BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.close,
                                            size: 14, color: Colors.white),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          const SizedBox(height: 28),

                          // Tombol simpan
                          GestureDetector(
                            onTap: _simpan,
                            child: Container(
                              width: double.infinity,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF7C4DFF),
                                    Color(0xFF00E5FF)
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF7C4DFF)
                                        .withOpacity(0.5),
                                    blurRadius: 20,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: const Center(
                                child: Text(
                                  'SIMPAN PROFIL',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 18,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF7C4DFF), Color(0xFF00E5FF)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(label,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700)),
      ],
    );
  }

  Widget _buildField(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    TextInputType type = TextInputType.text,
  }) {
    return _GalaxyTextField(
      controller: ctrl,
      label: label,
      prefixIcon: icon,
      keyboardType: type,
      validator: (v) => (v == null || v.isEmpty) ? '$label wajib diisi' : null,
    );
  }
}

// ═══════════════════════════════════════════════
// GALAXY TEXT FIELD
// ═══════════════════════════════════════════════
class _GalaxyTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData prefixIcon;
  final TextInputType keyboardType;
  final int maxLines;
  final bool readOnly;
  final Widget? suffixIcon;
  final String? helperText;
  final String? Function(String?)? validator;

  const _GalaxyTextField({
    required this.controller,
    required this.label,
    required this.prefixIcon,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.readOnly = false,
    this.suffixIcon,
    this.helperText,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        readOnly: readOnly,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white38, fontSize: 13),
          prefixIcon: Icon(prefixIcon, color: const Color(0xFF7C4DFF), size: 20),
          suffixIcon: suffixIcon,
          helperText: helperText,
          helperStyle:
              TextStyle(color: Colors.white24, fontSize: 11),
          filled: true,
          fillColor: const Color(0xFF0D1033).withOpacity(0.8),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.white12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.white12),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: Color(0xFF7C4DFF), width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: Color(0xFFFF4081), width: 1),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: Color(0xFFFF4081), width: 1.5),
          ),
        ),
        validator: validator,
      ),
    );
  }
}

// ═══════════════════════════════════════════════
// OUTLINE BUTTON
// ═══════════════════════════════════════════════
class _OutlineBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _OutlineBtn(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          border:
              Border.all(color: const Color(0xFF7C4DFF).withOpacity(0.6)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFF7C4DFF), size: 16),
            const SizedBox(width: 6),
            Text(label,
                style: const TextStyle(
                    color: Color(0xFF7C4DFF), fontSize: 13)),
          ],
        ),
      ),
    );
  }
}