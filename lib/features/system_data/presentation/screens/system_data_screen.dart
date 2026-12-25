import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/lookup_item.dart';
import '../providers/lookup_providers.dart';
import '../widgets/lookup_form_sheet.dart';
import '../widgets/lookup_list_tab.dart';

/// S27 – Sabit Veri Yönetimi (FR-ADM-05). Yalnızca admin; route guard ve Firestore kuralları denetler.
class SystemDataScreen extends ConsumerStatefulWidget {
  const SystemDataScreen({super.key});

  @override
  ConsumerState<SystemDataScreen> createState() => _SystemDataScreenState();
}

class _SystemDataScreenState extends ConsumerState<SystemDataScreen> with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 4, vsync: this);

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _add() => switch (_tabs.index) {
        0 => LookupFormSheet.show(context, title: 'Yeni sektör', item: const Sector(id: '', name: '')),
        2 => LookupFormSheet.show(
            context,
            title: 'Yeni üniversite',
            item: const University(id: '', name: '', cityId: ''),
          ),
        3 => LookupFormSheet.show(
            context,
            title: 'Yeni yetenek',
            item: const Skill(id: '', name: '', category: SkillCategory.technical),
          ),
        _ => null,
      };

  void _edit(LookupItem item) => LookupFormSheet.show(
        context,
        item: item,
        title: switch (item) {
          Sector() => 'Sektörü düzenle',
          University() => 'Üniversiteyi düzenle',
          Skill() => 'Yeteneği düzenle',
          City() => 'Şehir',
        },
      );

  @override
  Widget build(BuildContext context) {
    final cityNames = {for (final city in ref.watch(citiesProvider).value ?? const <City>[]) city.id: city.name};
    return AppScaffold(
      title: 'Sabit Veriler',
      floatingActionButton: ListenableBuilder(
        listenable: _tabs,
        // Şehirler sekmesinde ekleme yok (SYS-R5).
        builder: (_, _) => _tabs.index == 1
            ? const SizedBox.shrink()
            : FloatingActionButton.extended(onPressed: _add, icon: const Icon(Icons.add), label: const Text('Ekle')),
      ),
      body: Column(
        children: [
          TabBar(
            controller: _tabs,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: const [Tab(text: 'Sektörler'), Tab(text: 'Şehirler'), Tab(text: 'Üniversiteler'), Tab(text: 'Yetenekler')],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                LookupListTab<Sector>(provider: sectorsProvider, onEdit: _edit),
                LookupListTab<City>(
                  provider: citiesProvider,
                  subtitleOf: (city) => 'Plaka ${city.plateCode.toString().padLeft(2, '0')}',
                ),
                LookupListTab<University>(
                  provider: universitiesProvider,
                  subtitleOf: (university) => cityNames[university.cityId],
                  onEdit: _edit,
                ),
                LookupListTab<Skill>(
                  provider: skillsProvider,
                  subtitleOf: (skill) => skill.category.displayName,
                  onEdit: _edit,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
