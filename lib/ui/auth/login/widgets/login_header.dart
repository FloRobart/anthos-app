import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// What the account brings, and the answers to the questions about the login.
class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Text(
          'Anthos joue vos musiques au hasard, en suivant la fréquence que vous donnez à chacune.',
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 8),
        Text(
          kIsWeb
              ? 'Connectez-vous pour écouter les musiques envoyées depuis vos appareils.'
              : 'Le compte est facultatif : il synchronise vos musiques, playlists et fréquences '
                    'entre vos appareils, et les rend écoutables sur le web.',
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 24),
        _HelpQuestion(
          question: 'Comment créer un compte ?',
          answer:
              'Il n\'y a aucune différence entre la connexion et l\'inscription.\n\n'
              'Entrez votre adresse email : si un compte FlorAccess existe déjà avec cette '
              'adresse, vous vous connectez ; sinon, il est créé.\n\n'
              'Le même compte FlorAccess sert pour toutes les applications Florobart.',
        ),
        _HelpQuestion(
          question: 'Pourquoi il n\'y a pas de mot de passe ?',
          answer:
              'Vous recevez par email un code à usage unique, à saisir pour vérifier votre '
              'identité.\n\n'
              'Cette méthode est plus simple et plus sûre : elle élimine les risques des mots de '
              'passe faibles, réutilisés, volés ou oubliés.',
        ),
        _HelpQuestion(
          question: 'Que deviennent mes musiques ?',
          answer:
              'Vos fichiers sont envoyés sur le serveur Anthos, rattachés à votre compte, pour être '
              'lus sur vos autres appareils et sur le web. Ils ne sont ni partagés, ni utilisés à '
              'd\'autres fins.\n\n'
              'Vous pouvez tout supprimer du serveur depuis les réglages.',
        ),
      ],
    );
  }
}

/// A question, with a help button that shows its answer in a dialog.
class _HelpQuestion extends StatelessWidget {
  const _HelpQuestion({required this.question, required this.answer});

  final String question;
  final String answer;

  void _showAnswer(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(question),
        content: Text(answer),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(child: Text(question)),
        IconButton(
          onPressed: () => _showAnswer(context),
          tooltip: 'Afficher la réponse',
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.help_outline_rounded, size: 20),
        ),
      ],
    );
  }
}
