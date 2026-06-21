import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../items/add_item_screen.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final _api = ApiService();
  final _picker = ImagePicker();
  bool _scanning = false;
  String? _status;

  Future<void> _scan(ImageSource source) async {
    final file = await _picker.pickImage(source: source, imageQuality: 85);
    if (file == null) return;

    setState(() { _scanning = true; _status = 'Uploading image...'; });

    try {
      // 1) Upload to Cloudinary via backend
      setState(() => _status = 'Uploading to cloud...');
      final uploadResult = await _api.uploadFile(file.path);
      final imageUrl = uploadResult['data']['url'];

      // 2) Send to AI service for OCR + parsing
      setState(() => _status = 'Reading receipt with AI... 🤖');
      final scanResult = await _api.scanReceipt(file.path);

      setState(() { _scanning = false; _status = null; });

      final structured = scanResult['data']['structured'];
      if (!mounted) return;

      // Show results and let user confirm
      _showScanResults(structured);
    } catch (e) {
      setState(() { _scanning = false; _status = null; });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Scan failed: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  void _showScanResults(Map<String, dynamic> structured) {
    final items = (structured['items'] as List?) ?? [];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        minChildSize: 0.4,
        builder: (context, scroll) => Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(children: [
            const SizedBox(height: 8),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(2))),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(children: [
                const Text('🧾', style: TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Receipt Scanned!', style: Theme.of(context).textTheme.headlineMedium),
                  if (structured['store_name'] != null)
                    Text(structured['store_name'], style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                ])),
              ]),
            ),
            if (items.isNotEmpty) ...[
              Expanded(
                child: ListView.builder(
                  controller: scroll,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final item = items[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.surfaceVariant),
                      ),
                      child: Row(children: [
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(item['name'] ?? 'Item ${i + 1}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                          Text('Category: ${item['suggested_category'] ?? 'others'}',
                              style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        ])),
                        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Text('₱${(item['price'] ?? 0).toStringAsFixed(2)}',
                              style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 14)),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              Navigator.push(context, MaterialPageRoute(
                                builder: (_) => AddItemScreen(prefill: {
                                  'name': item['name'],
                                  'price': item['price'],
                                  'suggested_category': item['suggested_category'],
                                  'purchase_date': structured['purchase_date'],
                                }),
                              ));
                            },
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              textStyle: const TextStyle(fontSize: 12),
                            ),
                            child: const Text('Add'),
                          ),
                        ]),
                      ]),
                    );
                  },
                ),
              ),
            ] else
              Padding(
                padding: const EdgeInsets.all(32),
                child: Center(child: Column(children: [
                  const Text('🤔', style: TextStyle(fontSize: 40)),
                  const SizedBox(height: 12),
                  Text('No items detected', style: Theme.of(context).textTheme.headlineSmall),
                  Text('Try scanning a clearer image', style: TextStyle(color: AppColors.textSecondary)),
                ])),
              ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Receipt Scanner')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_scanning) ...[
                Container(
                  width: 120, height: 120,
                  decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), shape: BoxShape.circle),
                  child: const Center(child: CircularProgressIndicator(strokeWidth: 3)),
                ),
                const SizedBox(height: 24),
                Text(_status ?? 'Processing...', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text('AI is reading your receipt', style: TextStyle(color: AppColors.textSecondary)),
              ] else ...[
                const Text('🧾', style: TextStyle(fontSize: 80)),
                const SizedBox(height: 24),
                Text('Scan a Receipt', style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: 12),
                Text(
                  'Point your camera at a receipt and our AI will automatically extract item details, prices, and dates.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 48),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _scan(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_rounded),
                    label: const Text('Take a Photo'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _scan(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Choose from Gallery'),
                  ),
                ),
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.secondary.withOpacity(0.2)),
                  ),
                  child: Row(children: [
                    const Text('🤖', style: TextStyle(fontSize: 24)),
                    const SizedBox(width: 12),
                    Expanded(child: Text(
                      'Powered by EasyOCR + AI. Works best with clear, well-lit photos.',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    )),
                  ]),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
