#!/usr/bin/env bash
set -euo pipefail

FORCE=0
if [[ "${1:-}" == "--force" ]]; then
  FORCE=1
fi

if [[ ! -f "pubspec.yaml" ]]; then
  echo "❌ Spusť skript v rootu Flutter projektu (tam, kde je pubspec.yaml)."
  exit 1
fi

PACKAGE_NAME="$(awk -F: '
  $1 ~ /^[[:space:]]*name[[:space:]]*$/ {
    gsub(/^[[:space:]]+/, "", $2);
    gsub(/[[:space:]]+$/, "", $2);
    print $2; exit
  }' pubspec.yaml)"

if [[ -z "${PACKAGE_NAME}" ]]; then
  echo "❌ Nepodařilo se načíst name: z pubspec.yaml"
  exit 1
fi

write_file () {
  local path="$1"
  local content="$2"

  mkdir -p "$(dirname "$path")"

  if [[ -f "$path" && "$FORCE" -ne 1 ]]; then
    echo "↪️  Přeskakuji (už existuje): $path  (použij --force pro přepsání)"
    return 0
  fi

  # nahraď placeholder za skutečný název balíčku
  content="${content//__PACKAGE__/$PACKAGE_NAME}"

  # command substitution ořezává trailing newline, tak ji na konec vždy přidáme
  printf "%s\n" "$content" > "$path"
  echo "✅ Vytvořeno: $path"
}

# Složky
mkdir -p \
  lib/app \
  lib/core/constants \
  lib/core/theme \
  lib/core/utils \
  lib/core/widgets \
  lib/features/home/presentation/widgets \
  lib/features/home/data \
  lib/features/home/domain

# Obsahy souborů (placeholder __PACKAGE__)
MAIN_DART=$(cat <<'EOF'
import 'package:flutter/material.dart';
import 'package:__PACKAGE__/app/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}
EOF
)

APP_DART=$(cat <<'EOF'
import 'package:flutter/material.dart';
import 'package:__PACKAGE__/core/theme/app_theme.dart';
import 'package:__PACKAGE__/app/router.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
EOF
)

ROUTER_DART=$(cat <<'EOF'
import 'package:flutter/material.dart';
import 'package:__PACKAGE__/features/home/presentation/home_page.dart';

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
      default:
        return MaterialPageRoute(builder: (_) => const HomePage());
    }
  }
}
EOF
)

DI_DART=$(cat <<'EOF'
/// Dependency injection (DI) entrypoint.
/// Zatím prázdné – sem si později dáš např. get_it registraci apod.
class DI {
  static void configure() {
    // TODO: register dependencies
  }
}
EOF
)

ENV_DART=$(cat <<'EOF'
class Env {
  static const String appName = 'My App';
}
EOF
)

SPACING_DART=$(cat <<'EOF'
class Spacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}
EOF
)

APP_THEME_DART=$(cat <<'EOF'
import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
    );
  }
}
EOF
)

COLORS_DART=$(cat <<'EOF'
import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Colors.blue;
}
EOF
)

TEXT_STYLES_DART=$(cat <<'EOF'
import 'package:flutter/material.dart';

class AppTextStyles {
  static const TextStyle headline = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
  );
}
EOF
)

LOGGER_DART=$(cat <<'EOF'
import 'package:flutter/foundation.dart';

class AppLogger {
  static void d(String message) {
    if (kDebugMode) debugPrint('[D] $message');
  }

  static void e(String message, [Object? error, StackTrace? st]) {
    debugPrint('[E] $message');
    if (error != null) debugPrint('    $error');
    if (st != null) debugPrint('    $st');
  }
}
EOF
)

EXTENSIONS_DART=$(cat <<'EOF'
import 'package:flutter/widgets.dart';

extension ContextX on BuildContext {
  Size get screenSize => MediaQuery.sizeOf(this);
}
EOF
)

APP_SCAFFOLD_DART=$(cat <<'EOF'
import 'package:flutter/material.dart';

class AppScaffold extends StatelessWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;

  const AppScaffold({
    super.key,
    required this.body,
    this.appBar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      body: SafeArea(child: body),
    );
  }
}
EOF
)

HOME_PAGE_DART=$(cat <<'EOF'
import 'package:flutter/material.dart';
import 'package:__PACKAGE__/features/home/presentation/widgets/home_header.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: HomeHeader(),
      ),
    );
  }
}
EOF
)

HOME_HEADER_DART=$(cat <<'EOF'
import 'package:flutter/material.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text('Home');
  }
}
EOF
)

HOME_REPO_DART=$(cat <<'EOF'
class HomeRepository {
  Future<String> loadGreeting() async {
    // TODO: Implement (API/local storage/whatever)
    return 'Hello';
  }
}
EOF
)

HOME_MODEL_DART=$(cat <<'EOF'
class HomeModel {
  final String title;

  const HomeModel({required this.title});
}
EOF
)

EDITORCONFIG=$(cat <<'EOF'
root = true

[*]
charset = utf-8
end_of_line = lf
insert_final_newline = true
indent_style = space
indent_size = 2

[*.md]
trim_trailing_whitespace = false
EOF
)

ANALYSIS_OPTIONS=$(cat <<'EOF'
include: package:flutter_lints/flutter.yaml

linter:
  rules:
    always_use_package_imports: true
    prefer_const_constructors: true
    prefer_const_literals_to_create_immutables: true
    avoid_print: true
EOF
)

# Zápisy souborů
write_file "lib/main.dart" "$MAIN_DART"
write_file "lib/app/app.dart" "$APP_DART"
write_file "lib/app/router.dart" "$ROUTER_DART"
write_file "lib/app/di.dart" "$DI_DART"

write_file "lib/core/constants/env.dart" "$ENV_DART"
write_file "lib/core/constants/spacing.dart" "$SPACING_DART"

write_file "lib/core/theme/app_theme.dart" "$APP_THEME_DART"
write_file "lib/core/theme/colors.dart" "$COLORS_DART"
write_file "lib/core/theme/text_styles.dart" "$TEXT_STYLES_DART"

write_file "lib/core/utils/logger.dart" "$LOGGER_DART"
write_file "lib/core/utils/extensions.dart" "$EXTENSIONS_DART"

write_file "lib/core/widgets/app_scaffold.dart" "$APP_SCAFFOLD_DART"

write_file "lib/features/home/presentation/home_page.dart" "$HOME_PAGE_DART"
write_file "lib/features/home/presentation/widgets/home_header.dart" "$HOME_HEADER_DART"
write_file "lib/features/home/data/home_repository.dart" "$HOME_REPO_DART"
write_file "lib/features/home/domain/home_model.dart" "$HOME_MODEL_DART"

write_file ".editorconfig" "$EDITORCONFIG"
write_file "analysis_options.yaml" "$ANALYSIS_OPTIONS"

echo
echo "🎉 Hotovo. Package name: $PACKAGE_NAME"
echo "Doporučeno:"
echo "  flutter format ."
echo "  flutter analyze"
echo "  flutter run"
