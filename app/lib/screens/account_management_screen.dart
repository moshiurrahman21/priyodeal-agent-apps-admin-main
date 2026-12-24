import 'package:flutter/material.dart';
import '../services/finance_service.dart';
import '../theme/app_theme.dart';
import 'account_history_screen.dart';
import 'transfer_screen.dart';
import 'add_account_screen.dart';

class AccountManagementScreen extends StatefulWidget {
  const AccountManagementScreen({super.key});

  @override
  State<AccountManagementScreen> createState() => _AccountManagementScreenState();
}

class _AccountManagementScreenState extends State<AccountManagementScreen> {
  bool _hideBalance = false;

  String _mask(double amt) =>
      _hideBalance ? '৳ •••••' : PartnerFinanceService.formatTaka(amt);

  Future<void> _openTransferPage() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddTransferScreen()));
    if (mounted) setState(() {});
  }

  Future<void> _openAddAccountPage() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddAccountScreen()));
    if (mounted) setState(() {});
  }

  Future<void> _openTotalReport() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AccountTotalReportScreen()),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openHistory(String accountType) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AccountHistoryScreen(accountType: accountType)),
    );
    if (mounted) setState(() {});
  }

  Widget _accountPill(String type, IconData icon, String title, String value) {
    return InkWell(
      onTap: () => _openHistory(type),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.11),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.white70, size: 14),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderCol = isDark ? const Color(0xFF23304A) : const Color(0xFFE6EBF4);
    final totalBalance = PartnerFinanceService.totalBalance;
    final cashBal = PartnerFinanceService.cashBalance;
    final bankBal = PartnerFinanceService.bankBalance;
    final mfsBal = PartnerFinanceService.mfsBalance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('মোট ব্যালেন্স ও অ্যাকাউন্ট', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
            tooltip: 'রিপোর্ট',
            onPressed: _openTotalReport,
            icon: const Icon(Icons.assessment_outlined, size: 21),
          ),
          TextButton.icon(
            onPressed: _openTransferPage,
            icon: const Icon(Icons.swap_horiz_rounded, size: 18),
            label: const Text('ট্রান্সফার', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
        children: [
          // ── Balance Card (Moved from Home: Total Balance + Report + Cash/Bank/MFS) ──
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF111C33) : const Color(0xFF0C2340),
              borderRadius: BorderRadius.circular(22),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x280C2340),
                  blurRadius: 14,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'মোট ব্যালেন্স',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () => setState(() => _hideBalance = !_hideBalance),
                          child: Icon(
                            _hideBalance
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: Colors.white70,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                    InkWell(
                      onTap: _openTotalReport,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.assessment_outlined, size: 14, color: Colors.white),
                            SizedBox(width: 4),
                            Text(
                              'রিপোর্ট',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _mask(totalBalance),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _accountPill(
                        'cash',
                        Icons.account_balance_wallet_outlined,
                        'ক্যাশ',
                        _mask(cashBal),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _accountPill(
                        'bank',
                        Icons.account_balance_outlined,
                        'ব্যাংক',
                        _mask(bankBal),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _accountPill(
                        'mfs',
                        Icons.phone_android_rounded,
                        'মোবাইল ব্যাংকিং',
                        _mask(mfsBal),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'সব অ্যাকাউন্ট',
            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          ...PartnerFinanceService.accounts.map((acc) {
            final metaParts = [
              if (acc.provider != null && acc.provider!.isNotEmpty) acc.provider!,
              if (acc.accountNumber != null && acc.accountNumber!.isNotEmpty) acc.accountNumber!,
              'হিস্ট্রি দেখতে ট্যাপ করুন ›',
            ];

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => _openHistory(acc.type),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: borderCol),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: PartnerTheme.primaryBlue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          acc.type == 'cash'
                              ? Icons.account_balance_wallet_outlined
                              : (acc.type == 'bank' ? Icons.account_balance_outlined : Icons.phone_android_rounded),
                          color: PartnerTheme.primaryBlue,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(acc.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                            const SizedBox(height: 2),
                            Text(metaParts.join(' • '), style: const TextStyle(fontSize: 10.5, color: Colors.grey), overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(PartnerFinanceService.formatTaka(acc.balance), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddAccountPage,
        icon: const Icon(Icons.add_rounded),
        label: const Text('নতুন অ্যাকাউন্ট', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}
