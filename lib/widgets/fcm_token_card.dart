import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/notification_service.dart';

class FcmTokenCard extends StatefulWidget {
  const FcmTokenCard({super.key});

  @override
  State<FcmTokenCard> createState() => _FcmTokenCardState();
}

class _FcmTokenCardState extends State<FcmTokenCard> {
  String? _token;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadToken();
  }

  // Mengambil FCM Token
  Future<void> _loadToken() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final result = await NotificationService.getFCMToken();

      if (!mounted) return;

      setState(() {
        _token = result;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _isLoading = false;
      });

      debugPrint('Error FCM Token: $e');
    }
  }

  // Menyalin token
  Future<void> _copyToken() async {
    if (_token == null || _token!.isEmpty) return;

    await Clipboard.setData(
      ClipboardData(text: _token!),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('FCM Token berhasil disalin'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.notifications_active,
                  color: Colors.brown,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Firebase Installation ID (FID)',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(),
              )
            else if (_error != null)
              Text(
                'Gagal mengambil FCM Token: $_error',
                style: const TextStyle(color: Colors.red),
              )
            else if (_token == null || _token!.isEmpty)
              const Text('FCM Token belum tersedia')
            else
              SelectableText(
                _token!,
                style: const TextStyle(fontSize: 11),
              ),
            const SizedBox(height: 15),
            Wrap(
              spacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: _isLoading || _token == null ? null : _copyToken,
                  icon: const Icon(Icons.copy),
                  label: const Text('Salin Token'),
                ),
                OutlinedButton.icon(
                  onPressed: _isLoading ? null : _loadToken,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh Token'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
