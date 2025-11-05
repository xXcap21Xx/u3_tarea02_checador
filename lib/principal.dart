import 'package:flutter/material.dart';
import 'package:u3_tarea02_checador/pages/paginaAsistencia.dart';
import 'package:u3_tarea02_checador/pages/paginaHorario.dart';
import 'package:u3_tarea02_checador/pages/paginaMateria.dart';
import 'package:u3_tarea02_checador/pages/paginaProfesores.dart';

class App02Tarea extends StatefulWidget {
  const App02Tarea({super.key});

  @override
  State<App02Tarea> createState() => _App02TareaState();
}

class _App02TareaState extends State<App02Tarea> {
  int _paginaActual = 0;

  final List<Widget> _paginas = [
    paginaAsistencia(),
    paginaProfesores(),
    paginaHorarios(),
    paginaMaterias(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Checador de Asistencia"),
        backgroundColor: Colors.indigo,
        centerTitle: true,
      ),
      body: _paginas[_paginaActual],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _paginaActual,
        onTap: (index) {
          setState(() {
            _paginaActual = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.check_circle_outline),
            label: 'Asistencia',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_search),
            label: 'Profesores',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.schedule),
            label: 'Horarios',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.book_outlined),
            label: 'Materias',
          ),
        ],
      ),
    );
  }
}
