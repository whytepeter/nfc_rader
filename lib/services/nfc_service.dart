import 'dart:io';
import 'dart:typed_data';
import 'package:dmrtd/dmrtd.dart';
import '../models/passport_data.dart';
import '../utils/date_formatter.dart';

/// Callback for progress updates during passport reading
typedef ProgressCallback = void Function(String message);

/// Service class for handling all NFC passport reading operations
class NfcService {
  final NfcProvider _nfcProvider = NfcProvider();
  ProgressCallback? _onProgress;

  /// Set progress callback for UI updates
  void setProgressCallback(ProgressCallback callback) {
    _onProgress = callback;
  }

  /// Update progress message
  void _updateProgress(String message) {
    _onProgress?.call(message);
    print('NFC Progress: $message');
  }

  /// Scan passport and extract all available data
  /// Throws exceptions on errors
  Future<PassportData> scanPassport(MrzData mrzData) async {
    try {
      _updateProgress('Initializing NFC connection...');
      print('=== NFC Scan Started ===');
      print('Passport Number: ${mrzData.passportNumber}');
      print('DOB: ${mrzData.dateOfBirth}');
      print('Expiry: ${mrzData.expiryDate}');

      // Connect to NFC chip
      _updateProgress('Connecting to NFC chip...');
      await _connectToPassport();
      _updateProgress('Connected! Reading passport...');

      // Create Passport instance
      final passport = Passport(_nfcProvider);

      // Attempt authentication (PACE or BAC)
      await _authenticatePassport(passport, mrzData);

      // Read EF.COM to get available data groups
      _updateProgress('Reading passport structure...');
      _nfcProvider.setIosAlertMessage('Reading EF.COM...');
      final efcom = await passport.readEfCOM();

      final availableDataGroups = efcom.dgTags
          .map((tag) => 'DG${tag.value}')
          .toList();

      // Read all available data groups
      final passportData = await _readAllDataGroups(
        passport,
        efcom,
        availableDataGroups,
      );

      _updateProgress('Passport read successfully!');
      _nfcProvider.setIosAlertMessage('Finished reading');

      // Disconnect
      await _nfcProvider.disconnect(
        iosAlertMessage: 'Passport read successfully!',
      );

      return passportData;
    } catch (e) {
      // Ensure disconnection on error
      try {
        await _nfcProvider.disconnect(
          iosErrorMessage: Platform.isIOS ? _getErrorMessage(e) : null,
        );
      } catch (_) {
        // Ignore disconnect errors
      }

      // Provide user-friendly error with hints
      final errorStr = e.toString();
      if (errorStr.contains('Step 3/4') ||
          errorStr.contains('Authentication')) {
        // Already has detailed error message
        rethrow;
      } else if (errorStr.contains('timeout')) {
        throw Exception(
          'Timeout during read. TIP: Keep phone flat on passport data page for full 15 seconds. Try different phone positions (center, top, bottom of phone).',
        );
      } else {
        rethrow;
      }
    }
  }

  /// Connect to the passport NFC chip
  Future<void> _connectToPassport() async {
    _updateProgress('Hold your phone near the passport...');
    try {
      await _nfcProvider.connect(
        iosAlertMessage:
            'Hold your iPhone on the passport and DO NOT MOVE IT.\n\nScanning will take 10-15 seconds.',
      );
    } catch (e) {
      throw Exception(
        'Failed to connect to NFC chip. Make sure NFC is enabled and phone is close to passport data page.',
      );
    }
  }

  /// Authenticate with the passport using BAC or PACE
  Future<void> _authenticatePassport(Passport passport, MrzData mrzData) async {
    try {
      _updateProgress('Step 1/4: Checking security features...');
      _nfcProvider.setIosAlertMessage('Reading EF.CardAccess...');

      // Try reading CardAccess for PACE
      EfCardAccess? cardAccess;
      try {
        cardAccess = await passport.readEfCardAccess();
        _updateProgress('Step 2/4: PACE available, authenticating...');
      } catch (e) {
        _updateProgress('Step 2/4: Using BAC authentication...');
      }

      // Create access key from MRZ data
      _nfcProvider.setIosAlertMessage('Initiating session...');

      final bacKey = DBAKey(
        mrzData.passportNumber.toUpperCase(),
        mrzData.dateOfBirth,
        mrzData.expiryDate,
      );

      // Start session with PACE or BAC
      _updateProgress('Step 3/4: Authenticating with passport chip...');

      if (cardAccess != null) {
        await passport.startSessionPACE(bacKey, cardAccess);
      } else {
        await passport.startSession(bacKey);
      }

      _updateProgress('Step 4/4: Authentication successful!');
    } on Exception catch (e) {
      final errorStr = e.toString();
      if (errorStr.contains('timeout')) {
        throw Exception(
          'Authentication timeout at step 3/4. Check: 1) Passport number is correct (from MRZ line), 2) Date of Birth matches exactly, 3) Expiry date matches exactly, 4) Phone stays on passport',
        );
      } else if (errorStr.contains('SW1=0x63') ||
          errorStr.contains('authentication')) {
        throw Exception(
          'Authentication failed at step 3/4. VERIFY: Passport number (from bottom MRZ line), Date of Birth (YYYY-MM-DD), Expiry Date (YYYY-MM-DD) are ALL correct',
        );
      } else {
        throw Exception('Failed at authentication: $errorStr');
      }
    }
  }

  /// Read all available data groups from the passport
  Future<PassportData> _readAllDataGroups(
    Passport passport,
    EfCOM efcom,
    List<String> availableDataGroups,
  ) async {
    String? documentType;
    String? documentNumber;
    String? fullName;
    String? firstName;
    String? lastName;
    String? dateOfBirth;
    String? gender;
    String? nationality;
    String? issuingCountry;
    String? expiryDate;
    String? optionalData;

    Uint8List? portraitImage;

    // DG11 fields
    String? nameOfHolder;
    List<String>? otherNames;
    String? personalNumber;
    String? placeOfBirth;
    List<String>? permanentAddress;
    String? telephone;
    String? profession;
    String? title;
    String? personalSummary;
    String? proofOfCitizenship;
    List<String>? otherTravelDocumentNumbers;
    String? custodyInformation;

    // DG12 fields
    String? issuingAuthority;
    String? dateOfIssue;
    List<String>? namesOfOtherPersons;
    String? endorsements;
    String? taxOrExitRequirements;
    String? personalizationDate;
    String? personalizationSerialNumber;
    bool? hasFrontImage;
    bool? hasRearImage;

    // Biometrics status
    String? fingerprintsStatus;
    String? irisScansStatus;

    // Additional images status
    String? displayedPortraitStatus;
    String? signatureStatus;

    // DG1 - MRZ (Mandatory)
    if (efcom.dgTags.contains(EfDG1.TAG)) {
      _updateProgress('Reading MRZ data (DG1)...');
      _nfcProvider.setIosAlertMessage('Reading DG1...');

      final dg1 = await passport.readEfDG1();
      final mrz = dg1.mrz;

      documentType = mrz.documentCode;
      documentNumber = mrz.documentNumber;
      firstName = mrz.firstName;
      lastName = mrz.lastName;
      fullName = '${mrz.firstName} ${mrz.lastName}';
      // MRZ dates are DateTime objects in dmrtd
      dateOfBirth = DateFormatter.formatDate(mrz.dateOfBirth);
      gender = mrz.gender;
      nationality = mrz.nationality;
      issuingCountry = mrz.country;
      expiryDate = DateFormatter.formatDate(mrz.dateOfExpiry);
      optionalData = mrz.optionalData.isNotEmpty ? mrz.optionalData : null;
    }

    // DG2 - Portrait Image (Mandatory)
    if (efcom.dgTags.contains(EfDG2.TAG)) {
      _updateProgress('Reading portrait image (DG2)...');
      _nfcProvider.setIosAlertMessage('Reading DG2...');

      try {
        final dg2 = await passport.readEfDG2();
        portraitImage = dg2.imageData;
      } catch (e) {
        print('Error reading DG2: $e');
      }
    }

    // DG3 - Fingerprints (Optional, Protected)
    if (efcom.dgTags.contains(EfDG3.TAG)) {
      fingerprintsStatus = 'Available (requires Extended Access Control)';
    }

    // DG4 - Iris Scans (Optional, Protected)
    if (efcom.dgTags.contains(EfDG4.TAG)) {
      irisScansStatus = 'Available (requires Extended Access Control)';
    }

    // DG5 - Displayed Portrait (Optional)
    if (efcom.dgTags.contains(EfDG5.TAG)) {
      _updateProgress('Reading displayed portrait (DG5)...');
      _nfcProvider.setIosAlertMessage('Reading DG5...');

      try {
        await passport.readEfDG5();
        displayedPortraitStatus = 'Available';
      } catch (e) {
        print('Error reading DG5: $e');
      }
    }

    // DG7 - Signature/Usual Mark (Optional)
    if (efcom.dgTags.contains(EfDG7.TAG)) {
      _updateProgress('Reading signature (DG7)...');
      _nfcProvider.setIosAlertMessage('Reading DG7...');

      try {
        await passport.readEfDG7();
        signatureStatus = 'Available';
      } catch (e) {
        print('Error reading DG7: $e');
      }
    }

    // DG11 - Additional Personal Details (Optional)
    if (efcom.dgTags.contains(EfDG11.TAG)) {
      _updateProgress('Reading additional personal details (DG11)...');
      _nfcProvider.setIosAlertMessage('Reading DG11...');

      try {
        final dg11 = await passport.readEfDG11();

        if (dg11.nameOfHolder != null) nameOfHolder = dg11.nameOfHolder;
        if (dg11.otherNames.isNotEmpty) otherNames = dg11.otherNames;
        if (dg11.personalNumber != null) personalNumber = dg11.personalNumber;
        // placeOfBirth is a list in dmrtd, convert to string
        if (dg11.placeOfBirth.isNotEmpty) {
          placeOfBirth = dg11.placeOfBirth.join(', ');
        }
        if (dg11.permanentAddress.isNotEmpty) {
          permanentAddress = dg11.permanentAddress;
        }
        if (dg11.telephone != null) telephone = dg11.telephone;
        if (dg11.profession != null) profession = dg11.profession;
        if (dg11.title != null) title = dg11.title;
        if (dg11.custodyInformation != null) {
          custodyInformation = dg11.custodyInformation;
        }
      } catch (e) {
        print('Error reading DG11: $e');
      }
    }

    // DG12 - Additional Document Details (Optional)
    if (efcom.dgTags.contains(EfDG12.TAG)) {
      _updateProgress('Reading additional document details (DG12)...');
      _nfcProvider.setIosAlertMessage('Reading DG12...');

      try {
        final dg12 = await passport.readEfDG12();

        if (dg12.issuingAuthority != null) {
          issuingAuthority = dg12.issuingAuthority;
        }
        if (dg12.dateOfIssue != null) {
          dateOfIssue = dg12.dateOfIssue.toString();
        }
        // Note: Some fields may not be available in all versions of dmrtd
        // The following fields are commonly available:
        // - issuingAuthority
        // - dateOfIssue
        // Other fields may vary by passport and library version
      } catch (e) {
        print('Error reading DG12: $e');
      }
    }

    return PassportData(
      // DG1
      documentType: documentType,
      documentNumber: documentNumber,
      fullName: fullName,
      firstName: firstName,
      lastName: lastName,
      dateOfBirth: dateOfBirth,
      gender: gender,
      nationality: nationality,
      issuingCountry: issuingCountry,
      expiryDate: expiryDate,
      optionalData: optionalData,
      // DG2
      portraitImage: portraitImage,
      // DG11
      nameOfHolder: nameOfHolder,
      otherNames: otherNames,
      personalNumber: personalNumber,
      placeOfBirth: placeOfBirth,
      permanentAddress: permanentAddress,
      telephone: telephone,
      profession: profession,
      title: title,
      personalSummary: personalSummary,
      proofOfCitizenship: proofOfCitizenship,
      otherTravelDocumentNumbers: otherTravelDocumentNumbers,
      custodyInformation: custodyInformation,
      // DG12
      issuingAuthority: issuingAuthority,
      dateOfIssue: dateOfIssue,
      namesOfOtherPersons: namesOfOtherPersons,
      endorsements: endorsements,
      taxOrExitRequirements: taxOrExitRequirements,
      personalizationDate: personalizationDate,
      personalizationSerialNumber: personalizationSerialNumber,
      hasFrontImage: hasFrontImage,
      hasRearImage: hasRearImage,
      // Biometrics
      fingerprintsStatus: fingerprintsStatus,
      irisScansStatus: irisScansStatus,
      // Additional Images
      displayedPortraitStatus: displayedPortraitStatus,
      signatureStatus: signatureStatus,
      // Metadata
      availableDataGroups: availableDataGroups,
      scanDate: DateTime.now(),
    );
  }

  /// Convert exception to user-friendly error message
  String _getErrorMessage(Object e) {
    final errorString = e.toString();

    if (errorString.contains('SW1=0x63') || errorString.contains('SW2=0x00')) {
      return 'Authentication failed. Please check passport number, date of birth, and expiry date.';
    } else if (errorString.contains('timeout')) {
      return 'Reading timeout. Keep passport close for full 10-15 seconds.';
    } else if (errorString.contains('invalidated') ||
        errorString.contains('cancelled')) {
      return 'Session cancelled. Keep phone on passport without moving. Don\'t tap Cancel.';
    } else if (errorString.contains('not available') ||
        errorString.contains('unsupported')) {
      return 'NFC not available on this device.';
    } else {
      return 'Error reading passport: $errorString';
    }
  }

  /// Check if NFC is available on the device
  Future<bool> isNfcAvailable() async {
    try {
      // This is a simple check - actual availability check would depend on platform
      return Platform.isAndroid || Platform.isIOS;
    } catch (_) {
      return false;
    }
  }
}
