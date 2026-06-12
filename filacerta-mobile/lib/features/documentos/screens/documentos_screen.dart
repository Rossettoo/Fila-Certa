import 'package:flutter/material.dart';

import '../../../shared/widgets/app_shell.dart';

class DocumentosScreen extends StatelessWidget {
  const DocumentosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppShell(
      currentIndex: 2,
      child: Scaffold(
        appBar: _DocsAppBar(),
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Abra uma inscrição para ver e enviar documentos pendentes.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}

class _DocsAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _DocsAppBar();

  @override
  Widget build(BuildContext context) {
    return AppBar(title: const Text('Documentos'));
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
