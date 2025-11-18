import 'package:calling_app/screens/authScreen/signin_tab.dart';
import 'package:calling_app/screens/authScreen/signup_tab.dart';
import 'package:flutter/material.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      if (!tabController.indexIsChanging) setState(() {});
    });
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // current active tab
    final bool isLoginTab = tabController.index == 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Welcome'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Welcome to calling app',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),

            /// Centered Card-Like Container
            Center(
              child: Container(
                // constraints: const BoxConstraints(maxWidth: 400),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                  boxShadow: kElevationToShadow[1],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    /// Tabs
                    TabBar(
                      controller: tabController,
                      tabs: const [
                        Tab(text: 'Login'),
                        Tab(text: 'Sign Up'),
                      ],
                      labelColor: theme.colorScheme.primary,
                      unselectedLabelColor: theme.textTheme.bodyMedium?.color,
                      indicatorColor: theme.colorScheme.primary,
                    ),
                    const Divider(height: 1),

                    /// Only build the visible tab — true dynamic height
                    AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: isLoginTab
                            ? const SigninTab()
                            : const SignupTab(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
