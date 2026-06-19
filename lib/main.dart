import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'core/deep_links/deep_link_handler.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/pages/welcome_page.dart';
import 'injection_container.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');

  await configureDependencies();

  final authBloc = getIt<AuthBloc>();

  // Listen for deep links
  final deepLinkService = DeepLinkService();

  final initialLink = await deepLinkService.getInitialLink();
  if (initialLink != null) {
    _handleDeepLink(initialLink, authBloc);
  }

  deepLinkService.linkStream.listen((link) {
    _handleDeepLink(link, authBloc);
  });

  runApp(const MyApp());
}

void _handleDeepLink(DeepLinkResult link, AuthBloc authBloc) {
  switch (link.type) {
    case DeepLinkType.emailVerified:
      authBloc.add(const EmailVerified());
      break;
    case DeepLinkType.passwordResetSuccess:
      authBloc.add(
        PasswordResetSuccess(
          accessToken: link.accessToken,
          refreshToken: link.refreshToken,
        ),
      );
      break;
    case DeepLinkType.unknown:
      break;
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthBloc>()..add(const AuthCheckRequested()),
      child: MaterialApp(
        title: 'Login Pro',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is AuthLoading || state is AuthInitial) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            } else if (state is AuthAuthenticated) {
              return WelcomePage(user: state.user);
            } else {
              return const LoginPage();
            }
          },
        ),
      ),
    );
  }
}
