import 'package:flutter/material.dart';

import '../../features/documentos/screens/documentos_screen.dart';
import '../../features/inscricoes/screens/home_screen.dart';
import '../../features/inscricoes/screens/inscricoes_screen.dart';
import '../../features/notificacoes/screens/perfil_screen.dart';

class AppShell extends StatelessWidget {
  const AppShell({required this.currentIndex, required this.child, super.key});

  final int currentIndex;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (index) {
          if (index == currentIndex) {
            return;
          }
          final Widget screen = switch (index) {
            0 => const HomeScreen(),
            1 => const InscricoesScreen(),
            2 => const DocumentosScreen(),
            _ => const PerfilScreen(),
          };
          Navigator.of(
            context,
          ).pushReplacement(MaterialPageRoute<void>(builder: (_) => screen));
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'Inscrições',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_outlined),
            selectedIcon: Icon(Icons.folder),
            label: 'Docs',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
