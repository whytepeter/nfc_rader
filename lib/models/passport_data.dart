import 'dart:typed_data';

/// Model class representing all passport data extracted from the chip
class PassportData {
  // DG1 - MRZ Data (Mandatory)
  final String? documentType;
  final String? documentNumber;
  final String? fullName;
  final String? firstName;
  final String? lastName;
  final String? dateOfBirth;
  final String? gender;
  final String? nationality;
  final String? issuingCountry;
  final String? expiryDate;
  final String? optionalData;

  // DG2 - Portrait Image (Mandatory)
  final Uint8List? portraitImage;

  // DG11 - Additional Personal Details (Optional)
  final String? nameOfHolder;
  final List<String>? otherNames;
  final String? personalNumber;
  final String? placeOfBirth;
  final List<String>? permanentAddress;
  final String? telephone;
  final String? profession;
  final String? title;
  final String? personalSummary;
  final String? proofOfCitizenship;
  final List<String>? otherTravelDocumentNumbers;
  final String? custodyInformation;

  // DG12 - Additional Document Details (Optional)
  final String? issuingAuthority;
  final String? dateOfIssue;
  final List<String>? namesOfOtherPersons;
  final String? endorsements;
  final String? taxOrExitRequirements;
  final String? personalizationDate;
  final String? personalizationSerialNumber;
  final bool? hasFrontImage;
  final bool? hasRearImage;

  // DG3, DG4 - Biometrics (Protected)
  final String? fingerprintsStatus;
  final String? irisScansStatus;

  // DG5, DG7 - Additional Images
  final String? displayedPortraitStatus;
  final String? signatureStatus;

  // Metadata
  final List<String> availableDataGroups;
  final DateTime scanDate;

  PassportData({
    // DG1
    this.documentType,
    this.documentNumber,
    this.fullName,
    this.firstName,
    this.lastName,
    this.dateOfBirth,
    this.gender,
    this.nationality,
    this.issuingCountry,
    this.expiryDate,
    this.optionalData,
    // DG2
    this.portraitImage,
    // DG11
    this.nameOfHolder,
    this.otherNames,
    this.personalNumber,
    this.placeOfBirth,
    this.permanentAddress,
    this.telephone,
    this.profession,
    this.title,
    this.personalSummary,
    this.proofOfCitizenship,
    this.otherTravelDocumentNumbers,
    this.custodyInformation,
    // DG12
    this.issuingAuthority,
    this.dateOfIssue,
    this.namesOfOtherPersons,
    this.endorsements,
    this.taxOrExitRequirements,
    this.personalizationDate,
    this.personalizationSerialNumber,
    this.hasFrontImage,
    this.hasRearImage,
    // DG3, DG4
    this.fingerprintsStatus,
    this.irisScansStatus,
    // DG5, DG7
    this.displayedPortraitStatus,
    this.signatureStatus,
    // Metadata
    required this.availableDataGroups,
    required this.scanDate,
  });

  /// Convert passport data to a map for easy display
  Map<String, String> toDisplayMap() {
    final Map<String, String> data = {};

    // DG1 - Basic Information
    if (documentType != null) data['Document Type'] = documentType!;
    if (documentNumber != null) data['Document Number'] = documentNumber!;
    if (fullName != null) data['Full Name'] = fullName!;
    if (firstName != null) data['First Name'] = firstName!;
    if (lastName != null) data['Last Name'] = lastName!;
    if (dateOfBirth != null) data['Date of Birth'] = dateOfBirth!;
    if (gender != null) data['Gender'] = gender!;
    if (nationality != null) data['Nationality'] = nationality!;
    if (issuingCountry != null) data['Issuing Country'] = issuingCountry!;
    if (expiryDate != null) data['Expiry Date'] = expiryDate!;
    if (optionalData != null && optionalData!.isNotEmpty) {
      data['Optional Data'] = optionalData!;
    }

    // DG11 - Additional Personal Details
    if (nameOfHolder != null) data['Name of Holder'] = nameOfHolder!;
    if (otherNames != null && otherNames!.isNotEmpty) {
      data['Other Names'] = otherNames!.join(', ');
    }
    if (personalNumber != null) data['Personal Number'] = personalNumber!;
    if (placeOfBirth != null) data['Place of Birth'] = placeOfBirth!;
    if (permanentAddress != null && permanentAddress!.isNotEmpty) {
      data['Permanent Address'] = permanentAddress!.join(', ');
    }
    if (telephone != null) data['Telephone'] = telephone!;
    if (profession != null) data['Profession'] = profession!;
    if (title != null) data['Title'] = title!;
    if (personalSummary != null) data['Personal Summary'] = personalSummary!;
    if (proofOfCitizenship != null) {
      data['Proof of Citizenship'] = proofOfCitizenship!;
    }
    if (otherTravelDocumentNumbers != null &&
        otherTravelDocumentNumbers!.isNotEmpty) {
      data['Other Travel Documents'] = otherTravelDocumentNumbers!.join(', ');
    }
    if (custodyInformation != null) {
      data['Custody Information'] = custodyInformation!;
    }

    // DG12 - Document Details
    if (issuingAuthority != null) {
      data['Issuing Authority'] = issuingAuthority!;
    }
    if (dateOfIssue != null) data['Date of Issue'] = dateOfIssue!;
    if (namesOfOtherPersons != null && namesOfOtherPersons!.isNotEmpty) {
      data['Names of Other Persons'] = namesOfOtherPersons!.join(', ');
    }
    if (endorsements != null) data['Endorsements'] = endorsements!;
    if (taxOrExitRequirements != null) {
      data['Tax/Exit Requirements'] = taxOrExitRequirements!;
    }
    if (personalizationDate != null) {
      data['Personalization Date'] = personalizationDate!;
    }
    if (personalizationSerialNumber != null) {
      data['Personalization Serial'] = personalizationSerialNumber!;
    }
    if (hasFrontImage != null && hasFrontImage!) {
      data['Front Image'] = 'Available';
    }
    if (hasRearImage != null && hasRearImage!) {
      data['Rear Image'] = 'Available';
    }

    // Biometrics Status
    if (fingerprintsStatus != null) data['Fingerprints'] = fingerprintsStatus!;
    if (irisScansStatus != null) data['Iris Scans'] = irisScansStatus!;

    // Additional Images Status
    if (displayedPortraitStatus != null) {
      data['Displayed Portrait'] = displayedPortraitStatus!;
    }
    if (signatureStatus != null) data['Signature'] = signatureStatus!;

    return data;
  }

  /// Check if passport has expired
  bool isExpired() {
    if (expiryDate == null) return false;
    try {
      final expiry = DateTime.parse(expiryDate!);
      return DateTime.now().isAfter(expiry);
    } catch (_) {
      return false;
    }
  }
}

/// Model for MRZ input data required for BAC/PACE authentication
class MrzData {
  final String passportNumber;
  final DateTime dateOfBirth;
  final DateTime expiryDate;

  MrzData({
    required this.passportNumber,
    required this.dateOfBirth,
    required this.expiryDate,
  });

  /// Validate MRZ data
  bool isValid() {
    return passportNumber.isNotEmpty &&
        passportNumber.length >= 6 &&
        expiryDate.isAfter(DateTime.now());
  }

  String get formattedDateOfBirth => _formatDate(dateOfBirth);
  String get formattedExpiryDate => _formatDate(expiryDate);

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
