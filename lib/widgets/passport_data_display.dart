import 'package:flutter/material.dart';
import '../models/passport_data.dart';

/// Widget for displaying extracted passport data
class PassportDataDisplay extends StatelessWidget {
  final PassportData passportData;

  const PassportDataDisplay({super.key, required this.passportData});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Available Data Groups Card
        _buildDataGroupsCard(),
        const SizedBox(height: 16),

        // Portrait Image Card
        if (passportData.portraitImage != null) ...[
          _buildPortraitCard(),
          const SizedBox(height: 16),
        ],

        // Personal Information Card
        _buildPersonalInfoCard(),
        const SizedBox(height: 16),

        // Additional Details Card (if available)
        if (_hasAdditionalDetails()) ...[
          _buildAdditionalDetailsCard(),
          const SizedBox(height: 16),
        ],

        // Document Details Card (if available)
        if (_hasDocumentDetails()) ...[
          _buildDocumentDetailsCard(),
          const SizedBox(height: 16),
        ],
      ],
    );
  }

  Widget _buildDataGroupsCard() {
    return Card(
      color: Colors.blue.shade50,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.storage, color: Colors.blue.shade700),
                const SizedBox(width: 8),
                const Text(
                  'Available Data Groups',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: passportData.availableDataGroups.map((dg) {
                return Chip(
                  label: Text(
                    dg,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  backgroundColor: Colors.blue.shade100,
                  avatar: Icon(
                    Icons.check_circle,
                    size: 16,
                    color: Colors.blue.shade700,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            Text(
              'Successfully read ${passportData.availableDataGroups.length} data groups',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPortraitCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.portrait, color: Colors.blue.shade700),
                const SizedBox(width: 8),
                const Text(
                  'Portrait Image',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300, width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Image.memory(
                  passportData.portraitImage!,
                  height: 250,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalInfoCard() {
    final displayData = passportData.toDisplayMap();
    final personalFields = _filterPersonalFields(displayData);

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person, color: Colors.blue.shade700),
                const SizedBox(width: 8),
                const Text(
                  'Personal Information',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 24),
            ...personalFields.entries.map((entry) {
              return _buildInfoRow(entry.key, entry.value);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildAdditionalDetailsCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info, color: Colors.blue.shade700),
                const SizedBox(width: 8),
                const Text(
                  'Additional Personal Details',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'From Data Group 11',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const Divider(height: 24),
            if (passportData.placeOfBirth != null)
              _buildInfoRow('Place of Birth', passportData.placeOfBirth!),
            if (passportData.permanentAddress != null)
              _buildInfoRow(
                'Permanent Address',
                passportData.permanentAddress!.join(', '),
              ),
            if (passportData.telephone != null)
              _buildInfoRow('Telephone', passportData.telephone!),
            if (passportData.profession != null)
              _buildInfoRow('Profession', passportData.profession!),
            if (passportData.title != null)
              _buildInfoRow('Title', passportData.title!),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentDetailsCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.description, color: Colors.blue.shade700),
                const SizedBox(width: 8),
                const Text(
                  'Document Details',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'From Data Group 12',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const Divider(height: 24),
            if (passportData.issuingAuthority != null)
              _buildInfoRow(
                'Issuing Authority',
                passportData.issuingAuthority!,
              ),
            if (passportData.dateOfIssue != null)
              _buildInfoRow('Date of Issue', passportData.dateOfIssue!),
            if (passportData.endorsements != null)
              _buildInfoRow('Endorsements', passportData.endorsements!),
            if (passportData.personalizationDate != null)
              _buildInfoRow(
                'Personalization Date',
                passportData.personalizationDate!,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Map<String, String> _filterPersonalFields(Map<String, String> allData) {
    // Return basic personal information fields from DG1
    final personalKeys = [
      'Document Type',
      'Document Number',
      'Full Name',
      'First Name',
      'Last Name',
      'Date of Birth',
      'Gender',
      'Nationality',
      'Issuing Country',
      'Expiry Date',
      'Optional Data',
    ];

    final filtered = <String, String>{};
    for (final key in personalKeys) {
      if (allData.containsKey(key)) {
        filtered[key] = allData[key]!;
      }
    }
    return filtered;
  }

  bool _hasAdditionalDetails() {
    return passportData.placeOfBirth != null ||
        passportData.permanentAddress != null ||
        passportData.telephone != null ||
        passportData.profession != null ||
        passportData.title != null;
  }

  bool _hasDocumentDetails() {
    return passportData.issuingAuthority != null ||
        passportData.dateOfIssue != null ||
        passportData.endorsements != null ||
        passportData.personalizationDate != null;
  }
}

/// Widget for showing scanning progress
class ScanProgressCard extends StatelessWidget {
  final String message;

  const ScanProgressCard({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.blue.shade50,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Reading Passport...',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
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

/// Widget for showing scan results (success or error)
class ScanResultCard extends StatelessWidget {
  final String message;
  final bool isError;

  const ScanResultCard({
    super.key,
    required this.message,
    this.isError = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: isError ? Colors.red.shade50 : Colors.green.shade50,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: isError ? Colors.red.shade700 : Colors.green.shade700,
              size: 28,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: isError ? Colors.red.shade900 : Colors.green.shade900,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
