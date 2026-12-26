import 'package:material_ui/material_ui.dart';

import '../../bridge/api/store.dart' as store;
import '../../bridge/third_party/aio_app/model.dart';
import '../../bridge/third_party/aio_store/records.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';
import '../../design/photo_field.dart';
import 'assets_page.dart';

/// Số tiền nguyên từ ô nhập. Rỗng là không ghi; số lẻ hoặc sai thì báo lỗi ở ô đó.
int? readMoney(BuildContext context, Fields fields, String id) {
  final text = fields.number(context, id);
  if (text.isEmpty) return null;
  final amount = int.tryParse(text);
  if (amount == null) {
    throw AppError(code: ErrorCode.invalidNumber, field: id);
  }
  return amount;
}

/// Như [readMoney], nhưng bắt buộc nhập.
int requireWhole(BuildContext context, Fields fields, String id) =>
    readMoney(context, fields, id) ??
    (throw AppError(code: ErrorCode.required_, field: id));

class AssetEditPage extends StatefulWidget {
  const AssetEditPage({super.key, this.asset});

  final Asset? asset;

  @override
  State<AssetEditPage> createState() => _AssetEditPageState();
}

class _AssetEditPageState extends State<AssetEditPage> {
  late final _fields = Fields({
    'name': widget.asset?.name ?? '',
    'location': widget.asset?.location ?? '',
    'brand': widget.asset?.brand ?? '',
    'model': widget.asset?.model ?? '',
    'serial': widget.asset?.serial ?? '',
    'supplier': widget.asset?.supplier ?? '',
    'note': widget.asset?.note ?? '',
  });
  late String _category = widget.asset?.category ?? assetCategories.first;
  late String? _purchased = widget.asset?.purchasedOn;
  late String? _until = widget.asset?.warrantyUntil;
  late final _photos = PhotoDraft(widget.asset?.id);
  AppError? _error;
  bool _filled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final price = widget.asset?.price;
    if (_filled || price == null) return;
    _filled = true;
    _fields['price'].text = context.number('$price');
  }

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  void _save() {
    final id = store.saveAsset(
      asset: Asset(
        id: widget.asset?.id ?? '',
        name: _fields.text('name'),
        category: _category,
        location: _fields.text('location'),
        brand: _fields.text('brand'),
        model: _fields.text('model'),
        serial: _fields.text('serial'),
        supplier: _fields.text('supplier'),
        purchasedOn: _purchased,
        price: readMoney(context, _fields, 'price'),
        warrantyUntil: _until,
        note: _fields.text('note'),
      ),
    );
    _photos.commit(context, id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final asset = widget.asset;
    Widget text(String id, String label, {int maxLines = 1}) => PlainTextField(
      fields: _fields,
      id: id,
      label: label,
      error: _error,
      maxLines: maxLines,
    );
    return EditScaffold(
      title: asset == null ? l10n.assetAdd : l10n.assetEdit,
      onSave: _save,
      onError: (e) => setState(() => _error = e),
      onDelete: asset == null ? null : () => store.deleteAsset(id: asset.id),
      deleteBody: l10n.assetDeleteBody,
      children: [
        text('name', l10n.name),
        PickField(
          id: 'category',
          label: l10n.assetCategory,
          value: _category,
          options: {
            for (final c in assetCategories) c: assetCategoryLabel(l10n, c),
          },
          onChanged: (v) => setState(() => _category = v),
        ),
        DateField(
          id: 'warranty_until',
          label: l10n.assetWarrantyUntil,
          value: _until,
          clearable: true,
          error: _error,
          onChanged: (d) => setState(() => _until = d),
        ),
        DateField(
          id: 'purchased_on',
          label: l10n.assetPurchased,
          value: _purchased,
          clearable: true,
          error: _error,
          onChanged: (d) => setState(() => _purchased = d),
        ),
        NumberField(
          fields: _fields,
          id: 'price',
          label: l10n.assetPrice,
          suffix: '₫',
          error: _error,
          onChanged: () => setState(() => _error = null),
        ),
        text('location', l10n.assetLocation),
        text('brand', l10n.assetBrand),
        text('model', l10n.assetModel),
        text('serial', l10n.assetSerial),
        text('supplier', l10n.assetSupplier),
        text('note', l10n.note, maxLines: 4),
        PhotoField(draft: _photos),
      ],
    );
  }
}
