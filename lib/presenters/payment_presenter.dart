import 'payment_contract.dart';
import '../utils/promptpay_utils.dart';

class PaymentPresenter implements PaymentPresenterContract {
  final PaymentView _view;

  PaymentPresenter(this._view);

  @override
  void generateQRCode({
    required String promptPayId,
    required double amount,
  }) {
    final sanitized = promptPayId.replaceAll(RegExp(r'\D'), '');

    if (sanitized.isEmpty) {
      _view.showError('กรุณากรอกหมายเลขพรอมพ์เพย์หรือเลขบัญชี');
      return;
    }

    if (sanitized.length != 10 && sanitized.length != 13) {
      _view.showError(
        'หมายเลข พรอมพ์เพย์หรือเลขบัญชีไม่ถูกต้อง',
      );
      return;
    }

    if (amount <= 0) {
      _view.showError('กรุณากรอกจำนวนเงินที่ถูกต้อง');
      return;
    }

    _view.setLoading(true);
    try {
      final qrData = PromptPayUtils.generatePayload(
        promptPayId: sanitized,
        amount: amount,
      );
      _view.showQRCode(qrData);
    } catch (_) {
      _view.showError('เกิดข้อผิดพลาดในการสร้าง QR Code');
    } finally {
      _view.setLoading(false);
    }
  }

  @override
  void dispose() {}
}
