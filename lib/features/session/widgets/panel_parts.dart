import 'package:material_ui/material_ui.dart';

/// Small caption above each entry: its kind and its lesson, plus a notice
/// while no Luganda speaker has confirmed the card.
class PanelHeader extends StatelessWidget {
  const new({
    required this.kind,
    required this.lesson,
    required this.validated,
    super.key,
  });

  final String kind;
  final String lesson;
  final bool validated;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 12),
      child: Wrap(
        spacing: 12,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            '$kind · $lesson',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          if (!validated)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.help_outline,
                  size: 16,
                  color: theme.colorScheme.tertiary,
                  semanticLabel: 'À valider',
                ),
                const SizedBox(width: 4),
                Text(
                  'À valider avec un locuteur',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.tertiary,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Right or wrong, shown with an icon, a word and a colour (never colour
/// alone).
class VerdictLine extends StatelessWidget {
  const new({required this.isCorrect, required this.text, super.key});

  final bool isCorrect;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = isCorrect ? colors.primary : colors.error;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          isCorrect ? Icons.check_circle : Icons.cancel,
          color: color,
          semanticLabel: isCorrect ? 'Juste' : 'Faux',
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: TextStyle(color: color)),
        ),
      ],
    );
  }
}

/// Text block on a tinted card: explanations, solutions, diagnoses.
class NoteCard extends StatelessWidget {
  const new({required this.title, required this.lines, super.key});

  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsetsDirectional.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          for (final line in lines)
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 6),
              child: Text(line),
            ),
        ],
      ),
    ),
  );
}

class ContinueButton extends StatelessWidget {
  const new({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(top: 16),
    child: FilledButton(onPressed: onPressed, child: const Text('Continuer')),
  );
}
