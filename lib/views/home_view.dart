import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/bank.dart';
import '../presenters/payment_contract.dart';
import '../presenters/payment_presenter.dart';
import 'qr_code_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> implements PaymentView {
  late final PaymentPresenterContract _presenter;

  Bank? _selectedBank;
  final _promptPayController = TextEditingController();
  final _amountController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _presenter = PaymentPresenter(this);
  }

  @override
  void dispose() {
    _presenter.dispose();
    _promptPayController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  // ── PaymentView callbacks ────────────────────────────────────────────────

  @override
  void showQRCode(String qrData) {
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QRCodeView(
          qrData: qrData,
          bank: _selectedBank!,
          amount: double.parse(_amountController.text),
          promptPayId: _promptPayController.text.trim(),
        ),
      ),
    );
  }

  @override
  void showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void setLoading(bool loading) {
    if (!mounted) return;
    setState(() => _isLoading = loading);
  }

  // ── Actions ─────────────────────────────────────────────────────────────

  void _onGenerateQR() {
    if (_selectedBank == null) {
      showError('กรุณาเลือกธนาคาร');
      return;
    }
    final amount = double.tryParse(_amountController.text);
    if (amount == null) {
      showError('กรุณากรอกจำนวนเงินที่ถูกต้อง');
      return;
    }
    _presenter.generateQRCode(
      promptPayId: _promptPayController.text.trim(),
      amount: amount,
    );
  }

  // ── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Scan Me!'),
        centerTitle: true,
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionLabel('เลือกธนาคาร'),
            const SizedBox(height: 12),
            _buildBankGrid(),
            const SizedBox(height: 24),
            _sectionLabel('เลขพรอมพ์เพย์ หรือ เลขบัญชีธนาคาร'),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _promptPayController,
              hint: 'กรอกหมายเลขพรอมพ์เพย์หรือเลขบัญชี',
              icon: Icons.phone_android,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(13),
              ],
            ),
            const SizedBox(height: 20),
            _sectionLabel('จำนวนเงิน (บาท)'),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _amountController,
              hint: '0.00',
              icon: Icons.payments_outlined,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              suffixText: 'THB',
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _onGenerateQR,
                icon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.qr_code_2),
                label: const Text(
                  'QR Code',
                  style: TextStyle(fontSize: 17),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) => Text(
        text,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      );

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required TextInputType keyboardType,
    required List<TextInputFormatter> inputFormatters,
    String? suffixText,
  }) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return TextField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon),
            suffixText: controller.text.isEmpty ? suffixText : null,
            suffixIcon: controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 18),
                    onPressed: () => controller.clear(),
                    splashRadius: 18,
                  )
                : null,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFDDE1E7)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFDDE1E7)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Theme.of(context).colorScheme.primary,
                width: 2,
              ),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        );
      },
    );
  }

  Widget _buildBankGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.82,
      ),
      itemCount: Bank.thaiBanks.length,
      itemBuilder: (_, index) {
        final bank = Bank.thaiBanks[index];
        final isSelected = _selectedBank?.id == bank.id;
        return GestureDetector(
          onTap: () => setState(() => _selectedBank = bank),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              color: isSelected ? bank.color : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? bank.color : const Color(0xFFDDE1E7),
                width: isSelected ? 2 : 1,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: bank.color.withAlpha(90),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      )
                    ]
                  : [
                      const BoxShadow(
                        color: Color(0x0D000000),
                        blurRadius: 4,
                        offset: Offset(0, 1),
                      )
                    ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    bank.logoAsset,
                    width: 44,
                    height: 44,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  bank.shortName,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
