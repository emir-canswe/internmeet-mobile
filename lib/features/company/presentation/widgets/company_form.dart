import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_dropdown_field.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/form_page_layout.dart';
import '../../../system_data/domain/entities/lookup_item.dart';
import '../../../system_data/presentation/providers/lookup_providers.dart';
import '../../../system_data/presentation/widgets/lookup_dropdown.dart';
import '../../domain/entities/company.dart';
import '../../domain/entities/company_info.dart';
import '../../domain/services/company_validators.dart';
import '../providers/company_form_controller.dart';

/// Şirket bilgileri formu (FR-COMP-01, FR-COMP-03).
class CompanyForm extends ConsumerStatefulWidget {
  const CompanyForm({super.key, this.company});

  /// İlk kayıtta null.
  final Company? company;

  @override
  ConsumerState<CompanyForm> createState() => _CompanyFormState();
}

class _CompanyFormState extends ConsumerState<CompanyForm> {
  late final _info = widget.company?.info;
  final _memberTitle = TextEditingController();
  late final _name = TextEditingController(text: _info?.name);
  late final _taxNumber = TextEditingController(text: _info?.taxNumber);
  late final _address = TextEditingController(text: _info?.address);
  late final _website = TextEditingController(text: _info?.website);
  late final _description = TextEditingController(text: _info?.description);
  late String? _sectorId = _info?.sectorId;
  late String? _sectorName = _info?.sectorName;
  late String? _cityId = _info?.cityId;
  late String? _cityName = _info?.cityName;
  late String? _employeeCount = _info?.employeeCount;

  @override
  void dispose() {
    for (final controller in [_memberTitle, _name, _taxNumber, _address, _website, _description]) {
      controller.dispose();
    }
    super.dispose();
  }

  CompanyInfo _edited() => CompanyInfo(
        name: _name.text.trim(),
        taxNumber: _taxNumber.text.trim(),
        sectorId: _sectorId!,
        sectorName: _sectorName!,
        cityId: _cityId!,
        cityName: _cityName!,
        address: _address.text.trim(),
        employeeCount: _employeeCount!,
        website: Validators.normalizeUrl(_website.text),
        description: _description.text.trim(),
      );

  /// Düzenleme ayrı sayfadır, kapatılır. İlk kayıtta sayfa menüdedir: şirket oluşunca kendiliğinden değişir.
  void _close() {
    if (context.canPop()) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final company = widget.company;
    final controller = ref.read(companyFormControllerProvider.notifier);
    return FormPageLayout(
      isLoading: ref.watch(companyFormControllerProvider).isLoading,
      submitLabel: switch (company) {
        null => 'Onaya gönder',
        Company(isRejected: true) => 'Tekrar gönder',
        _ => 'Kaydet',
      },
      successMessage: company == null || company.isRejected ? 'Şirketiniz onaya gönderildi.' : 'Kaydedildi.',
      onSave: () => company == null
          ? controller.create(_edited(), memberTitle: _memberTitle.text)
          : controller.saveChanges(company, _edited()),
      onSaved: _close,
      onLeave: () => context.canPop() ? context.pop() : context.go(AppRoutes.home),
      fieldsBuilder: (enabled) => [
        if (company == null)
          Text(
            'İlan yayınlayabilmek için şirket bilgilerinizi girin. Bilgileriniz kariyer merkezinin onayına gider.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        AppTextField(
          label: 'Şirket adı',
          controller: _name,
          validator: CompanyValidators.name,
          prefixIcon: Icons.business_outlined,
          enabled: enabled,
        ),
        AppTextField(
          label: 'Vergi numarası',
          controller: _taxNumber,
          validator: CompanyValidators.taxNumber,
          keyboardType: TextInputType.number,
          prefixIcon: Icons.receipt_long_outlined,
          enabled: enabled,
        ),
        LookupDropdown<Sector>(
          label: 'Sektör',
          provider: sectorsProvider,
          selectedId: _sectorId,
          requiredMessage: 'Sektör seçin.',
          prefixIcon: Icons.category_outlined,
          enabled: enabled,
          onChanged: (sector) => setState(() {
            _sectorId = sector.id;
            _sectorName = sector.name;
          }),
        ),
        LookupDropdown<City>(
          label: 'Şehir',
          provider: citiesProvider,
          selectedId: _cityId,
          requiredMessage: 'Şehir seçin.',
          prefixIcon: Icons.location_city_outlined,
          enabled: enabled,
          onChanged: (city) => setState(() {
            _cityId = city.id;
            _cityName = city.name;
          }),
        ),
        AppTextField(
          label: 'Adres',
          controller: _address,
          validator: CompanyValidators.address,
          keyboardType: TextInputType.streetAddress,
          prefixIcon: Icons.place_outlined,
          enabled: enabled,
        ),
        AppDropdownField<String>(
          label: 'Çalışan sayısı',
          values: CompanyInfo.employeeCounts,
          labelOf: (value) => value,
          value: _employeeCount,
          requiredMessage: 'Çalışan sayısını seçin.',
          prefixIcon: Icons.groups_outlined,
          enabled: enabled,
          onChanged: (value) => _employeeCount = value,
        ),
        AppTextField(
          label: 'Web sitesi (isteğe bağlı)',
          hint: 'sirketiniz.com',
          controller: _website,
          validator: Validators.url,
          keyboardType: TextInputType.url,
          prefixIcon: Icons.link,
          enabled: enabled,
        ),
        AppTextField(
          label: 'Açıklama',
          controller: _description,
          validator: CompanyValidators.description,
          maxLines: 5,
          maxLength: CompanyValidators.maxDescriptionLength,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          enabled: enabled,
        ),
        if (company == null)
          AppTextField(
            label: 'Sizin unvanınız',
            hint: 'İK Uzmanı',
            controller: _memberTitle,
            validator: CompanyValidators.memberTitle,
            textInputAction: TextInputAction.done,
            prefixIcon: Icons.badge_outlined,
            enabled: enabled,
          ),
      ],
    );
  }
}
