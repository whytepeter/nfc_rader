# NFC Passport Reader - Troubleshooting Guide

## "Reading cancelled. Please try again" Error

This error occurs when the NFC session is interrupted or cancelled before completing. Here's how to fix it:

### Common Causes

1. **Dismissing the NFC Dialog (iOS)**
   - On iOS, a system dialog appears during NFC scanning
   - Tapping "Cancel" will abort the scan
   - **Solution**: Do not tap Cancel - wait for the scan to complete (10-15 seconds)

2. **Moving the Phone Too Soon**
   - NFC reading requires continuous contact for 10-15 seconds
   - Moving the phone even slightly can break the connection
   - **Solution**: Place phone flat on passport and keep it completely still

3. **Not Starting Scan Quickly Enough**
   - iOS NFC sessions have a timeout (60 seconds)
   - If you don't place the phone on the passport promptly, the session expires
   - **Solution**: Have passport ready before pressing "Scan Passport"

4. **App Losing Focus**
   - Switching apps or receiving notifications during scan
   - **Solution**: Enable Do Not Disturb mode before scanning

5. **Wrong Phone Position**
   - NFC chip location varies by device (usually near camera on iPhone)
   - **Solution**: Try different positions on the passport data page

### Best Practices for Successful Scanning

✅ **Before Scanning:**
- Enable Do Not Disturb mode
- Close other apps
- Have passport open to the data page (photo page)
- Ensure passport details (number, DOB, expiry) are entered correctly

✅ **During Scanning:**
- Press "Start Scanning" in the instruction dialog
- Immediately place phone flat on passport data page
- Keep phone completely still for 10-15 seconds
- Watch the progress messages on screen
- DO NOT tap "Cancel" on the NFC dialog
- DO NOT move the phone until you see "Success"

✅ **Phone Placement:**
- Place phone flat on the data page
- Center of phone over the passport chip area (usually bottom half of data page)
- No case/cover between phone and passport if possible
- Keep firm contact but don't press too hard

### Error Messages Explained

| Error Message | Meaning | Solution |
|---------------|---------|----------|
| "Reading cancelled" | NFC session was interrupted | Follow all best practices above |
| "Authentication failed" | Wrong passport details entered | Double-check passport number, DOB, and expiry date |
| "Reading timeout" | Connection lost during scan | Keep phone in place longer (full 10-15 seconds) |
| "NFC is not available" | Device doesn't support NFC | Use a different device with NFC |

### iPhone-Specific Tips

- NFC antenna is usually near the top edge (near camera)
- iOS shows a persistent dialog during scanning - this is normal
- iOS may show "Ready to Scan" before detecting the passport
- Total scan time: 10-15 seconds once connection is established

### Android-Specific Tips

- NFC antenna location varies by device (often near camera or center)
- Enable NFC in Settings > Connected devices > Connection preferences > NFC
- Some devices require screen to be on during scanning
- Try different areas of the passport if first attempt fails

### Data Quality

Make sure your passport details are correct:
- **Passport Number**: Exactly as shown in MRZ (bottom lines of passport)
- **Date of Birth**: Must match passport exactly (YYYY-MM-DD)
- **Expiry Date**: Must match passport exactly (YYYY-MM-DD)
- **Check Digits**: Not needed (handled automatically by BAC/PACE)

### If Problems Persist

1. **Restart the app** - Clear any stuck NFC sessions
2. **Restart your phone** - Reset NFC hardware
3. **Try airplane mode** - Disable other wireless interference
4. **Update iOS/Android** - Ensure latest NFC drivers
5. **Try a different passport** - Some old passports have weak NFC chips
6. **Check passport expiry** - Expired passports won't authenticate

### Technical Details

The app uses:
- **BAC (Basic Access Control)** - Standard authentication protocol
- **PACE (Password Authenticated Connection Establishment)** - Enhanced security
- **ICAO 9303** - International e-Passport standard

Reading process:
1. Connect to NFC chip (2-3 seconds)
2. Authenticate with BAC/PACE (2-3 seconds)
3. Read EF.COM (passport structure) (1 second)
4. Read DG1 (MRZ data) (1-2 seconds)
5. Read DG2 (portrait image) (2-3 seconds)
6. Read optional data groups (2-5 seconds)
7. Disconnect (1 second)

**Total time: 10-15 seconds**

### Recent Improvements

The app now includes:
- ✅ Pre-scan instruction dialog with clear steps
- ✅ Enhanced iOS alert messages with better guidance
- ✅ Improved error messages with specific tips
- ✅ Visual reminder banner about keeping phone in place
- ✅ Better progress updates during scanning

### Support

If you continue experiencing issues:
1. Check that NFC is enabled on your device
2. Ensure your passport is an e-Passport (has the chip symbol)
3. Try scanning in a different location (away from metal/electronics)
4. Make sure passport isn't damaged or demagnetized
