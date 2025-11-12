import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../utils/user_manager.dart';
import '../utils/token_manager.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final AuthService _authService = AuthService();
  Map<String, dynamic>? _user;
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _currentPassController = TextEditingController();
  final TextEditingController _newPassController = TextEditingController();
  final TextEditingController _confirmPassController = TextEditingController();
  bool _loadingChange = false;

  // Toggle visibility
  bool _showCurrent = false;
  bool _showNew = false;
  bool _showConfirm = false;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await UserManager.getUser();
    setState(() => _user = user);
  }

  void _logout() async {
    await _authService.logout();
    await TokenManager.clear();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loadingChange = true);

    try {
      final resp = await _authService.changePassword(
        currentPassword: _currentPassController.text,
        newPassword: _newPassController.text,
        newPasswordConfirmation: _confirmPassController.text,
      );

      if (resp.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(resp.data['message'] ?? 'Password berhasil diubah'),
            backgroundColor: Colors.green,
          ),
        );
        _currentPassController.clear();
        _newPassController.clear();
        _confirmPassController.clear();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(resp.data['message'] ?? 'Gagal mengubah password'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengubah password: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _loadingChange = false);
    }
  }

  InputDecoration _buildInputDecoration({required String label, required IconData icon, bool? isObscured, void Function()? toggle}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: const OutlineInputBorder(),
      suffixIcon: toggle != null
          ? IconButton(
              icon: Icon(isObscured! ? Icons.visibility_off : Icons.visibility),
              onPressed: toggle,
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Profil info
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.lightBlueAccent, Colors.blue],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  child: Icon(Icons.person, size: 40),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_user?['name'] ?? 'Memuat...',
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                      const SizedBox(height: 4),
                      Text(_user?['email'] ?? _user?['phone'] ?? '',
                          style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.logout, color: Colors.white),
                  onPressed: _logout,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Form ganti password
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 5,
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const Text('Ganti Password',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _currentPassController,
                    obscureText: !_showCurrent,
                    decoration: _buildInputDecoration(
                        label: 'Password Saat Ini',
                        icon: Icons.lock,
                        isObscured: !_showCurrent,
                        toggle: () => setState(() => _showCurrent = !_showCurrent)),
                    validator: (v) => v == null || v.isEmpty ? 'Masukkan password saat ini' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _newPassController,
                    obscureText: !_showNew,
                    decoration: _buildInputDecoration(
                        label: 'Password Baru',
                        icon: Icons.lock_outline,
                        isObscured: !_showNew,
                        toggle: () => setState(() => _showNew = !_showNew)),
                    validator: (v) => v == null || v.isEmpty ? 'Masukkan password baru' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _confirmPassController,
                    obscureText: !_showConfirm,
                    decoration: _buildInputDecoration(
                        label: 'Konfirmasi Password Baru',
                        icon: Icons.lock_outline,
                        isObscured: !_showConfirm,
                        toggle: () => setState(() => _showConfirm = !_showConfirm)),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Konfirmasi password';
                      if (v != _newPassController.text) return 'Password tidak sama';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _loadingChange
                      ? const CircularProgressIndicator()
                      : ElevatedButton.icon(
                          onPressed: _changePassword,
                          icon: const Icon(Icons.save),
                          label: const Text('Simpan'),
                          style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
