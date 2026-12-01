import 'package:flutter/material.dart';

import 'lista_recurso.dart';

class Inicio extends StatelessWidget {
  const Inicio({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Taller de motocicletas'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(icon: Icon(Icons.people_outline), text: 'Clientes'),
              Tab(icon: Icon(Icons.two_wheeler), text: 'Motos'),
              Tab(icon: Icon(Icons.assignment_outlined), text: 'Órdenes'),
              Tab(icon: Icon(Icons.build_outlined), text: 'Servicios'),
              Tab(icon: Icon(Icons.inventory_2_outlined), text: 'Repuestos'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            ListaRecurso(recurso: 'clientes'),
            ListaRecurso(recurso: 'motocicletas'),
            ListaRecurso(recurso: 'ordenes'),
            ListaRecurso(recurso: 'servicios'),
            ListaRecurso(recurso: 'repuestos'),
          ],
        ),
      ),
    );
  }
}
