# NFC Passport Reader

A Flutter application for reading e-Passports via NFC using the ICAO 9303 standard. This app demonstrates secure communication with biometric passports using BAC (Basic Access Control) and PACE (Password Authenticated Connection Establishment) protocols.

## Features

- 📱 **Cross-Platform**: Works on both Android and iOS devices with NFC capabilities
- 🔐 **Secure Authentication**: Supports both BAC and PACE protocols
- 📊 **Comprehensive Data Reading**: Reads multiple Data Groups (DG1-DG12) from e-Passports
- 🖼️ **Portrait Display**: Extracts and displays passport photo
- 🎨 **Modern UI**: Clean, Material Design 3 interface
- 📋 **Detailed Information**: Shows personal details, document information, and more

## How It Works

The app uses the ICAO 9303 standard to read e-Passports. The process involves:

1. **User Input**: Enter MRZ (Machine Readable Zone) information:
   - Passport number
   - Date of birth
   - Expiry date

2. **NFC Connection**: The app establishes a secure NFC connection with the passport chip

3. **Authentication**: Uses BAC or PACE protocols for secure session establishment

4. **Data Reading**: Reads available data groups:
   - **DG1**: MRZ data (mandatory) - Personal information
   - **DG2**: Portrait image (mandatory) - Passport photo
   - **DG3-DG4**: Biometric data (protected, requires EAC)
   - **DG5**: Displayed portrait (optional)
   - **DG7**: Signature/usual mark (optional)
   - **DG11**: Additional personal details (optional)
   - **DG12**: Additional document details (optional)

## Project Structure

```
lib/
├── main.dart                      # App entry point
├── models/
│   └── passport_data.dart         # Data models for passport information
├── services/
│   └── nfc_service.dart          # NFC communication logic
├── utils/
│   └── date_formatter.dart       # Date formatting utilities
├── widgets/
│   ├── mrz_input_form.dart       # Form for MRZ input
│   └── passport_data_display.dart # Display extracted passport data
└── screens/
    └── passport_reader_screen.dart # Main screen
```

## Dependencies

- **flutter**: SDK
- **dmrtd**: ICAO 9303 implementation for reading e-Passports
- **intl**: Date and number formatting

## Setup Instructions

### Prerequisites

- Flutter SDK (3.10.3 or higher)
- Android device with NFC (Android 4.4+) or iPhone 7+ (iOS 13+)
- Physical e-Passport for testing

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd nfc_reader
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
# For Android
flutter run

# For iOS
flutter run
```

### Android Configuration

The app is pre-configured with necessary NFC permissions in `AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.NFC" />
<uses-feature android:name="android.hardware.nfc" android:required="false" />
```

### iOS Configuration

The app includes required NFC configurations in `Info.plist`:
```xml
<key>NFCReaderUsageDescription</key>
<string>This app requires NFC access to read e-Passport data</string>
```

And NFC entitlements in `Runner.entitlements`:
```xml
<key>com.apple.developer.nfc.readersession.formats</key>
<array>
    <string>TAG</string>
</array>
```

**Note**: For iOS, you need to enable "Near Field Communication Tag Reading" capability in your Xcode project.

## Usage

1. **Launch the app** on an NFC-enabled device

2. **Enter MRZ information**:
   - Passport number (e.g., AB1234567)
   - Date of birth
   - Expiry date

3. **Tap "Scan Passport"**:
   - Hold your phone near the passport's NFC chip
   - Keep it steady during the reading process

4. **View results**:
   - See available data groups
   - View passport photo
   - Review personal and document information

## Security & Privacy

- All communication with the passport chip is encrypted using BAC/PACE protocols
- No passport data is stored or transmitted outside the device
- The app only reads publicly accessible data groups
- Protected data groups (DG3, DG4) require Extended Access Control (EAC), which is not implemented

## Technical Details

### Authentication Methods

- **BAC (Basic Access Control)**: Standard authentication using MRZ data
- **PACE (Password Authenticated Connection Establishment)**: Enhanced security protocol for newer passports

### Data Groups

The app attempts to read all available data groups and gracefully handles missing or protected ones:

| Data Group | Content | Status |
|------------|---------|--------|
| DG1 | MRZ information | Mandatory |
| DG2 | Portrait image | Mandatory |
| DG3 | Fingerprints | Optional (EAC protected) |
| DG4 | Iris scans | Optional (EAC protected) |
| DG5 | Displayed portrait | Optional |
| DG7 | Signature/mark | Optional |
| DG11 | Additional personal details | Optional |
| DG12 | Additional document details | Optional |

## Troubleshooting

### "Authentication failed"
- Double-check the passport number, date of birth, and expiry date
- Ensure you're entering the information exactly as it appears on the passport

### "Reading timeout"
- Keep the passport close to the phone's NFC antenna
- Don't move the passport during reading
- Remove any cases or covers that might interfere

### "NFC not available"
- Ensure NFC is enabled in device settings
- Verify your device supports NFC
- For iOS, ensure you have iPhone 7 or later

## Development

### Running Tests
```bash
flutter test
```

### Building for Release

**Android**:
```bash
flutter build apk --release
```

**iOS**:
```bash
flutter build ios --release
```

## Standards & References

- [ICAO 9303](https://www.icao.int/publications/pages/publication.aspx?docnum=9303): Machine Readable Travel Documents
- [dmrtd Package](https://github.com/ZeroPass/dmrtd): Dart implementation of ICAO 9303

## License

This project is for educational and demonstration purposes.

## Disclaimer

- This app is a demonstration of NFC passport reading technology
- Always handle passport data responsibly and in compliance with local regulations
- Ensure you have proper authorization to read passport data
- The app does not store or transmit any personal information

## Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.

## Support

For issues, questions, or suggestions, please open an issue on the repository.
