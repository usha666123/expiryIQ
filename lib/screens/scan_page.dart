import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';

import '../services/firestore_service.dart';
import '../services/ocr_service.dart';
import 'manual_add_page.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _nameController = TextEditingController();

  File? _image;
  bool _isScanning = false;
  String? _detectedName;
  DateTime? _detectedDate;
  String? _message;

  Future<void> _pickAndScan(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1800,
      );

      if (file == null) {
        return;
      }

      setState(() {
        _image = File(file.path);
        _isScanning = true;
        _detectedName = null;
        _detectedDate = null;
        _message = null;
      });
      _nameController.clear();

      final result = await OCRService.scanAdvanced(_image!);

      if (!mounted) {
        return;
      }

      setState(() {
        _detectedName = result.name;
        _detectedDate = result.date;
        _isScanning = false;
        _message = result.date == null
            ? 'Scan completed, but I could not find an expiry date. Try a clearer photo or adjust it manually.'
            : 'Expiry date found successfully.';
      });
      _nameController.text = (result.name ?? '').trim();
    } catch (error) {
      if (!mounted) {
        return;
      }

      final isCameraDenied = error is PlatformException &&
          error.code.toLowerCase().contains('camera_access_denied');

      setState(() {
        _isScanning = false;
        _message = isCameraDenied
            ? 'Camera permission was denied. Use Gallery or enable camera permission in phone settings.'
            : 'Scanning failed. Please try another image.';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isCameraDenied
                ? 'Camera permission denied. You can still scan from Gallery.'
                : 'Scanning failed: $error',
          ),
        ),
      );
    }
  }

  Future<void> _pickManualDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      locale: const Locale('en', 'US'),
      initialDate: _detectedDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 20),
    );

    if (picked == null) {
      return;
    }

    setState(() {
      _detectedDate = picked;
      _message = 'Expiry date updated manually.';
    });
  }

  Future<void> _saveItem() async {
    final finalName = _nameController.text.trim();

    if (finalName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter the food item name before saving.')),
      );
      return;
    }

    if (_detectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pick an expiry date before saving.')),
      );
      return;
    }

    try {
      await FirestoreService.addItem(
        finalName,
        _detectedDate!,
        source: 'scan',
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            FirestoreService.firestoreAvailable
                ? 'Item saved successfully.'
                : 'Saved locally. Cloud sync is currently unavailable.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save item: $error')),
      );
    }
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  int _daysUntil(DateTime date) {
    final today = DateTime.now();
    final normalizedToday = DateTime(today.year, today.month, today.day);
    final normalizedDate = DateTime(date.year, date.month, date.day);
    return normalizedDate.difference(normalizedToday).inDays;
  }

  Widget _buildStatusChip() {
    if (_detectedDate == null) {
      return const SizedBox.shrink();
    }

    final daysLeft = _daysUntil(_detectedDate!);
    final bool isExpired = daysLeft < 0;
    final bool isSoon = daysLeft >= 0 && daysLeft <= 7;
    final Color color = isExpired
        ? const Color(0xFFE85D75)
        : isSoon
            ? const Color(0xFFFFB84D)
            : const Color(0xFF4CD7A1);
    final String label = isExpired
        ? 'Expired ${daysLeft.abs()} day${daysLeft.abs() == 1 ? '' : 's'} ago'
        : daysLeft == 0
            ? 'Expires today'
            : 'Fresh for $daysLeft day${daysLeft == 1 ? '' : 's'}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.45)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildResultCard() {
    if (_isScanning) {
      return const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: Color(0xFF4CD7A1)),
          SizedBox(height: 18),
          Text(
            'Reading label and extracting date...',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFF4CD7A1).withOpacity(0.18),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.auto_awesome, color: Color(0xFF4CD7A1)),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Smart scan result',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (_message != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              _message!,
              style: const TextStyle(color: Colors.white70, height: 1.35),
            ),
          ),
        _buildEditableNameTile(),
        const SizedBox(height: 12),
        _buildInfoTile(
          label: 'Scan status',
          value: _detectedName == null || _detectedName!.trim().isEmpty
              ? 'Name not detected. Please enter it below.'
              : 'Name detected from label.',
          icon: Icons.inventory_2_outlined,
        ),
        const SizedBox(height: 12),
        _buildInfoTile(
          label: 'Expiry date',
          value: _detectedDate == null ? 'Not found yet' : _formatDate(_detectedDate!),
          icon: Icons.event_outlined,
        ),
        const SizedBox(height: 14),
        _buildStatusChip(),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickManualDate,
                icon: const Icon(Icons.edit_calendar),
                label: const Text('Adjust date'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white24),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _saveItem,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save item'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CD7A1),
                  foregroundColor: const Color(0xFF082032),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoTile({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white70),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableNameTile() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Food item name',
            style: TextStyle(color: Colors.white60, fontSize: 12),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              hintText: 'Enter item name',
              hintStyle: const TextStyle(color: Colors.white38),
              isDense: true,
              filled: true,
              fillColor: Colors.white.withOpacity(0.05),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Colors.white12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Colors.white12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFF4CD7A1)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF07111F),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF091524),
              Color(0xFF10223A),
              Color(0xFF123255),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              if (_image != null)
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.24,
                    child: Image.file(_image!, fit: BoxFit.cover),
                  ),
                ),
              ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
                children: [
                  const Text(
                    'Scan Expiry Date',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Use the camera or pick an image, then review the detected date before saving.',
                    style: TextStyle(color: Colors.white70, height: 1.4),
                  ),
                  const SizedBox(height: 10),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ManualAddPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.edit_note, color: Colors.white),
                    label: const Text(
                      'Add manually instead',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    height: 220,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: Colors.white24),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withOpacity(0.08),
                          Colors.white.withOpacity(0.03),
                        ],
                      ),
                    ),
                    child: _image == null
                        ? const Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.document_scanner_outlined,
                                  color: Colors.white70,
                                  size: 52,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'No image selected yet',
                                  style: TextStyle(color: Colors.white70),
                                ),
                              ],
                            ),
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(28),
                            child: Image.file(_image!, fit: BoxFit.cover),
                          ),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.28),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: Colors.white10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.18),
                          blurRadius: 20,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: _buildResultCard(),
                  ),
                ],
              ),
              Positioned(
                left: 20,
                right: 20,
                bottom: 20,
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isScanning
                            ? null
                            : () => _pickAndScan(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: const Text('Camera'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF082032),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isScanning
                            ? null
                            : () => _pickAndScan(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Gallery'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white24),
                          padding: const EdgeInsets.symmetric(vertical: 16),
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
}
