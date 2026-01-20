import 'package:flutter/material.dart';
import '../models/passport_data.dart';
import '../services/nfc_service.dart';
import '../widgets/mrz_input_form.dart';
import 'nfc_progress_screen.dart';
import 'passport_details_screen.dart';

/// Main screen for passport reading functionality
class PassportReaderScreen extends StatefulWidget {
  const PassportReaderScreen({super.key});

  @override
  State<PassportReaderScreen> createState() => _PassportReaderScreenState();
}

class _PassportReaderScreenState extends State<PassportReaderScreen> {
  final NfcService _nfcService = NfcService();

  bool _isScanning = false;
  String _statusMessage = '';
  String _progressMessage = '';

  @override
  void initState() {
    super.initState();
    _nfcService.setProgressCallback(_updateProgress);
    _checkNfcAvailability();
  }

  Future<void> _checkNfcAvailability() async {
    final isAvailable = await _nfcService.isNfcAvailable();
    if (!isAvailable && mounted) {
      _showError('NFC is not available on this device');
    }
  }

  void _updateProgress(String message) {
    if (mounted) {
      setState(() {
        _progressMessage = message;
      });
    }
  }

  Future<void> _handleScanPassport(MrzData mrzData) async {
    // Show progress screen immediately
    if (!mounted) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => NfcProgressScreen(
          message: _progressMessage.isEmpty
              ? 'Verifying your identity...'
              : _progressMessage,
          onCancel: () {
            Navigator.of(context).pop();
          },
        ),
      ),
    );

    setState(() {
      _isScanning = true;
      _statusMessage = '';
      _progressMessage = 'Initializing...';
    });

    try {
      final passportData = await _nfcService.scanPassport(mrzData);

      if (mounted) {
        // Close progress screen
        Navigator.of(context).pop();

        // Show results screen
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) =>
                PassportDetailsScreen(passportData: passportData),
          ),
        );

        setState(() {
          _statusMessage = '';
          _progressMessage = '';
        });
      }
    } catch (e) {
      final errorMessage = _getErrorMessage(e);

      if (mounted) {
        // Close progress screen
        Navigator.of(context).pop();

        setState(() {
          _statusMessage = errorMessage;
          _progressMessage = '';
        });

        _showError(errorMessage);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isScanning = false;
        });
      }
    }
  }

  String _getErrorMessage(Object e) {
    final errorString = e.toString();

    // Return the detailed error message as-is if it contains helpful info
    if (errorString.contains('Step 3/4') ||
        errorString.contains('VERIFY:') ||
        errorString.contains('TIP:') ||
        errorString.contains('Check:')) {
      // Remove "Exception: " prefix if present
      return errorString
          .replaceFirst('Exception: ', '')
          .replaceFirst('Exception:', '');
    }

    if (errorString.contains('Authentication failed') ||
        errorString.contains('SW1=0x63') ||
        errorString.contains('SW2=0x00')) {
      return 'Authentication failed. Please verify passport number, date of birth, and expiry date are correct.';
    } else if (errorString.contains('timeout')) {
      return 'Reading timeout. Please keep the passport close to your phone and try again.';
    } else if (errorString.contains('invalidated') ||
        errorString.contains('cancelled')) {
      return 'Reading cancelled. Tips: Keep phone on passport for 10-15 seconds. Don\'t dismiss the NFC dialog.';
    } else if (errorString.contains('not available') ||
        errorString.contains('unsupported')) {
      return 'NFC is not available on this device.';
    } else {
      return 'Error: ${e.toString().replaceFirst('Exception: ', '')}';
    }
  }

  void _showError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'Dismiss',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'NFC Passport Reader',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // MRZ Input Form
            MrzInputForm(
              onSubmit: _handleScanPassport,
              isEnabled: !_isScanning,
            ),

            // Status Message
            if (_statusMessage.isNotEmpty && !_isScanning) ...[
              const SizedBox(height: 24),
              _buildErrorCard(_statusMessage),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildErrorCard(String message) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFEE2E2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEF4444)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFEF4444), size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF991B1B),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
