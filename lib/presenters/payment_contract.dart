abstract class PaymentView {
  void showQRCode(String qrData);
  void showError(String message);
  void setLoading(bool loading);
}

abstract class PaymentPresenterContract {
  void generateQRCode({
    required String promptPayId,
    required double amount,
  });
  void dispose();
}
