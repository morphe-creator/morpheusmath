/// 개발자 계정 판별(기존 [AdminConfig] 그대로 재사용).
library;

import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

bool sailIsDeveloper(SharedPreferences prefs) => AdminConfig.isAdminFromPrefs(prefs);
