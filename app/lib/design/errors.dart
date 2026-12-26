import 'package:material_ui/material_ui.dart';

import '../bridge/third_party/aio_app/model.dart';
import '../l10n/app_localizations.dart';
import 'formats.dart';

String errorText(AppLocalizations l10n, ErrorCode code, {String? example}) =>
    switch (code) {
      ErrorCode.required_ => l10n.errRequired,
      ErrorCode.invalidNumber => l10n.errorInvalidNumber(example ?? '12'),
      ErrorCode.tooLong => l10n.errorNumberTooLong,
      ErrorCode.mustBePositive => l10n.errMustBePositive,
      ErrorCode.negative => l10n.errNegative,
      ErrorCode.outOfRange => l10n.errOutOfRange,
      ErrorCode.invalidDate => l10n.errInvalidDate,
      ErrorCode.dateOrder => l10n.errDateOrder,
      ErrorCode.futureDate => l10n.errFutureDate,
      ErrorCode.duplicateDate => l10n.errDuplicateDate,
      ErrorCode.readingTooLow => l10n.errReadingTooLow,
      ErrorCode.readingTooHigh => l10n.errReadingTooHigh,
      ErrorCode.invalidTiers => l10n.errInvalidTiers,
      ErrorCode.inUse => l10n.errInUse,
      ErrorCode.notFound => l10n.errNotFound,
      ErrorCode.weakPassword => l10n.errWeakPassword,
      ErrorCode.wrongPassword => l10n.errWrongPassword,
      ErrorCode.badBackup => l10n.errBadBackup,
      ErrorCode.newerData => l10n.errNewerData,
      ErrorCode.odometerOrder => l10n.errOdometer,
      ErrorCode.invalidFormat => l10n.errInvalidFormat,
      ErrorCode.pdfLocked => l10n.errPdfLocked,
      ErrorCode.noPages => l10n.errNoPages,
      ErrorCode.alreadySmall => l10n.errAlreadySmall,
      ErrorCode.storage => l10n.errStorage,
    };

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Chạy một thao tác ghi dữ liệu; lỗi thì báo và trả về `false`.
bool attempt(BuildContext context, void Function() action) {
  try {
    action();
    return true;
  } on AppError catch (e) {
    showMessage(context, errorText(context.l10n, e.code));
    return false;
  }
}

/// Hỏi lại trước khi xóa hoặc thay dữ liệu.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
}) async {
  final colors = Theme.of(context).colorScheme;
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          key: const ValueKey('confirm'),
          style: FilledButton.styleFrom(
            backgroundColor: colors.error,
            foregroundColor: colors.onError,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: Text(action),
        ),
      ],
    ),
  );
  return yes ?? false;
}
