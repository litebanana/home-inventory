import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../services/api_service.dart';
import '../../services/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/constants.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _api = ApiService();
  Map<String, dynamic>? _analytics;
  bool _loading = true;
  final _currencyFmt = NumberFormat.currency(locale: 'en_PH', symbol: '₱');

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await _api.getDashboardAnalytics();
      if (mounted) setState(() { _analytics = data['data']; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: _load,
        color: AppColors.primary,
        child: CustomScrollView(
          slivers: [
            // App bar
            SliverToBoxAdapter(
              child: Container(
                color: AppColors.surface,
                padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 16,
                    left: 24, right: 24, bottom: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Good ${_greeting()},', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
                          Text(user?['name'] ?? 'Homeowner', style: Theme.of(context).textTheme.displaySmall),
                        ],
                      ),
                    ),
                    CircleAvatar(
                      backgroundColor: AppColors.primary.withOpacity(0.15),
                      radius: 22,
                      child: Text(
                        (user?['name'] as String? ?? 'H')[0].toUpperCase(),
                        style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 18),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (_loading)
              const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
            else if (_analytics == null)
              const SliverFillRemaining(child: Center(child: Text('Could not load data')))
            else
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Value card
                    _buildValueCard(),
                    const SizedBox(height: 16),

                    // Stats row
                    _buildStatsRow(),
                    const SizedBox(height: 24),

                    // Warranty alerts
                    if ((_analytics!['warranties']['expiring30Days'] ?? 0) > 0) ...[
                      _buildWarrantyAlert(),
                      const SizedBox(height: 24),
                    ],

                    // Recent items
                    _buildSectionHeader('Recently Added'),
                    const SizedBox(height: 12),
                    _buildRecentItems(),
                    const SizedBox(height: 24),

                    // Category breakdown
                    _buildSectionHeader('By Category'),
                    const SizedBox(height: 12),
                    _buildCategoryBreakdown(),
                    const SizedBox(height: 32),
                  ]),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildValueCard() {
    final overview = _analytics!['overview'];
    final current = (overview['totalCurrentValue'] ?? 0).toDouble();
    final original = (overview['totalOriginalValue'] ?? 0).toDouble();
    final loss = (overview['depreciationLoss'] ?? 0).toDouble();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🏡', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text('Total Asset Value', style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13)),
            ],
          ),
          const SizedBox(height: 12),
          Text(_currencyFmt.format(current),
              style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Row(
            children: [
              _valueChip('${overview['totalItems']} items', Icons.inventory_2_outlined),
              const SizedBox(width: 12),
              if (loss > 0)
                _valueChip('-${_currencyFmt.format(loss)} depreciation', Icons.trending_down),
            ],
          ),
        ],
      ),
    );
  }

  Widget _valueChip(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 13),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    final warranties = _analytics!['warranties'];
    return Row(
      children: [
        Expanded(child: _statCard('Active Warranties', warranties['active'].toString(), '🛡️', AppColors.secondary)),
        const SizedBox(width: 12),
        Expanded(child: _statCard('Expiring Soon', warranties['expiring30Days'].toString(), '⚠️', AppColors.warning)),
        const SizedBox(width: 12),
        Expanded(child: _statCard('Maintenance Due', (_analytics!['maintenanceDue'] as List).length.toString(), '🔧', AppColors.info)),
      ],
    );
  }

  Widget _statCard(String label, String value, String emoji, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: color)),
          Text(label, style: TextStyle(fontSize: 11, color: AppColors.textSecondary), maxLines: 2),
        ],
      ),
    );
  }

  Widget _buildWarrantyAlert() {
    final count = _analytics!['warranties']['expiring30Days'];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.warning.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.warning.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Text('⚠️', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$count ${count == 1 ? 'warranty' : 'warranties'} expiring soon',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                Text('Check your warranties before they expire', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.warning),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(title, style: Theme.of(context).textTheme.headlineMedium);
  }

  Widget _buildRecentItems() {
    final items = (_analytics!['recentItems'] as List?) ?? [];
    if (items.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.surfaceVariant)),
        child: Center(child: Column(children: [
          const Text('📦', style: TextStyle(fontSize: 36)),
          const SizedBox(height: 8),
          Text('No items yet', style: TextStyle(color: AppColors.textSecondary)),
          Text('Tap + to add your first item', style: TextStyle(color: AppColors.textHint, fontSize: 12)),
        ])),
      );
    }
    return Column(
      children: items.map((item) => _recentItemTile(item)).toList(),
    );
  }

  Widget _recentItemTile(Map<String, dynamic> item) {
    final category = item['category'] as String? ?? 'others';
    final color = AppColors.categoryColor(category);
    final emoji = AppConstants.categoryIcons[category] ?? '📦';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.surfaceVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
            child: Center(child: Text(emoji, style: const TextStyle(fontSize: 20))),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              Text(AppConstants.categoryNames[category] ?? category,
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ]),
          ),
          if (item['currentValue'] != null)
            Text(_currencyFmt.format((item['currentValue']).toDouble()),
                style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildCategoryBreakdown() {
    final categories = (_analytics!['categoryBreakdown'] as List?) ?? [];
    if (categories.isEmpty) return const SizedBox.shrink();
    return Column(
      children: categories.take(5).map((cat) {
        final category = cat['_id'] as String? ?? 'others';
        final color = AppColors.categoryColor(category);
        final emoji = AppConstants.categoryIcons[category] ?? '📦';
        final count = cat['count'] ?? 0;
        final value = (cat['totalValue'] ?? 0).toDouble();
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.surfaceVariant),
          ),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(AppConstants.categoryNames[category] ?? category,
                    style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
              ),
              Text('$count items', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              const SizedBox(width: 12),
              Text(_currencyFmt.format(value),
                  style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13)),
            ],
          ),
        );
      }).toList(),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'morning';
    if (hour < 17) return 'afternoon';
    return 'evening';
  }
}
