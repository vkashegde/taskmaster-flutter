import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';

import 'constants/colors.dart';
import 'constants/strings.dart';
import 'cubit/task_cubit.dart';
import 'ui/task_home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storageDirectory = kIsWeb
      ? HydratedStorageDirectory.web
      : HydratedStorageDirectory((await getTemporaryDirectory()).path);

  HydratedBloc.storage = await HydratedStorage.build(storageDirectory: storageDirectory);

  runApp(const TaskMasterApp());
}

class TaskMasterApp extends StatelessWidget {
  const TaskMasterApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseDark = ThemeData.dark();

    final colorScheme = baseDark.colorScheme.copyWith(
      primary: kNeonCyan,
      secondary: kNeonMagenta,
      surface: kBackgroundSurface,
      onPrimary: Colors.black,
      onSecondary: Colors.black,
    );

    final theme = baseDark.copyWith(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.transparent,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: kNeonGreen,
        foregroundColor: Colors.black,
      ),
      cardColor: kCardSurface,
      textTheme: baseDark.textTheme.apply(bodyColor: Colors.white, displayColor: Colors.white),
    );

    return BlocProvider(
      create: (_) => TaskCubit(),
      child: MaterialApp(
        title: kAppTitle,
        debugShowCheckedModeBanner: false,
        theme: theme,
        home: LayoutBuilder(
          builder: (context, constraints) {
            final isWebNarrowed = kIsWeb && constraints.maxWidth > 500;
            final content = const TaskHomePage();
            if (!isWebNarrowed) return content;
            return Center(child: SizedBox(width: 500, child: content));
          },
        ),
      ),
    );
  }
}
