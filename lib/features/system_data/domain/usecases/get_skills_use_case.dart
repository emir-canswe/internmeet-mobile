import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/lookup_item.dart';
import '../repositories/lookup_repository.dart';

/// Yetenekler; pasif olanlar da gelir.
class GetSkillsUseCase implements UseCase<List<Skill>, NoParams> {
  const GetSkillsUseCase(this._repository);
  final LookupRepository _repository;

  @override
  Future<Result<List<Skill>>> call(NoParams params) => _repository.getSkills();
}
