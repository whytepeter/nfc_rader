import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/passport_data.dart';

/// Callback when form is submitted with valid MRZ data
typedef OnMrzSubmit = void Function(MrzData mrzData);

/// Widget for inputting MRZ (Machine Readable Zone) information
class MrzInputForm extends StatefulWidget {
  final OnMrzSubmit onSubmit;
  final bool isEnabled;

  const MrzInputForm({
    super.key,
    required this.onSubmit,
    this.isEnabled = true,
  });

  @override
  State<MrzInputForm> createState() => _MrzInputFormState();
}

class _MrzInputFormState extends State<MrzInputForm> {
  final _formKey = GlobalKey<FormState>();
  final _passportNumberController = TextEditingController();
  final _dobController = TextEditingController();
  final _expiryController = TextEditingController();

  DateTime? _selectedDob;
  DateTime? _selectedExpiry;

  @override
  void dispose() {
    _passportNumberController.dispose();
    _dobController.dispose();
    _expiryController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(
    BuildContext context,
    TextEditingController controller,
    DateTime? initialDate,
    Function(DateTime) onDateSelected,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2050),
      helpText: controller == _dobController
          ? 'Select Date of Birth'
          : 'Select Expiry Date',
    );

    if (picked != null) {
      onDateSelected(picked);
      controller.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  void _handleSubmit() {
    if (_formKey.currentState?.validate() ?? false) {
      if (_selectedDob == null || _selectedExpiry == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select both dates'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      final mrzData = MrzData(
        passportNumber: _passportNumberController.text.toUpperCase().trim(),
        dateOfBirth: _selectedDob!,
        expiryDate: _selectedExpiry!,
      );

      if (!mrzData.isValid()) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please ensure all fields are valid'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      widget.onSubmit(mrzData);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Passport Details',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Enter the information from your passport\'s MRZ (bottom lines)',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 24),

              // Passport Number Field
              TextFormField(
                controller: _passportNumberController,
                decoration: InputDecoration(
                  labelText: 'Passport Number',
                  hintText: 'e.g., AB1234567',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
                  ),
                  prefixIcon: const Icon(Icons.credit_card, color: Color(0xFF3B82F6)),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  enabled: widget.isEnabled,
                ),
                textCapitalization: TextCapitalization.characters,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Passport number is required';
                  }
                  if (value.trim().length < 6) {
                    return 'Passport number must be at least 6 characters';
                  }
                  return null;
                },
                enabled: widget.isEnabled,
              ),
              const SizedBox(height: 16),

              // Date of Birth Field
              TextFormField(
                controller: _dobController,
                decoration: InputDecoration(
                  labelText: 'Date of Birth',
                  hintText: 'yyyy-MM-dd',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
                  ),
                  prefixIcon: const Icon(Icons.cake, color: Color(0xFF3B82F6)),
                  suffixIcon: const Icon(Icons.calendar_today, color: Color(0xFF94A3B8)),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  enabled: widget.isEnabled,
                ),
                readOnly: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Date of birth is required';
                  }
                  return null;
                },
                onTap: widget.isEnabled
                    ? () => _selectDate(
                        context,
                        _dobController,
                        _selectedDob ?? DateTime(1990, 1, 1),
                        (date) => setState(() => _selectedDob = date),
                      )
                    : null,
              ),
              const SizedBox(height: 16),

              // Expiry Date Field
              TextFormField(
                controller: _expiryController,
                decoration: InputDecoration(
                  labelText: 'Expiry Date',
                  hintText: 'yyyy-MM-dd',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
                  ),
                  prefixIcon: const Icon(Icons.event, color: Color(0xFF3B82F6)),
                  suffixIcon: const Icon(Icons.calendar_today, color: Color(0xFF94A3B8)),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  enabled: widget.isEnabled,
                ),
                readOnly: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Expiry date is required';
                  }
                  if (_selectedExpiry != null &&
                      _selectedExpiry!.isBefore(DateTime.now())) {
                    return 'Passport has expired';
                  }
                  return null;
                },
                onTap: widget.isEnabled
                    ? () => _selectDate(
                        context,
                        _expiryController,
                        _selectedExpiry ??
                            DateTime.now().add(const Duration(days: 365)),
                        (date) => setState(() => _selectedExpiry = date),
                      )
                    : null,
              ),
              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: widget.isEnabled ? _handleSubmit : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3B82F6),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.nfc, size: 22),
                      SizedBox(width: 10),
                      Text(
                        'Start Scanning',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
