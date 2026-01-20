import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import '../models/passport_data.dart';

/// Screen to display passport data after successful scan
class PassportDetailsScreen extends StatelessWidget {
  final PassportData passportData;

  const PassportDetailsScreen({
    super.key,
    required this.passportData,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1E293B)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Passport Details',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            
            // Success icon
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                color: Color(0xFF10B981),
                size: 48,
              ),
            ),
            
            const SizedBox(height: 16),
            
            const Text(
              'Verification Successful',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
            ),
            
            const SizedBox(height: 8),
            
            Text(
              'Found ${passportData.availableDataGroups.length} data groups',
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF64748B),
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Profile Photo
            if (passportData.portraitImage != null) ...[
              _buildPhotoSection(passportData.portraitImage!),
              const SizedBox(height: 32),
            ],
            
            // Personal Information
            _buildSection(
              'Personal Information',
              [
                if (passportData.fullName != null)
                  _InfoRow('Full Name', passportData.fullName!),
                if (passportData.dateOfBirth != null)
                  _InfoRow('Date of Birth', passportData.dateOfBirth!),
                if (passportData.gender != null)
                  _InfoRow('Gender', passportData.gender!),
                if (passportData.nationality != null)
                  _InfoRow('Nationality', passportData.nationality!),
                if (passportData.placeOfBirth != null)
                  _InfoRow('Place of Birth', passportData.placeOfBirth!),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Document Information
            _buildSection(
              'Document Information',
              [
                if (passportData.documentType != null)
                  _InfoRow('Document Type', passportData.documentType!),
                if (passportData.documentNumber != null)
                  _InfoRow('Document Number', passportData.documentNumber!),
                if (passportData.issuingCountry != null)
                  _InfoRow('Issuing Country', passportData.issuingCountry!),
                if (passportData.issuingAuthority != null)
                  _InfoRow('Issuing Authority', passportData.issuingAuthority!),
                if (passportData.dateOfIssue != null)
                  _InfoRow('Date of Issue', passportData.dateOfIssue!),
                if (passportData.expiryDate != null)
                  _InfoRow('Expiry Date', passportData.expiryDate!),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Additional Details (if available)
            if (passportData.personalNumber != null ||
                passportData.telephone != null ||
                passportData.profession != null) ...[
              _buildSection(
                'Additional Details',
                [
                  if (passportData.personalNumber != null)
                    _InfoRow('Personal Number', passportData.personalNumber!),
                  if (passportData.telephone != null)
                    _InfoRow('Telephone', passportData.telephone!),
                  if (passportData.profession != null)
                    _InfoRow('Profession', passportData.profession!),
                  if (passportData.permanentAddress != null)
                    _InfoRow('Address', passportData.permanentAddress!.join(', ')),
                ],
              ),
              const SizedBox(height: 24),
            ],
            
            // Data Groups Badge
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.verified_user,
                    color: Color(0xFF3B82F6),
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Data Groups Read',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          passportData.availableDataGroups.join(', '),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoSection(Uint8List imageData) {
    return Container(
      width: 140,
      height: 140,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFF3B82F6),
          width: 4,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3B82F6).withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipOval(
        child: FutureBuilder<Uint8List?>(
          future: _decodePassportImage(imageData),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Container(
                color: const Color(0xFFF1F5F9),
                child: const Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3B82F6)),
                  ),
                ),
              );
            }
            
            if (snapshot.hasData && snapshot.data != null) {
              return Image.memory(
                snapshot.data!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  print('Error displaying decoded image: $error');
                  return _buildPlaceholder();
                },
              );
            }
            
            // Try direct display as fallback
            return Image.memory(
              imageData,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                print('Error displaying image: $error');
                return _buildPlaceholder();
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: const Color(0xFFF1F5F9),
      child: const Icon(
        Icons.person,
        size: 60,
        color: Color(0xFF94A3B8),
      ),
    );
  }

  Future<Uint8List?> _decodePassportImage(Uint8List imageData) async {
    try {
      print('Attempting to decode passport image (${imageData.length} bytes)');
      
      // Try to decode with the image package (supports multiple formats including JPEG2000)
      final decodedImage = img.decodeImage(imageData);
      if (decodedImage != null) {
        print('Successfully decoded image: ${decodedImage.width}x${decodedImage.height}');
        // Convert to PNG for display
        final pngBytes = img.encodePng(decodedImage);
        return Uint8List.fromList(pngBytes);
      }

      // Try JPEG specifically
      final jpegImage = img.decodeJpg(imageData);
      if (jpegImage != null) {
        print('Successfully decoded as JPEG');
        return Uint8List.fromList(img.encodePng(jpegImage));
      }

      print('Failed to decode image in any supported format');
      return null;
    } catch (e) {
      print('Error decoding passport image: $e');
      return null;
    }
  }

  Widget _buildSection(String title, List<Widget> rows) {
    if (rows.isEmpty) return const SizedBox.shrink();
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          ...rows,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF64748B),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF1E293B),
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
