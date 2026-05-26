import 'bank.dart';

class PaymentRequest {
  final Bank bank;
  final String promptPayId;
  final double amount;

  const PaymentRequest({
    required this.bank,
    required this.promptPayId,
    required this.amount,
  });
}
