import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/physics1_preview/physics22_classroom.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

void main() {
  const units = {
    'ME22-13': ('matter_energy_2022', ['D03','D04','P1-03','P2-03']),
    'RW22-03': ('reaction_world_2022', ['D04','D05','P1-04','P2-05']),
    'RW22-09': ('reaction_world_2022', ['D03','D04','P1-03','P2-03']),
  };
  test('R01 science actual data: display options stay paired, canonical keys stable', () {
    final distribution = <int,int>{};
    for (final entry in units.entries) {
      final id = entry.key, info = entry.value;
      final bank = parsePracticeTxt(
        File('assets/science/'+info.$1+'/'+id+'.practice.txt').readAsStringSync(),
        expectedUnit:id,
      );
      final sequence = <String>[];
      for (final qid in info.$2) {
        final q = bank.questions.singleWhere((q) => q.id==qid);
        final original = AssessmentItem(id: id+'-'+qid,prompt:q.prompt,explanation:q.explanation,
          options:q.options,correctOption:q.answerIndex);
        for (var round=0;round<8;round++) {
          final display=shuffledR01ScienceOptions(original,round:round);
          final repeat=shuffledR01ScienceOptions(display,round:round);
          expect(display.canonicalSource,same(original),reason:original.id);
          expect(display.id,original.id);
          expect(display.options.toSet(),original.options.toSet());
          expect(display.options[display.correctOption!],original.options[original.correctOption!]);
          expect(display.explanation,original.explanation);
          expect(repeat.options,display.options);
          expect(repeat.correctOption,display.correctOption);
          expect(original.options,q.options);
          expect(original.correctOption,q.answerIndex);
          if(round==0){
            sequence.add((display.correctOption!+1).toString());
            distribution.update(display.correctOption!,(n)=>n+1,ifAbsent:()=>1);
          }
        }
      }
      expect(sequence.join(),isNot('1345'),reason:id);
    }
    expect(distribution.length,greaterThanOrEqualTo(3));
  });
  test('ordinal guard and feedback permutation are safe', () {
    const id='ME22-13-D03';
    const choices=['a','b','c','d','e'];
    const feedback=['A','B','C','D','E'];
    const original=AssessmentItem(id:id,prompt:'질문',explanation:'해설',
      options:choices, correctOption:2, optionFeedback:feedback);
    final display=shuffledR01ScienceOptions(original,round:5);
    for(var i=0;i<5;i++) {
      expect(display.optionFeedback[i],feedback[choices.indexOf(display.options[i])]);
    }
    const ordinal=AssessmentItem(id:id,prompt:'질문',explanation:'③은 정답',
      options:choices, correctOption:2);
    expect(shuffledR01ScienceOptions(ordinal),same(ordinal));
    const outsider=AssessmentItem(id:'ME22-13-D01',prompt:'질문',explanation:'해설',
      options:choices,correctOption:2);
    expect(shuffledR01ScienceOptions(outsider),same(outsider));
    const ox=AssessmentItem(id:id,prompt:'질문',explanation:'해설',wholeStatementOx:true);
    expect(shuffledR01ScienceOptions(ox),same(ox));
  });
}
