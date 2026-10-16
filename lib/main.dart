import 'package:material_ui/material_ui.dart';

import 'router.dart';

void main() => runApp(const EduPlan());

class EduPlan extends StatelessWidget {
  const EduPlan({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'EduPlan',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFE2B767),
        brightness: Brightness.dark,
      ),
    ),
    routerConfig: router,
  );
}
