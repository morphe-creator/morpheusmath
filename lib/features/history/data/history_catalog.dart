import 'dart:math';

import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_111.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_112.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_113.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_114.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_121.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_131.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_132.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_133.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_134.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_141.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_142.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_143.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_151.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_152.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_153.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_154.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_155.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_161.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_162.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_211.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_221.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_222.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_223.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_231.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_232.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_233.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_234.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_241.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_242.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_243.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_244.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_251.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_252.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_261.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_311.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_312.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_321.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_322.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_323.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_331.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_332.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_333.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_341.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_342.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_343.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_351.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_361.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_362.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_411.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_412.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_421.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_422.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_431.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_441.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_442.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_443.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_451.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_452.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_453.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_461.dart';
import 'package:morpheusmath/features/history/data/history_memory_h1_471.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_421.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_431.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_441.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_442.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_511.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_512.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_521.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_522.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_531.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_611.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_612.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_613.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_614.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_615.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_616.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_621.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_622.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_631.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_632.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_633.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_641.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_642.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_421.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_431.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_441.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_442.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_511.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_512.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_521.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_522.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_531.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_611.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_612.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_613.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_614.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_615.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_616.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_621.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_622.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_631.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_632.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_633.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_641.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_642.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_421.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_431.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_441.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_442.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_511.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_512.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_521.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_522.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_531.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_611.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_612.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_613.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_614.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_615.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_616.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_621.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_622.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_631.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_632.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_633.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_641.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_642.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_111.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_112.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_121.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_122.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_131.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_211.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_212.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_221.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_222.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_231.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_311.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_312.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_313.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_321.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_322.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_331.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_332.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_341.dart';
import 'package:morpheusmath/features/history/data/history_memory_h2_411.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_111.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_112.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_113.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_114.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_121.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_131.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_132.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_133.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_134.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_141.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_142.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_143.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_151.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_152.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_153.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_154.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_155.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_161.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_162.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_211.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_221.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_222.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_223.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_231.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_232.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_233.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_234.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_241.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_242.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_243.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_244.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_251.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_252.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_261.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_311.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_312.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_321.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_322.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_323.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_331.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_332.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_333.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_341.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_342.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_343.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_351.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_361.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_362.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_411.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_412.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_421.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_422.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_431.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_441.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_442.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_443.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_451.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_452.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_453.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_461.dart';
import 'package:morpheusmath/features/history/data/history_pages_h1_471.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_111.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_112.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_121.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_122.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_131.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_211.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_212.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_221.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_222.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_231.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_311.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_312.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_313.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_321.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_322.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_331.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_332.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_341.dart';
import 'package:morpheusmath/features/history/data/history_pages_h2_411.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_111.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_112.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_113.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_114.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_121.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_131.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_132.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_133.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_134.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_141.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_142.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_143.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_151.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_152.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_153.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_154.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_155.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_161.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_162.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_211.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_221.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_222.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_223.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_231.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_232.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_233.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_234.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_241.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_242.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_243.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_244.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_251.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_252.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_261.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_311.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_312.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_321.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_322.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_323.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_331.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_332.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_333.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_341.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_342.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_343.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_351.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_361.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_362.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_411.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_412.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_421.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_422.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_431.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_441.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_442.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_443.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_451.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_452.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_453.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_461.dart';
import 'package:morpheusmath/features/history/data/history_practice_h1_471.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_111.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_112.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_121.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_122.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_131.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_211.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_212.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_221.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_222.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_231.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_311.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_312.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_313.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_321.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_322.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_331.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_332.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_341.dart';
import 'package:morpheusmath/features/history/data/history_practice_h2_411.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 역사 DualPane·연습·암기 입구. 단원이 늘면 여기만 잇습니다.
class HistoryPages {
  HistoryPages._();

  static List<ScienceDualPage> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<ScienceDualPage> forTopic(String id) {
    if (id.startsWith('HST1-111')) return HistoryPagesH1111.forTopic(id);
    if (id.startsWith('HST1-112')) return HistoryPagesH1112.forTopic(id);
    if (id.startsWith('HST1-113')) return HistoryPagesH1113.forTopic(id);
    if (id.startsWith('HST1-114')) return HistoryPagesH1114.forTopic(id);
    if (id.startsWith('HST1-121')) return HistoryPagesH1121.forTopic(id);
    if (id.startsWith('HST1-131')) return HistoryPagesH1131.forTopic(id);
    if (id.startsWith('HST1-132')) return HistoryPagesH1132.forTopic(id);
    if (id.startsWith('HST1-133')) return HistoryPagesH1133.forTopic(id);
    if (id.startsWith('HST1-134')) return HistoryPagesH1134.forTopic(id);
    if (id.startsWith('HST1-141')) return HistoryPagesH1141.forTopic(id);
    if (id.startsWith('HST1-142')) return HistoryPagesH1142.forTopic(id);
    if (id.startsWith('HST1-143')) return HistoryPagesH1143.forTopic(id);
    if (id.startsWith('HST1-151')) return HistoryPagesH1151.forTopic(id);
    if (id.startsWith('HST1-152')) return HistoryPagesH1152.forTopic(id);
    if (id.startsWith('HST1-153')) return HistoryPagesH1153.forTopic(id);
    if (id.startsWith('HST1-154')) return HistoryPagesH1154.forTopic(id);
    if (id.startsWith('HST1-155')) return HistoryPagesH1155.forTopic(id);
    if (id.startsWith('HST1-161')) return HistoryPagesH1161.forTopic(id);
    if (id.startsWith('HST1-162')) return HistoryPagesH1162.forTopic(id);
    if (id.startsWith('HST1-211')) return HistoryPagesH1211.forTopic(id);
    if (id.startsWith('HST1-221')) return HistoryPagesH1221.forTopic(id);
    if (id.startsWith('HST1-222')) return HistoryPagesH1222.forTopic(id);
    if (id.startsWith('HST1-223')) return HistoryPagesH1223.forTopic(id);
    if (id.startsWith('HST1-231')) return HistoryPagesH1231.forTopic(id);
    if (id.startsWith('HST1-232')) return HistoryPagesH1232.forTopic(id);
    if (id.startsWith('HST1-233')) return HistoryPagesH1233.forTopic(id);
    if (id.startsWith('HST1-234')) return HistoryPagesH1234.forTopic(id);
    if (id.startsWith('HST1-241')) return HistoryPagesH1241.forTopic(id);
    if (id.startsWith('HST1-242')) return HistoryPagesH1242.forTopic(id);
    if (id.startsWith('HST1-243')) return HistoryPagesH1243.forTopic(id);
    if (id.startsWith('HST1-244')) return HistoryPagesH1244.forTopic(id);
    if (id.startsWith('HST1-251')) return HistoryPagesH1251.forTopic(id);
    if (id.startsWith('HST1-252')) return HistoryPagesH1252.forTopic(id);
    if (id.startsWith('HST1-261')) return HistoryPagesH1261.forTopic(id);
    if (id.startsWith('HST1-311')) return HistoryPagesH1311.forTopic(id);
    if (id.startsWith('HST1-312')) return HistoryPagesH1312.forTopic(id);
    if (id.startsWith('HST1-321')) return HistoryPagesH1321.forTopic(id);
    if (id.startsWith('HST1-322')) return HistoryPagesH1322.forTopic(id);
    if (id.startsWith('HST1-323')) return HistoryPagesH1323.forTopic(id);
    if (id.startsWith('HST1-331')) return HistoryPagesH1331.forTopic(id);
    if (id.startsWith('HST1-332')) return HistoryPagesH1332.forTopic(id);
    if (id.startsWith('HST1-333')) return HistoryPagesH1333.forTopic(id);
    if (id.startsWith('HST1-341')) return HistoryPagesH1341.forTopic(id);
    if (id.startsWith('HST1-342')) return HistoryPagesH1342.forTopic(id);
    if (id.startsWith('HST1-343')) return HistoryPagesH1343.forTopic(id);
    if (id.startsWith('HST1-351')) return HistoryPagesH1351.forTopic(id);
    if (id.startsWith('HST1-361')) return HistoryPagesH1361.forTopic(id);
    if (id.startsWith('HST1-362')) return HistoryPagesH1362.forTopic(id);
    if (id.startsWith('HST1-411')) return HistoryPagesH1411.forTopic(id);
    if (id.startsWith('HST1-412')) return HistoryPagesH1412.forTopic(id);
    if (id.startsWith('HST1-421')) return HistoryPagesH1421.forTopic(id);
    if (id.startsWith('HST1-422')) return HistoryPagesH1422.forTopic(id);
    if (id.startsWith('HST1-431')) return HistoryPagesH1431.forTopic(id);
    if (id.startsWith('HST1-441')) return HistoryPagesH1441.forTopic(id);
    if (id.startsWith('HST1-442')) return HistoryPagesH1442.forTopic(id);
    if (id.startsWith('HST1-443')) return HistoryPagesH1443.forTopic(id);
    if (id.startsWith('HST1-451')) return HistoryPagesH1451.forTopic(id);
    if (id.startsWith('HST1-452')) return HistoryPagesH1452.forTopic(id);
    if (id.startsWith('HST1-453')) return HistoryPagesH1453.forTopic(id);
    if (id.startsWith('HST1-461')) return HistoryPagesH1461.forTopic(id);
    if (id.startsWith('HST1-471')) return HistoryPagesH1471.forTopic(id);
    if (id.startsWith('HST2-111')) return HistoryPagesH2111.forTopic(id);
    if (id.startsWith('HST2-112')) return HistoryPagesH2112.forTopic(id);
    if (id.startsWith('HST2-121')) return HistoryPagesH2121.forTopic(id);
    if (id.startsWith('HST2-122')) return HistoryPagesH2122.forTopic(id);
    if (id.startsWith('HST2-131')) return HistoryPagesH2131.forTopic(id);
    if (id.startsWith('HST2-211')) return HistoryPagesH2211.forTopic(id);
    if (id.startsWith('HST2-212')) return HistoryPagesH2212.forTopic(id);
    if (id.startsWith('HST2-221')) return HistoryPagesH2221.forTopic(id);
    if (id.startsWith('HST2-222')) return HistoryPagesH2222.forTopic(id);
    if (id.startsWith('HST2-231')) return HistoryPagesH2231.forTopic(id);
    if (id.startsWith('HST2-311')) return HistoryPagesH2311.forTopic(id);
    if (id.startsWith('HST2-312')) return HistoryPagesH2312.forTopic(id);
    if (id.startsWith('HST2-313')) return HistoryPagesH2313.forTopic(id);
    if (id.startsWith('HST2-321')) return HistoryPagesH2321.forTopic(id);
    if (id.startsWith('HST2-322')) return HistoryPagesH2322.forTopic(id);
    if (id.startsWith('HST2-331')) return HistoryPagesH2331.forTopic(id);
    if (id.startsWith('HST2-332')) return HistoryPagesH2332.forTopic(id);
    if (id.startsWith('HST2-341')) return HistoryPagesH2341.forTopic(id);
    if (id.startsWith('HST2-411')) return HistoryPagesH2411.forTopic(id);
    if (id.startsWith('HST2-421')) return HistoryPagesH2421.forTopic(id);
    if (id.startsWith('HST2-431')) return HistoryPagesH2431.forTopic(id);
    if (id.startsWith('HST2-441')) return HistoryPagesH2441.forTopic(id);
    if (id.startsWith('HST2-442')) return HistoryPagesH2442.forTopic(id);
    if (id.startsWith('HST2-511')) return HistoryPagesH2511.forTopic(id);
    if (id.startsWith('HST2-512')) return HistoryPagesH2512.forTopic(id);
    if (id.startsWith('HST2-521')) return HistoryPagesH2521.forTopic(id);
    if (id.startsWith('HST2-522')) return HistoryPagesH2522.forTopic(id);
    if (id.startsWith('HST2-531')) return HistoryPagesH2531.forTopic(id);
    if (id.startsWith('HST2-611')) return HistoryPagesH2611.forTopic(id);
    if (id.startsWith('HST2-612')) return HistoryPagesH2612.forTopic(id);
    if (id.startsWith('HST2-614')) return HistoryPagesH2614.forTopic(id);
    if (id.startsWith('HST2-615')) return HistoryPagesH2615.forTopic(id);
    if (id.startsWith('HST2-616')) return HistoryPagesH2616.forTopic(id);
    if (id.startsWith('HST2-613')) return HistoryPagesH2613.forTopic(id);
    if (id.startsWith('HST2-621')) return HistoryPagesH2621.forTopic(id);
    if (id.startsWith('HST2-622')) return HistoryPagesH2622.forTopic(id);
    if (id.startsWith('HST2-631')) return HistoryPagesH2631.forTopic(id);
    if (id.startsWith('HST2-632')) return HistoryPagesH2632.forTopic(id);
    if (id.startsWith('HST2-633')) return HistoryPagesH2633.forTopic(id);
    if (id.startsWith('HST2-641')) return HistoryPagesH2641.forTopic(id);
    if (id.startsWith('HST2-642')) return HistoryPagesH2642.forTopic(id);
    return const [];
  }
}

class HistoryPractice {
  HistoryPractice._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  /// 화면에서 단원을 열 때 쓴다. 중등 한국사(HST2)는 열 때마다 보기를 새로 섞는다.
  static List<SciencePredictItem> forLevelIdShuffled(String levelId) {
    final items = forLevelId(levelId);
    return levelId.startsWith('HST2-')
        ? _HistoryQuizBalancer.reshuffled(items)
        : items;
  }

  /// 연습 화면용. 보기 순서는 세션마다 섞는다.
  static List<SciencePredictItem> forTopic(String id) =>
      _HistoryQuizBalancer.items(rawForTopic(id));

  /// 모의시험용. 보기 순서와 정답 인덱스를 원본 그대로 둔다.
  static List<SciencePredictItem> rawForTopic(String id) {
    if (id.startsWith('HST1-111')) {
      return HistoryPracticeH1111.forTopic(id);
    }
    if (id.startsWith('HST1-112')) {
      return HistoryPracticeH1112.forTopic(id);
    }
    if (id.startsWith('HST1-113')) {
      return HistoryPracticeH1113.forTopic(id);
    }
    if (id.startsWith('HST1-114')) {
      return HistoryPracticeH1114.forTopic(id);
    }
    if (id.startsWith('HST1-121')) {
      return HistoryPracticeH1121.forTopic(id);
    }
    if (id.startsWith('HST1-131')) {
      return HistoryPracticeH1131.forTopic(id);
    }
    if (id.startsWith('HST1-132')) {
      return HistoryPracticeH1132.forTopic(id);
    }
    if (id.startsWith('HST1-133')) {
      return HistoryPracticeH1133.forTopic(id);
    }
    if (id.startsWith('HST1-134')) {
      return HistoryPracticeH1134.forTopic(id);
    }
    if (id.startsWith('HST1-141')) {
      return HistoryPracticeH1141.forTopic(id);
    }
    if (id.startsWith('HST1-142')) {
      return HistoryPracticeH1142.forTopic(id);
    }
    if (id.startsWith('HST1-143')) {
      return HistoryPracticeH1143.forTopic(id);
    }
    if (id.startsWith('HST1-151')) {
      return HistoryPracticeH1151.forTopic(id);
    }
    if (id.startsWith('HST1-152')) {
      return HistoryPracticeH1152.forTopic(id);
    }
    if (id.startsWith('HST1-153')) {
      return HistoryPracticeH1153.forTopic(id);
    }
    if (id.startsWith('HST1-154')) {
      return HistoryPracticeH1154.forTopic(id);
    }
    if (id.startsWith('HST1-155')) {
      return HistoryPracticeH1155.forTopic(id);
    }
    if (id.startsWith('HST1-161')) {
      return HistoryPracticeH1161.forTopic(id);
    }
    if (id.startsWith('HST1-162')) {
      return HistoryPracticeH1162.forTopic(id);
    }
    if (id.startsWith('HST1-211')) {
      return HistoryPracticeH1211.forTopic(id);
    }
    if (id.startsWith('HST1-221')) {
      return HistoryPracticeH1221.forTopic(id);
    }
    if (id.startsWith('HST1-222')) {
      return HistoryPracticeH1222.forTopic(id);
    }
    if (id.startsWith('HST1-223')) {
      return HistoryPracticeH1223.forTopic(id);
    }
    if (id.startsWith('HST1-231')) {
      return HistoryPracticeH1231.forTopic(id);
    }
    if (id.startsWith('HST1-232')) {
      return HistoryPracticeH1232.forTopic(id);
    }
    if (id.startsWith('HST1-233')) {
      return HistoryPracticeH1233.forTopic(id);
    }
    if (id.startsWith('HST1-234')) {
      return HistoryPracticeH1234.forTopic(id);
    }
    if (id.startsWith('HST1-241')) {
      return HistoryPracticeH1241.forTopic(id);
    }
    if (id.startsWith('HST1-242')) {
      return HistoryPracticeH1242.forTopic(id);
    }
    if (id.startsWith('HST1-243')) {
      return HistoryPracticeH1243.forTopic(id);
    }
    if (id.startsWith('HST1-244')) {
      return HistoryPracticeH1244.forTopic(id);
    }
    if (id.startsWith('HST1-251')) {
      return HistoryPracticeH1251.forTopic(id);
    }
    if (id.startsWith('HST1-252')) {
      return HistoryPracticeH1252.forTopic(id);
    }
    if (id.startsWith('HST1-261')) {
      return HistoryPracticeH1261.forTopic(id);
    }
    if (id.startsWith('HST1-311')) {
      return HistoryPracticeH1311.forTopic(id);
    }
    if (id.startsWith('HST1-312')) {
      return HistoryPracticeH1312.forTopic(id);
    }
    if (id.startsWith('HST1-321')) {
      return HistoryPracticeH1321.forTopic(id);
    }
    if (id.startsWith('HST1-322')) {
      return HistoryPracticeH1322.forTopic(id);
    }
    if (id.startsWith('HST1-323')) {
      return HistoryPracticeH1323.forTopic(id);
    }
    if (id.startsWith('HST1-331')) {
      return HistoryPracticeH1331.forTopic(id);
    }
    if (id.startsWith('HST1-332')) {
      return HistoryPracticeH1332.forTopic(id);
    }
    if (id.startsWith('HST1-333')) {
      return HistoryPracticeH1333.forTopic(id);
    }
    if (id.startsWith('HST1-341')) {
      return HistoryPracticeH1341.forTopic(id);
    }
    if (id.startsWith('HST1-342')) {
      return HistoryPracticeH1342.forTopic(id);
    }
    if (id.startsWith('HST1-343')) {
      return HistoryPracticeH1343.forTopic(id);
    }
    if (id.startsWith('HST1-351')) {
      return HistoryPracticeH1351.forTopic(id);
    }
    if (id.startsWith('HST1-361')) {
      return HistoryPracticeH1361.forTopic(id);
    }
    if (id.startsWith('HST1-362')) {
      return HistoryPracticeH1362.forTopic(id);
    }
    if (id.startsWith('HST1-411')) {
      return HistoryPracticeH1411.forTopic(id);
    }
    if (id.startsWith('HST1-412')) {
      return HistoryPracticeH1412.forTopic(id);
    }
    if (id.startsWith('HST1-421')) {
      return HistoryPracticeH1421.forTopic(id);
    }
    if (id.startsWith('HST1-422')) {
      return HistoryPracticeH1422.forTopic(id);
    }
    if (id.startsWith('HST1-431')) {
      return HistoryPracticeH1431.forTopic(id);
    }
    if (id.startsWith('HST1-441')) {
      return HistoryPracticeH1441.forTopic(id);
    }
    if (id.startsWith('HST1-442')) {
      return HistoryPracticeH1442.forTopic(id);
    }
    if (id.startsWith('HST1-443')) {
      return HistoryPracticeH1443.forTopic(id);
    }
    if (id.startsWith('HST1-451')) {
      return HistoryPracticeH1451.forTopic(id);
    }
    if (id.startsWith('HST1-452')) {
      return HistoryPracticeH1452.forTopic(id);
    }
    if (id.startsWith('HST1-453')) {
      return HistoryPracticeH1453.forTopic(id);
    }
    if (id.startsWith('HST1-461')) {
      return HistoryPracticeH1461.forTopic(id);
    }
    if (id.startsWith('HST1-471')) {
      return HistoryPracticeH1471.forTopic(id);
    }
    if (id.startsWith('HST2-111')) {
      return HistoryPracticeH2111.forTopic(id);
    }
    if (id.startsWith('HST2-112')) {
      return HistoryPracticeH2112.forTopic(id);
    }
    if (id.startsWith('HST2-121')) {
      return HistoryPracticeH2121.forTopic(id);
    }
    if (id.startsWith('HST2-122')) {
      return HistoryPracticeH2122.forTopic(id);
    }
    if (id.startsWith('HST2-131')) {
      return HistoryPracticeH2131.forTopic(id);
    }
    if (id.startsWith('HST2-211')) {
      return HistoryPracticeH2211.forTopic(id);
    }
    if (id.startsWith('HST2-212')) {
      return HistoryPracticeH2212.forTopic(id);
    }
    if (id.startsWith('HST2-221')) {
      return HistoryPracticeH2221.forTopic(id);
    }
    if (id.startsWith('HST2-222')) {
      return HistoryPracticeH2222.forTopic(id);
    }
    if (id.startsWith('HST2-231')) {
      return HistoryPracticeH2231.forTopic(id);
    }
    if (id.startsWith('HST2-311')) {
      return HistoryPracticeH2311.forTopic(id);
    }
    if (id.startsWith('HST2-312')) {
      return HistoryPracticeH2312.forTopic(id);
    }
    if (id.startsWith('HST2-313')) {
      return HistoryPracticeH2313.forTopic(id);
    }
    if (id.startsWith('HST2-321')) {
      return HistoryPracticeH2321.forTopic(id);
    }
    if (id.startsWith('HST2-322')) {
      return HistoryPracticeH2322.forTopic(id);
    }
    if (id.startsWith('HST2-331')) {
      return HistoryPracticeH2331.forTopic(id);
    }
    if (id.startsWith('HST2-332')) {
      return HistoryPracticeH2332.forTopic(id);
    }
    if (id.startsWith('HST2-341')) {
      return HistoryPracticeH2341.forTopic(id);
    }
    if (id.startsWith('HST2-411')) {
      return HistoryPracticeH2411.forTopic(id);
    }
    if (id.startsWith('HST2-421')) {
      return HistoryPracticeH2421.forTopic(id);
    }
    if (id.startsWith('HST2-431')) {
      return HistoryPracticeH2431.forTopic(id);
    }
    if (id.startsWith('HST2-441')) {
      return HistoryPracticeH2441.forTopic(id);
    }
    if (id.startsWith('HST2-442')) {
      return HistoryPracticeH2442.forTopic(id);
    }
    if (id.startsWith('HST2-511')) {
      return HistoryPracticeH2511.forTopic(id);
    }
    if (id.startsWith('HST2-512')) {
      return HistoryPracticeH2512.forTopic(id);
    }
    if (id.startsWith('HST2-521')) {
      return HistoryPracticeH2521.forTopic(id);
    }
    if (id.startsWith('HST2-522')) {
      return HistoryPracticeH2522.forTopic(id);
    }
    if (id.startsWith('HST2-531')) {
      return HistoryPracticeH2531.forTopic(id);
    }
    if (id.startsWith('HST2-611')) {
      return HistoryPracticeH2611.forTopic(id);
    }
    if (id.startsWith('HST2-612')) {
      return HistoryPracticeH2612.forTopic(id);
    }
    if (id.startsWith('HST2-614')) {
      return HistoryPracticeH2614.forTopic(id);
    }
    if (id.startsWith('HST2-615')) {
      return HistoryPracticeH2615.forTopic(id);
    }
    if (id.startsWith('HST2-616')) {
      return HistoryPracticeH2616.forTopic(id);
    }
    if (id.startsWith('HST2-613')) {
      return HistoryPracticeH2613.forTopic(id);
    }
    if (id.startsWith('HST2-621')) {
      return HistoryPracticeH2621.forTopic(id);
    }
    if (id.startsWith('HST2-622')) {
      return HistoryPracticeH2622.forTopic(id);
    }
    if (id.startsWith('HST2-631')) {
      return HistoryPracticeH2631.forTopic(id);
    }
    if (id.startsWith('HST2-632')) {
      return HistoryPracticeH2632.forTopic(id);
    }
    if (id.startsWith('HST2-633')) {
      return HistoryPracticeH2633.forTopic(id);
    }
    if (id.startsWith('HST2-641')) {
      return HistoryPracticeH2641.forTopic(id);
    }
    if (id.startsWith('HST2-642')) {
      return HistoryPracticeH2642.forTopic(id);
    }
    return const [];
  }
}

class HistoryMemory {
  HistoryMemory._();

  /// 화면에서 암기 퀴즈를 열 때 쓴다. 중등 한국사(HST2)는 열 때마다 새로 섞는다.
  static ScienceMemoryPack? forTopicShuffled(String id) {
    final pack = forTopic(id);
    return id.startsWith('HST2-') ? _HistoryQuizBalancer.reshuffledPack(pack) : pack;
  }

  static ScienceMemoryPack? forTopic(String id) {
    if (id.startsWith('HST1-111')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1111.forTopic(id));
    }
    if (id.startsWith('HST1-112')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1112.forTopic(id));
    }
    if (id.startsWith('HST1-113')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1113.forTopic(id));
    }
    if (id.startsWith('HST1-114')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1114.forTopic(id));
    }
    if (id.startsWith('HST1-121')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1121.forTopic(id));
    }
    if (id.startsWith('HST1-131')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1131.forTopic(id));
    }
    if (id.startsWith('HST1-132')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1132.forTopic(id));
    }
    if (id.startsWith('HST1-133')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1133.forTopic(id));
    }
    if (id.startsWith('HST1-134')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1134.forTopic(id));
    }
    if (id.startsWith('HST1-141')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1141.forTopic(id));
    }
    if (id.startsWith('HST1-142')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1142.forTopic(id));
    }
    if (id.startsWith('HST1-143')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1143.forTopic(id));
    }
    if (id.startsWith('HST1-151')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1151.forTopic(id));
    }
    if (id.startsWith('HST1-152')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1152.forTopic(id));
    }
    if (id.startsWith('HST1-153')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1153.forTopic(id));
    }
    if (id.startsWith('HST1-154')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1154.forTopic(id));
    }
    if (id.startsWith('HST1-155')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1155.forTopic(id));
    }
    if (id.startsWith('HST1-161')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1161.forTopic(id));
    }
    if (id.startsWith('HST1-162')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1162.forTopic(id));
    }
    if (id.startsWith('HST1-211')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1211.forTopic(id));
    }
    if (id.startsWith('HST1-221')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1221.forTopic(id));
    }
    if (id.startsWith('HST1-222')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1222.forTopic(id));
    }
    if (id.startsWith('HST1-223')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1223.forTopic(id));
    }
    if (id.startsWith('HST1-231')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1231.forTopic(id));
    }
    if (id.startsWith('HST1-232')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1232.forTopic(id));
    }
    if (id.startsWith('HST1-233')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1233.forTopic(id));
    }
    if (id.startsWith('HST1-234')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1234.forTopic(id));
    }
    if (id.startsWith('HST1-241')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1241.forTopic(id));
    }
    if (id.startsWith('HST1-242')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1242.forTopic(id));
    }
    if (id.startsWith('HST1-243')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1243.forTopic(id));
    }
    if (id.startsWith('HST1-244')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1244.forTopic(id));
    }
    if (id.startsWith('HST1-251')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1251.forTopic(id));
    }
    if (id.startsWith('HST1-252')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1252.forTopic(id));
    }
    if (id.startsWith('HST1-261')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1261.forTopic(id));
    }
    if (id.startsWith('HST1-311')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1311.forTopic(id));
    }
    if (id.startsWith('HST1-312')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1312.forTopic(id));
    }
    if (id.startsWith('HST1-321')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1321.forTopic(id));
    }
    if (id.startsWith('HST1-322')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1322.forTopic(id));
    }
    if (id.startsWith('HST1-323')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1323.forTopic(id));
    }
    if (id.startsWith('HST1-331')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1331.forTopic(id));
    }
    if (id.startsWith('HST1-332')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1332.forTopic(id));
    }
    if (id.startsWith('HST1-333')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1333.forTopic(id));
    }
    if (id.startsWith('HST1-341')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1341.forTopic(id));
    }
    if (id.startsWith('HST1-342')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1342.forTopic(id));
    }
    if (id.startsWith('HST1-343')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1343.forTopic(id));
    }
    if (id.startsWith('HST1-351')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1351.forTopic(id));
    }
    if (id.startsWith('HST1-361')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1361.forTopic(id));
    }
    if (id.startsWith('HST1-362')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1362.forTopic(id));
    }
    if (id.startsWith('HST1-411')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1411.forTopic(id));
    }
    if (id.startsWith('HST1-412')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1412.forTopic(id));
    }
    if (id.startsWith('HST1-421')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1421.forTopic(id));
    }
    if (id.startsWith('HST1-422')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1422.forTopic(id));
    }
    if (id.startsWith('HST1-431')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1431.forTopic(id));
    }
    if (id.startsWith('HST1-441')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1441.forTopic(id));
    }
    if (id.startsWith('HST1-442')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1442.forTopic(id));
    }
    if (id.startsWith('HST1-443')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1443.forTopic(id));
    }
    if (id.startsWith('HST1-451')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1451.forTopic(id));
    }
    if (id.startsWith('HST1-452')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1452.forTopic(id));
    }
    if (id.startsWith('HST1-453')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1453.forTopic(id));
    }
    if (id.startsWith('HST1-461')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1461.forTopic(id));
    }
    if (id.startsWith('HST1-471')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH1471.forTopic(id));
    }
    if (id.startsWith('HST2-111')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2111.forTopic(id));
    }
    if (id.startsWith('HST2-112')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2112.forTopic(id));
    }
    if (id.startsWith('HST2-121')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2121.forTopic(id));
    }
    if (id.startsWith('HST2-122')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2122.forTopic(id));
    }
    if (id.startsWith('HST2-131')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2131.forTopic(id));
    }
    if (id.startsWith('HST2-211')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2211.forTopic(id));
    }
    if (id.startsWith('HST2-212')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2212.forTopic(id));
    }
    if (id.startsWith('HST2-221')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2221.forTopic(id));
    }
    if (id.startsWith('HST2-222')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2222.forTopic(id));
    }
    if (id.startsWith('HST2-231')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2231.forTopic(id));
    }
    if (id.startsWith('HST2-311')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2311.forTopic(id));
    }
    if (id.startsWith('HST2-312')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2312.forTopic(id));
    }
    if (id.startsWith('HST2-313')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2313.forTopic(id));
    }
    if (id.startsWith('HST2-321')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2321.forTopic(id));
    }
    if (id.startsWith('HST2-322')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2322.forTopic(id));
    }
    if (id.startsWith('HST2-331')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2331.forTopic(id));
    }
    if (id.startsWith('HST2-332')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2332.forTopic(id));
    }
    if (id.startsWith('HST2-341')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2341.forTopic(id));
    }
    if (id.startsWith('HST2-411')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2411.forTopic(id));
    }
    if (id.startsWith('HST2-421')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2421.forTopic(id));
    }
    if (id.startsWith('HST2-431')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2431.forTopic(id));
    }
    if (id.startsWith('HST2-441')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2441.forTopic(id));
    }
    if (id.startsWith('HST2-442')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2442.forTopic(id));
    }
    if (id.startsWith('HST2-511')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2511.forTopic(id));
    }
    if (id.startsWith('HST2-512')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2512.forTopic(id));
    }
    if (id.startsWith('HST2-521')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2521.forTopic(id));
    }
    if (id.startsWith('HST2-522')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2522.forTopic(id));
    }
    if (id.startsWith('HST2-531')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2531.forTopic(id));
    }
    if (id.startsWith('HST2-611')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2611.forTopic(id));
    }
    if (id.startsWith('HST2-612')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2612.forTopic(id));
    }
    if (id.startsWith('HST2-614')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2614.forTopic(id));
    }
    if (id.startsWith('HST2-615')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2615.forTopic(id));
    }
    if (id.startsWith('HST2-616')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2616.forTopic(id));
    }
    if (id.startsWith('HST2-613')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2613.forTopic(id));
    }
    if (id.startsWith('HST2-621')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2621.forTopic(id));
    }
    if (id.startsWith('HST2-622')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2622.forTopic(id));
    }
    if (id.startsWith('HST2-631')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2631.forTopic(id));
    }
    if (id.startsWith('HST2-632')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2632.forTopic(id));
    }
    if (id.startsWith('HST2-633')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2633.forTopic(id));
    }
    if (id.startsWith('HST2-641')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2641.forTopic(id));
    }
    if (id.startsWith('HST2-642')) {
      return _HistoryQuizBalancer.pack(HistoryMemoryH2642.forTopic(id));
    }
    return null;
  }
}

class _HistoryQuizBalancer {
  _HistoryQuizBalancer._();

  static const _choiceMarks = ['①', '②', '③', '④', '⑤', '⑥'];
  // 앱 실행마다 새 순서를 만들되, 한 문항을 다시 그릴 때는 같은 순서를 유지한다.
  static final _sessionSeed = Random().nextInt(1 << 31);

  static List<SciencePredictItem> items(List<SciencePredictItem> source) => [
    for (final item in source) _item(item),
  ];

  /// 중등 한국사(HST2) 화면이 단원·암기를 열 때 쓴다. 이미 섞인 목록을 한 번 더 섞고,
  /// 정답 인덱스·틀린 이유·해설의 ①~④도 함께 옮긴다.
  static List<SciencePredictItem> reshuffled(List<SciencePredictItem> source) => [
    for (final item in source) _item(item, Random()),
  ];

  static ScienceMemoryPack? reshuffledPack(ScienceMemoryPack? source) {
    if (source == null) return null;
    return ScienceMemoryPack(
      formulas: source.formulas,
      examples: source.examples,
      mustRemember: source.mustRemember,
      quizzes: reshuffled(source.quizzes),
    );
  }

  static ScienceMemoryPack? pack(ScienceMemoryPack? source) {
    if (source == null) return null;
    return ScienceMemoryPack(
      formulas: source.formulas,
      examples: source.examples,
      mustRemember: source.mustRemember,
      quizzes: items(source.quizzes),
    );
  }

  /// 보기 순서는 앱 세션마다 한 번 섞는다. build마다 다시 섞으면
  /// 탭할 때마다 자리가 바뀌고 정답 인덱스가 어긋난다.
  static SciencePredictItem _item(SciencePredictItem item, [Random? random]) {
    if (item.choices.length < 2) return item;
    final order = List<int>.generate(item.choices.length, (index) => index)
      ..shuffle(random ?? Random(_sessionSeed ^ item.id.hashCode));
    final choices = [for (final index in order) item.choices[index]];
    final targetIndex = order.indexOf(item.correctIndex);
    return SciencePredictItem(
      id: item.id,
      question: item.question,
      choices: choices,
      correctIndex: targetIndex < 0 ? item.correctIndex : targetIndex,
      why: _remapChoiceMarks(item.why, order),
      whyPoints: item.whyPoints,
      imageAsset: item.imageAsset,
      sceneAsset: item.sceneAsset,
      tables: item.tables,
      wrongReasons: item.wrongReasons == null
          ? null
          : [
              for (final index in order) item.wrongReasons![index],
            ],
      keepChoiceOrder: item.keepChoiceOrder,
    );
  }

  /// 원본 해설의 ①~④ 표시는 보기 순서가 섞인 뒤의 위치를 가리켜야 한다.
  static String _remapChoiceMarks(String text, List<int> order) {
    var result = text;
    for (
      var original = 0;
      original < order.length && original < _choiceMarks.length;
      original++
    ) {
      result = result.replaceAll(
        _choiceMarks[original],
        '__HISTORY_CHOICE_${original}__',
      );
    }
    for (
      var original = 0;
      original < order.length && original < _choiceMarks.length;
      original++
    ) {
      final shuffled = order.indexOf(original);
      result = result.replaceAll(
        '__HISTORY_CHOICE_${original}__',
        _choiceMarks[shuffled],
      );
    }
    return result;
  }
}
