import 'package:flutter/material.dart';

import '../../../shared/widgets/app_shell.dart';

class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppShell(
      currentIndex: 3,
      child: Scaffold(
        appBar: _PerfilAppBar(),
        body: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(radius: 32, child: Icon(Icons.person_outline)),
              SizedBox(height: 16),
              Text(
                'Perfil do responsável',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              ),
              SizedBox(height: 8),
              Text(
                'Os dados do responsável são enviados junto com a inscrição.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PerfilAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _PerfilAppBar();

  @override
  Widget build(BuildContext context) {
    return AppBar(title: const Text('Perfil'));
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
