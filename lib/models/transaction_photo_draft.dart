import 'dart:typed_data';

class TransactionPhotoDraft {
  const TransactionPhotoDraft({
    required this.bytes,
    required this.fileName,
    required this.mimeType,
  });

  final Uint8List bytes;
  final String fileName;
  final String mimeType;
}
