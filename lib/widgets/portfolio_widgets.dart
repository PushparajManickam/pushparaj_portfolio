import 'package:flutter/material.dart';
import 'package:url_launcher/link.dart';

class ExternalLink extends StatelessWidget {
  const ExternalLink(this.label, this.url, {super.key, this.outlined = false});
  final String label;
  final String url;
  final bool outlined;

  @override
  Widget build(BuildContext context) => Link(
        uri: Uri.base.resolve(url),
        target: LinkTarget.blank,
        builder: (context, followLink) => outlined
            ? OutlinedButton.icon(
                onPressed: followLink,
                icon: const Icon(Icons.north_east, size: 16),
                label: Text(label),
              )
            : TextButton.icon(
                onPressed: followLink,
                icon: const Icon(Icons.north_east, size: 16),
                label: Text(label),
              ),
      );
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(this.number, this.title, {super.key});
  final String number;
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 28),
        child: Semantics(
          header: true,
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            children: [
              Text(number,
                  style:
                      TextStyle(color: Theme.of(context).colorScheme.primary)),
              Text(title,
                  style: const TextStyle(
                      fontSize: 30, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      );
}

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(26),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
          border:
              Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        ),
        child: child,
      );
}
