import 'package:flutter/material.dart';

import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_tab_bar.dart';
import '../../domain/entities/company_status.dart';
import '../widgets/company_list_tab.dart';

/// S21 – Şirket Onayları (FR-CAR-01, FR-CAR-02). Kariyer merkezi ve admin.
class CompanyApprovalsScreen extends StatelessWidget {
  const CompanyApprovalsScreen({super.key});

  static const _tabs = [
    (status: CompanyStatus.pending, label: 'Bekleyen', empty: 'Onay bekleyen şirket yok.'),
    (status: CompanyStatus.approved, label: 'Onaylanan', empty: 'Henüz onaylanan şirket yok.'),
    (status: CompanyStatus.rejected, label: 'Reddedilen', empty: 'Reddedilen şirket yok.'),
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tabs.length,
      child: AppScaffold(
        title: 'Şirket Onayları',
        body: Column(
          children: [
            AppTabBar(labels: [for (final tab in _tabs) tab.label]),
            Expanded(
              child: TabBarView(
                children: [
                  for (final tab in _tabs) CompanyListTab(status: tab.status, emptyMessage: tab.empty),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
