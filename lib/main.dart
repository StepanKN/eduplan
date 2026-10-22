import 'data/assignment_repository.dart';

import 'package:provider/provider.dart';

import 'assignment_state.dart';
import 'auth_session.dart';

import 'package:material_ui/material_ui.dart';

import 'router.dart';

void main() => runApp(const EduPlan());

class EduPlan extends StatelessWidget {
  const EduPlan({super.key});

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider(create: (_) => AuthSession()),
      ChangeNotifierProvider(
        create: (_) => AssignmentState(MockAssignmentRepository()),
      ),
    ],
    child: MaterialApp.router(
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
    ),
  );
}
