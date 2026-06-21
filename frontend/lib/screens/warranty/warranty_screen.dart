import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';

class WarrantyScreen extends StatefulWidget {
  const WarrantyScreen({super.key});

  @override
  State<WarrantyScreen> createState() => _WarrantyScreenState();
}

class _WarrantyScreenState extends State<WarrantyScreen> {
  final _api = ApiService();
  final _queryCtrl = TextEditingController();
  List<dynamic> _warranties = [];
  bool _loading = true;
  String? _aiAnswer;
  bool _aiLoading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await _api.getWarranties();
      if (mounted) setState(() { _warranties = data['data'] ?? []; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _askAI() async {
    if (_queryCtrl.text.isEmpty) return;
    setState(() { _aiLoading = true; _aiAnswer = null; });
    try {
      final response = await _api.askWarrantyAssistant(_queryCtrl.text);
      if (mounted) setState(() { _aiAnswer = response['data']['answer']; _aiLoading = false; });
    } catch (_) {
      if (mounted) setState(() { _aiAnswer = 'AI service unavailable.'; _aiLoading = false; });
    }
  }

  Color _getStatusColor(int daysLeft) {
    if (daysLeft < 0) return AppColors.error;
    if (daysLeft <= 30) return AppColors.warning;
    if (daysLeft <= 90) return AppColors.info;
    return AppColors.success;
  }

  String _getStatusLabel(int daysLeft) {
    if (daysLeft < 0) return 'Expired';
    if (daysLeft == 0) return 'Expires today!';
    if (daysLeft <= 30) return '$daysLeft days left';
    if (daysLeft <= 90) return '$daysLeft days left';
    return '${(daysLeft / 30).ceil()} months left';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Warranties')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: CustomScrollView(
                slivers: [
                  // AI Assistant section
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppColors.secondary.withOpacity(0.15), AppColors.primary.withOpacity(0.1)],
                            begin: Alignment.topLeft, end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.secondary.withOpacity(0.3)),
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            const Text('🤖', style: TextStyle(fontSize: 20)),
                            const SizedBox(width: 8),
                            Text('AI Warranty Assistant', style: Theme.of(context).textTheme.headlineSmall),
                          ]),
                          const SizedBox(height: 12),
                          Row(children: [
                            Expanded(
                              child: TextField(
                                controller: _queryCtrl,
                                decoration: InputDecoration(
                                  hintText: 'e.g. "When does my laptop expire?"',
                                  fillColor: AppColors.surface,
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                ),
                                onSubmitted: (_) => _askAI(),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: _aiLoading ? null : _askAI,
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.all(14),
                                minimumSize: Size.zero,
                              ),
                              child: _aiLoading
                                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                  : const Icon(Icons.send_rounded, size: 20),
                            ),
                          ]),
                          if (_aiAnswer != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.secondary.withOpacity(0.3)),
                              ),
                              child: Text(_aiAnswer!, style: const TextStyle(fontSize: 14, height: 1.5)),
                            ),
                          ],
                        ]),
                      ),
                    ),
                  ),

                  // Warranty list
                  if (_warranties.isEmpty)
                    SliverFillRemaining(child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Text('🛡️', style: TextStyle(fontSize: 56)),
                      const SizedBox(height: 16),
                      Text('No warranties yet', style: Theme.of(context).textTheme.headlineSmall),
                      Text('Add warranties to your items', style: TextStyle(color: AppColors.textSecondary)),
                    ])))
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, i) => _buildWarrantyCard(_warranties[i]),
                          childCount: _warranties.length,
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildWarrantyCard(Map<String, dynamic> warranty) {
    final daysLeft = warranty['daysUntilExpiry'] as int? ?? 0;
    final statusColor = _getStatusColor(daysLeft);
    final item = warranty['item'] as Map<String, dynamic>?;
    final expDate = DateTime.tryParse(warranty['expirationDate'] ?? '');
    final formattedDate = expDate != null ? DateFormat('MMM d, yyyy').format(expDate) : 'Unknown';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withOpacity(0.3), width: 1.5),
      ),
      child: Row(children: [
        Container(
          width: 48, height: 48,
          decoration: BoxDecoration(color: statusColor.withOpacity(0.1), shape: BoxShape.circle),
          child: Center(child: Icon(Icons.shield_rounded, color: statusColor, size: 24)),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(item?['name'] ?? 'Unknown Item', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          if (item?['brand'] != null)
            Text(item!['brand'], style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          const SizedBox(height: 4),
          Text('Expires: $formattedDate', style: TextStyle(color: AppColors.textHint, fontSize: 12)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(_getStatusLabel(daysLeft),
              style: TextStyle(color: statusColor, fontWeight: FontWeight.w600, fontSize: 12)),
        ),
      ]),
    );
  }
}
