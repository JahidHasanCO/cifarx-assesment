import 'package:cifarx_assesment/core/di/injection.dart' as di show sl;
import 'package:cifarx_assesment/core/theme/app_theme.dart';
import 'package:cifarx_assesment/features/products/presentation/bloc/products_bloc.dart';
import 'package:cifarx_assesment/features/products/presentation/pages/products_page.dart';
import 'package:cifarx_assesment/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: appTheme(),
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider(
        create: (context) => di.sl<ProductsBloc>(),
        child: const ProductsPage(),
      ),
    );
  }
}
