import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../services/attendance_service.dart';
import '../services/auth_service.dart';
import '../utils/location_helper.dart';
import '../utils/user_manager.dart';
import 'history_page.dart';
import 'profile_page.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  final AttendanceService _attendanceService = AttendanceService();
  final AuthService _authService = AuthService();
  Position? _currentPosition;
  File? _photo;
  String _message = '';
  Map<String, dynamic>? _user;
  bool _loadingCheckIn = false;
  bool _loadingCheckOut = false;
  final MapController _mapController = MapController();

  // ------------------- Message helper -------------------
  void _showMessage(String message, {int seconds = 3}) {
    if (!mounted) return;
    setState(() => _message = message);

    Future.delayed(Duration(seconds: seconds), () {
      if (mounted) setState(() => _message = '');
    });
  }

  // ------------------- User -------------------
  Future<void> _loadUser() async {
    final user = await UserManager.getUser();
    setState(() => _user = user);
  }

  // ------------------- Lokasi -------------------
  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showMessage('GPS belum aktif, membuka pengaturan...');
      await Geolocator.openLocationSettings();
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _showMessage('Izin lokasi ditolak.');
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _showMessage('Izin lokasi permanen ditolak, ubah di Settings.');
      return;
    }

    try {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() => _currentPosition = pos);

      // pindahkan peta otomatis
      _mapController.move(
        LatLng(pos.latitude, pos.longitude),
        17.0,
      );
    } catch (e) {
      _showMessage('Gagal ambil lokasi: $e', seconds: 5);
    }
  }

  // ------------------- Selfie -------------------
  Future<void> _takeSelfie() async {
    final picker = ImagePicker();
    final XFile? picked =
        await picker.pickImage(source: ImageSource.camera, imageQuality: 75);
    if (picked != null) {
      setState(() => _photo = File(picked.path));
    }
  }

  // ------------------- Check-in -------------------
  Future<void> _checkIn() async {
    await _takeSelfie();
    if (_photo == null) return;

    setState(() => _loadingCheckIn = true);
    try {
      final pos = await LocationHelper.determinePosition();
      final loc = '${pos.latitude},${pos.longitude}';
      final resp =
          await _attendanceService.checkIn(photoFile: _photo!, location: loc);
      setState(() {
        _currentPosition = pos;
        _photo = null;
      });
      _showMessage(resp.data['message'] ?? 'Check-in berhasil');
    } catch (e) {
      _showMessage('Check-in gagal: ${e.toString()}', seconds: 5);
    } finally {
      setState(() => _loadingCheckIn = false);
    }
  }

  // ------------------- Check-out -------------------
  Future<void> _checkOut() async {
    await _takeSelfie();
    if (_photo == null) return;

    setState(() => _loadingCheckOut = true);
    try {
      final pos = await LocationHelper.determinePosition();
      final loc = '${pos.latitude},${pos.longitude}';
      final resp =
          await _attendanceService.checkOut(photoFile: _photo!, location: loc);
      setState(() {
        _currentPosition = pos;
        _photo = null;
      });
      _showMessage(resp.data['message'] ?? 'Check-out berhasil');
    } catch (e) {
      _showMessage('Check-out gagal: ${e.toString()}', seconds: 5);
    } finally {
      setState(() => _loadingCheckOut = false);
    }
  }

  // ------------------- Logout -------------------
  void _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  void initState() {
    super.initState();
    _loadUser();
    _getCurrentLocation();
  }

  void _onTabSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      _buildHomeTab(),
      const HistoryPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0078D4), Color(0xFF00A0FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Text(
          'SATERA',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: tabs[_selectedIndex],
      bottomNavigationBar: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            selectedItemColor: Colors.blue,
            unselectedItemColor: Colors.grey,
            backgroundColor: Colors.white,
            elevation: 0,
            type: BottomNavigationBarType.fixed,
            onTap: _onTabSelected,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
              BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Riwayat'),
              BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------- Home Tab -------------------
  Widget _buildHomeTab() {
    final name = _user != null ? (_user!['name'] ?? '') : '';
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            'Halo, ${name.isNotEmpty ? name : "Pegawai"} 👋',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey[200],
              border: Border.all(color: Colors.grey.shade400),
            ),
            child: _photo != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(_photo!, fit: BoxFit.cover),
                  )
                : const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.camera_alt, size: 48, color: Colors.grey),
                        Text('Selfie akan muncul di sini'),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          if (_currentPosition != null)
            Container(
              height: 220,
              child: FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: LatLng(
                      _currentPosition!.latitude, _currentPosition!.longitude),
                  initialZoom: 17.0,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag,
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                    subdomains: const ['a', 'b', 'c'],
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: LatLng(
                            _currentPosition!.latitude, _currentPosition!.longitude),
                        width: 60,
                        height: 60,
                        child: const Icon(Icons.location_pin, color: Colors.red, size: 40),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _loadingCheckIn ? null : _checkIn,
                icon: _loadingCheckIn
                    ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.login),
                label: const Text('Check In'),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _loadingCheckOut ? null : _checkOut,
                icon: _loadingCheckOut
                    ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.logout),
                label: const Text('Check Out'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_message.isNotEmpty)
            Text(_message,
                style: const TextStyle(color: Colors.blueAccent, fontSize: 14)),
        ],
      ),
    );
  }
}
