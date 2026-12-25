import 'package:anthos_app/config/assets.dart';
import 'package:anthos_app/ui/core/themes/anthos_colors.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The frame of the login pages: the logo, a title, and the content in a card.
class AuthBase extends StatelessWidget {
  const AuthBase({super.key, required this.title, required this.body});

  final String title;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      /* On the devices the account is optional: the user can go back to the music */
      appBar: context.canPop()
          ? AppBar(backgroundColor: Colors.transparent)
          : null,
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AnthosColors.magenta.withValues(alpha: 0.18),
              AnthosColors.midnight,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            Assets.logo,
                            width: 72,
                            height: 72,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 20),
                        body,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
