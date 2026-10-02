import 'package:morpheusmath/features/science/data/cart_practice_items.dart';
import 'package:morpheusmath/features/science/data/physics_advanced_practice.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/science/data/physics_mechanics_advanced.dart';
import 'package:morpheusmath/features/science/data/physics_topic_practice.dart';
import 'package:morpheusmath/features/science/data/science_subject_practice.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 연습 1은 기존 은행, 심화 1(-A)은 힘역학 심화 은행.
class PhysicsCurriculumPractice {
  PhysicsCurriculumPractice._();

  static List<SciencePredictItem> forLevelId(String levelId) {
    final topic = PhysicsForest.topicIdOf(levelId);
    if (levelId.endsWith('-A')) {
      return PhysicsMechanicsAdvanced.forTopic(topic);
    }
    return forTopic(topic);
  }

  static List<SciencePredictItem> forTopic(String id) {
    if (id == 'P-ME-C2-03') return CartPracticeItems.all;
    final adv = PhysicsAdvancedPractice.forTopic(id);
    if (adv.isNotEmpty) return adv;
    final subject = ScienceSubjectPractice.forTopic(id);
    if (subject.isNotEmpty) return subject;
    return PhysicsTopicPractice.forTopic(id);
  }
}