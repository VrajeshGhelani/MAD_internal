import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../domain/entities/loyalty_card.dart';
import '../providers/card_provider.dart';
import '../widgets/custom_components.dart';
import 'package:intl/intl.dart';

class AddCardScreen extends StatefulWidget {
  const AddCardScreen({super.key});

  @override
  State<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends State<AddCardScreen> {
  final _nameController = TextEditingController();
  final _numberController = TextEditingController();
  String _barcodeValue = '';
  String _barcodeType = '1D';
  String _selectedColor = '#2196F3';
  DateTime? _expiryDate;

  final List<String> _colorOptions = [
    '#2196F3', // Blue
    '#673AB7', // Deep Purple
    '#E91E63', // Pink
    '#4CAF50', // Green
    '#FF9800', // Orange
    '#263238', // Dark Grey
  ];

  void _onScan(BarcodeCapture capture) {
    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isNotEmpty) {
      setState(() {
        _barcodeValue = barcodes.first.rawValue ?? '';
        _numberController.text = _barcodeValue;
        _barcodeType = barcodes.first.format == BarcodeFormat.qrCode ? 'QR' : '1D';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Barcode detected!')),
      );
    }
  }

  Future<void> _selectExpiryDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked != null) setState(() => _expiryDate = picked);
  }

  void _save() {
    if (_nameController.text.isEmpty || _numberController.text.isEmpty) return;

    final card = LoyaltyCard(
      id: const Uuid().v4(),
      name: _nameController.text,
      cardNumber: _numberController.text,
      barcodeValue: _barcodeValue.isEmpty ? _numberController.text : _barcodeValue,
      barcodeType: _barcodeType,
      colorHex: _selectedColor,
      expiryDate: _expiryDate,
      updatedAt: DateTime.now(),
    );

    context.read<CardProvider>().addCard(card);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Loyalty Card')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Live Preview of Card
            _buildLivePreview(),
            const SizedBox(height: 32),
            
            // 2. Scan Button Area
            _buildScanSection(),
            const SizedBox(height: 32),
            
            // 3. Form Section
            CustomTextField(
              controller: _nameController,
              label: 'Store / Brand Name',
              icon: Icons.store_mall_directory_outlined,
              validator: (v) => v!.isEmpty ? 'Enter name' : null,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _numberController,
              label: 'Card Number',
              icon: Icons.credit_card_outlined,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            
            // 4. Expiry Date Picker
            InkWell(
              onTap: _selectExpiryDate,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark ? Colors.white.withOpacity(0.05) : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.date_range_rounded, color: Colors.blue),
                    const SizedBox(width: 16),
                    Text(
                      _expiryDate == null 
                        ? 'Set Expiry Date (Optional)' 
                        : 'Expires: ${DateFormat('MMM yyyy').format(_expiryDate!)}',
                      style: TextStyle(color: _expiryDate == null ? Colors.grey : Colors.blue, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            
            // 5. Color Selection
            const Text('Choose Card Color', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _colorOptions.length,
                itemBuilder: (context, i) => _buildColorPicker(_colorOptions[i]),
              ),
            ),
            const SizedBox(height: 48),
            
            // 6. Save Button
            PrimaryButton(
              text: 'Save to Vault',
              icon: Icons.check_circle_outline_rounded,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLivePreview() {
    final Color color = Color(int.parse(_selectedColor.replaceFirst('#', '0xff')));
    return Container(
      width: double.infinity,
      height: 180,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            _nameController.text.isEmpty ? 'CARD NAME' : _nameController.text.toUpperCase(),
            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 2),
          ),
          const Spacer(),
          Text(
            _numberController.text.isEmpty ? '**** **** **** ****' : _numberController.text,
            style: const TextStyle(color: Colors.white, fontSize: 18, letterSpacing: 3),
          ),
        ],
      ),
    );
  }

  Widget _buildScanSection() {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.blue.withOpacity(0.2), width: 2),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (context) => SizedBox(
                height: 400,
                child: MobileScanner(onDetect: _onScan),
              ),
            );
          },
          borderRadius: BorderRadius.circular(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.qr_code_scanner_rounded, size: 40, color: Colors.blue),
              const SizedBox(height: 8),
              Text(
                _barcodeValue.isEmpty ? 'SCAN BARCODE' : 'Detected: $_barcodeValue',
                style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, letterSpacing: 1),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildColorPicker(String hex) {
    bool isSelected = _selectedColor == hex;
    Color color = Color(int.parse(hex.replaceFirst('#', '0xff')));
    return GestureDetector(
      onTap: () => setState(() => _selectedColor = hex),
      child: Container(
        width: 44,
        height: 44,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: isSelected ? Border.all(color: Colors.white, width: 3) : null,
          boxShadow: [if (isSelected) BoxShadow(color: color.withOpacity(0.4), blurRadius: 10)],
        ),
        child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
      ),
    );
  }
}
