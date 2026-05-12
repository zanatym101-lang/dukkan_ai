final class CashierSession {
  const CashierSession({
    required this.id,
    required this.status,
    required this.openingCashMinor,
    required this.expectedCashMinor,
    required this.actualCashMinor,
    required this.discrepancyMinor,
    required this.openedAt,
    this.closedAt,
    this.closingNotes,
  });

  final String id;
  final String status;
  final int openingCashMinor;
  final int expectedCashMinor;
  final int? actualCashMinor;
  final int discrepancyMinor;
  final DateTime openedAt;
  final DateTime? closedAt;
  final String? closingNotes;

  bool get isOpen => status == 'open';
}

final class TreasuryClosingSnapshot {
  const TreasuryClosingSnapshot({
    required this.sessions,
    required this.todayInflowMinor,
    required this.todayExpenseMinor,
  });

  const TreasuryClosingSnapshot.empty()
    : sessions = const [],
      todayInflowMinor = 0,
      todayExpenseMinor = 0;

  final List<CashierSession> sessions;
  final int todayInflowMinor;
  final int todayExpenseMinor;

  CashierSession? get openSession {
    for (final session in sessions) {
      if (session.isOpen) {
        return session;
      }
    }
    return null;
  }
}
