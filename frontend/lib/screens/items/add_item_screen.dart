import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/constants.dart';

class AddItemScreen extends StatefulWidget {
  final Map<String, dynamic>? prefill; // From receipt scan
  const AddItemScreen({super.key, this.prefill});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _api = ApiService();
  final _nameCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();
  final _serialCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String _category = 'others';
  String _condition = 'good';
  DateTime? _purchaseDate;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.prefill != null) {
      _nameCtrl.text = widget.prefill!['name'] ?? '';
      _priceCtrl.text = widget.prefill!['price']?.toString() ?? '';
      _category = widget.prefill!['suggested_category'] ?? 'others';
      if (widget.prefill!['purchase_date'] != null) {
        _purchaseDate = DateTime.tryParse(widget.prefill!['purchase_date']);
      }
    }
  }

  Future<void> _save() async {
    if (_nameCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Item name is required')));
      return;
    }

    setState(() => _saving = true);
    try {
      await _api.createItem({
        'name': _nameCtrl.text.trim(),
        'brand': _brandCtrl.text.trim().isEmpty ? null : _brandCtrl.text.trim(),
        'model': _modelCtrl.text.trim().isEmpty ? null : _modelCtrl.text.trim(),
        'serialNumber': _serialCtrl.text.trim().isEmpty ? null : _serialCtrl.text.trim(),
        'category': _category,
        'condition': _condition,
        'purchasePrice': double.tryParse(_priceCtrl.text),
        'currentValue': double.tryParse(_priceCtrl.text),
        'purchaseDate': _purchaseDate?.toIso8601String(),
        'notes': _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Item added successfully!'), backgroundColor: AppColors.success),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Add Item'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : Text('Save', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 16)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _sectionLabel('Basic Info'),
          const SizedBox(height: 12),
          TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Item name *', prefixIcon: Icon(Icons.label_outline))),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: TextField(controller: _brandCtrl, decoration: const InputDecoration(labelText: 'Brand', prefixIcon: Icon(Icons.business_outlined)))),
            const SizedBox(width: 12),
            Expanded(child: TextField(controller: _modelCtrl, decoration: const InputDecoration(labelText: 'Model'))),
          ]),
          const SizedBox(height: 12),
          TextField(controller: _serialCtrl, decoration: const InputDecoration(labelText: 'Serial Number', prefixIcon: Icon(Icons.qr_code_outlined))),

          const SizedBox(height: 24),
          _sectionLabel('Category'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: AppConstants.categoryNames.entries.map((e) {
              final selected = _category == e.key;
              return ChoiceChip(
                label: Text('${AppConstants.categoryIcons[e.key]} ${e.value}'),
                selected: selected,
                onSelected: (_) => setState(() => _category = e.key),
                selectedColor: AppColors.categoryColor(e.key).withOpacity(0.2),
                labelStyle: TextStyle(
                  color: selected ? AppColors.categoryColor(e.key) : AppColors.textSecondary,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  fontSize: 12,
                ),
                side: BorderSide(color: selected ? AppColors.categoryColor(e.key) : AppColors.surfaceVariant),
                backgroundColor: AppColors.surface,
              );
            }).toList(),
          ),

          const SizedBox(height: 24),
          _sectionLabel('Condition'),
          const SizedBox(height: 12),
          Row(
            children: AppConstants.conditionLabels.entries.map((e) {
              final selected = _condition == e.key;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: GestureDetector(
                    onTap: () => setState(() => _condition = e.key),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary.withOpacity(0.12) : AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: selected ? AppColors.primary : AppColors.surfaceVariant),
                      ),
                      child: Center(child: Text(e.value,
                          style: TextStyle(fontSize: 11, color: selected ? AppColors.primary : AppColors.textSecondary,
                              fontWeight: selected ? FontWeight.w600 : FontWeight.normal))),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 24),
          _sectionLabel('Purchase Details'),
          const SizedBox(height: 12),
          TextField(
            controller: _priceCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Purchase Price (₱)',
              prefixIcon: Icon(Icons.payments_outlined),
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _purchaseDate ?? DateTime.now(),
                firstDate: DateTime(1990),
                lastDate: DateTime.now(),
                builder: (context, child) => Theme(
                  data: Theme.of(context).copyWith(colorScheme: ColorScheme.light(primary: AppColors.primary)),
                  child: child!,
                ),
              );
              if (picked != null) setState(() => _purchaseDate = picked);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.surfaceVariant),
              ),
              child: Row(
                children: [
                  Icon(Icons.calendar_today_outlined, color: AppColors.textSecondary, size: 20),
                  const SizedBox(width: 12),
                  Text(
                    _purchaseDate == null ? 'Purchase Date' : DateFormat('MMM d, yyyy').format(_purchaseDate!),
                    style: TextStyle(color: _purchaseDate == null ? AppColors.textHint : AppColors.textPrimary),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          _sectionLabel('Notes'),
          const SizedBox(height: 12),
          TextField(
            controller: _notesCtrl,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Additional notes...', alignLabelWithHint: true),
          ),
          const SizedBox(height: 32),
        ]),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(text, style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 0.5));
  }
}
