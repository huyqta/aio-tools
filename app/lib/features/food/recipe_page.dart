import 'package:material_ui/material_ui.dart';

import '../../bridge/api/tools.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';

class RecipePage extends StatefulWidget {
  const RecipePage({super.key});

  @override
  State<RecipePage> createState() => _RecipePageState();
}

class _RecipePageState extends State<RecipePage> {
  final _fields = Fields({'servings': '4', 'wanted': '6'});

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (result, error) = compute(
      () => scaleRecipe(
        text: _fields.text('text'),
        servings: _fields.number(context, 'servings'),
        wanted: _fields.number(context, 'wanted'),
        decimalComma: context.number('0.5').contains(','),
      ),
    );
    Widget people(String id, String label) => NumberField(
      fields: _fields,
      id: id,
      label: label,
      suffix: l10n.peopleShort,
      error: error,
      onChanged: () => setState(() {}),
    );
    return ToolScaffold(
      toolId: 'recipe',
      title: l10n.toolRecipe,
      children: [
        FormColumn(
          children: [
            people('servings', l10n.recipeServings),
            people('wanted', l10n.recipeWanted),
            PlainTextField(
              fields: _fields,
              id: 'text',
              label: l10n.recipeInput,
              hint: l10n.recipeSample,
              maxLines: 12,
              onChanged: () => setState(() {}),
            ),
          ],
        ),
        OutputText(result),
        NoteText(l10n.recipeNote),
      ],
    );
  }
}
