import 'package:material_ui/material_ui.dart';

import '../../bridge/api/tools.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';

class LoanPage extends StatefulWidget {
  const LoanPage({super.key});

  @override
  State<LoanPage> createState() => _LoanPageState();
}

class _LoanPageState extends State<LoanPage> {
  final _fields = Fields({'rate': '10', 'months': '12'});
  bool _equalPrincipal = false;

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (loan, error) = compute(
      () => calculateLoan(
        principal: _fields.number(context, 'principal'),
        rate: _fields.number(context, 'rate'),
        months: _fields.number(context, 'months'),
        equalPrincipal: _equalPrincipal,
      ),
    );
    Widget field(String id, String label, String suffix) => NumberField(
      fields: _fields,
      id: id,
      label: label,
      suffix: suffix,
      error: error,
      onChanged: () => setState(() {}),
    );
    return ToolScaffold(
      toolId: 'loan',
      title: l10n.toolLoan,
      children: [
        FormColumn(
          children: [
            field('principal', l10n.loanPrincipal, '₫'),
            field('rate', l10n.loanRate, '%'),
            field('months', l10n.loanMonths, l10n.monthsShort),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: false, label: Text(l10n.loanAnnuity)),
                ButtonSegment(
                  value: true,
                  label: Text(l10n.loanEqualPrincipal),
                ),
              ],
              selected: {_equalPrincipal},
              onSelectionChanged: (s) =>
                  setState(() => _equalPrincipal = s.first),
            ),
          ],
        ),
        ResultPanel(
          label: _equalPrincipal ? l10n.loanFirst : l10n.loanMonthly,
          value: loan == null ? null : context.money(loan.firstPayment),
          details: [
            if (loan != null) ...[
              if (_equalPrincipal)
                '${l10n.loanLast}: ${context.money(loan.lastPayment)}',
              '${l10n.loanInterest}: ${context.money(loan.totalInterest)}',
              '${l10n.loanPaid}: ${context.money(loan.totalPaid)}',
            ],
          ],
        ),
        NoteText(l10n.loanNote),
        if (loan != null)
          ExpansionTile(
            title: Text(l10n.loanSchedule),
            children: [
              // Kỳ hạn dài tới 600 dòng, nên chỉ dựng dòng đang nhìn thấy.
              SizedBox(
                height: 360,
                child: ListView.builder(
                  itemCount: loan.rows.length,
                  itemBuilder: (context, i) {
                    final row = loan.rows[i];
                    return ListTile(
                      title: Text(
                        '${l10n.loanMonth(row.month)}: ${context.money(row.payment)}',
                      ),
                      subtitle: Text(
                        '${l10n.loanPart} ${context.money(row.principal)}, '
                        '${l10n.loanInterestShort} ${context.money(row.interest)}\n'
                        '${l10n.loanBalance} ${context.money(row.balance)}',
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
      ],
    );
  }
}
