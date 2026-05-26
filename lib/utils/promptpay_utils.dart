/// Generates a PromptPay EMVCo QR payload (Thai standard)
class PromptPayUtils {
  static String generatePayload({
    required String promptPayId,
    required double amount,
  }) {
    // Normalize phone number: 0XXXXXXXXX → 0066XXXXXXXXX
    final String target;
    if (promptPayId.length == 10 && promptPayId.startsWith('0')) {
      target = '0066${promptPayId.substring(1)}';
    } else {
      // National ID / Tax ID (13 digits)
      target = promptPayId;
    }

    // Determine account tag: 01 = mobile, 02 = national ID / tax ID
    final accountTag = (promptPayId.length == 10) ? '01' : '02';
    final accountValue =
        '$accountTag${target.length.toString().padLeft(2, '0')}$target';

    const guid = 'A000000677010111';
    final guidValue = '00${guid.length.toString().padLeft(2, '0')}$guid';

    final merchantAccountData = '$guidValue$accountValue';
    final merchantAccountField =
        '29${merchantAccountData.length.toString().padLeft(2, '0')}$merchantAccountData';

    final amountStr = amount.toStringAsFixed(2);
    final amountField =
        '54${amountStr.length.toString().padLeft(2, '0')}$amountStr';

    // Build payload up to CRC tag
    final payload = StringBuffer()
      ..write('000201') // Payload Format Indicator
      ..write('010212') // Point of Initiation Method (dynamic)
      ..write(merchantAccountField) // Merchant Account Info (PromptPay)
      ..write('5303764') // Transaction Currency: THB
      ..write(amountField) // Transaction Amount
      ..write('5802TH') // Country Code
      ..write('6304'); // CRC tag (value computed below)

    final crc = _crc16Ccitt(payload.toString());
    return '${payload.toString()}${crc.toRadixString(16).toUpperCase().padLeft(4, '0')}';
  }

  /// CRC-16/CCITT-FALSE (poly 0x1021, init 0xFFFF)
  static int _crc16Ccitt(String data) {
    int crc = 0xFFFF;
    for (final byte in data.codeUnits) {
      crc ^= (byte << 8);
      for (int i = 0; i < 8; i++) {
        if ((crc & 0x8000) != 0) {
          crc = ((crc << 1) ^ 0x1021) & 0xFFFF;
        } else {
          crc = (crc << 1) & 0xFFFF;
        }
      }
    }
    return crc;
  }
}
