import 'package:flutter/material.dart';
import 'package:u3_tarea02_checador/models/modeloMateria.dart';
import 'package:u3_tarea02_checador/basedatos.dart';

class paginaMaterias extends StatefulWidget {
  const paginaMaterias({Key? key}) : super(key: key);

  @override
  State<paginaMaterias> createState() => _paginaMateriasState();
}

class _paginaMateriasState extends State<paginaMaterias> {
  late Future<List<Materia>> _listaMaterias;

  final _nMateriaController = TextEditingController();
  final _descripcionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _actualizarLista();
  }

  void _actualizarLista() {
    setState(() {
      _listaMaterias = DB.mostrarMaterias();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Materia>>(
        future: _listaMaterias,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay materias registradas.'));
          }

          final materias = snapshot.data!;
          return ListView.builder(
            itemCount: materias.length,
            itemBuilder: (context, index) {
              final materia = materias[index];
              return Card(
                margin: const EdgeInsets.all(8.0),
                child: ListTile(
                  title: Text(materia.nMateria ?? "Sin ID"),
                  subtitle: Text(materia.descripcion),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                          _mostrarFormulario(materia: materia);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          _eliminarMateria(materia.nMateria!);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _mostrarFormulario();
        },
        child: const Icon(Icons.add),
        backgroundColor: Colors.indigo,
      ),
    );
  }

  void _mostrarFormulario({Materia? materia}) {
    bool esEditar = materia != null;
    if (esEditar) {
      _nMateriaController.text = materia.nMateria!;
      _descripcionController.text = materia.descripcion;
    } else {
      _nMateriaController.clear();
      _descripcionController.clear();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 20,
            left: 20,
            right: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                esEditar ? 'Editar Materia' : 'Nueva Materia',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nMateriaController,
                readOnly: esEditar,
                decoration: const InputDecoration(
                  labelText: 'Nombre de la materia',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _descripcionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                child: Text(esEditar ? 'Actualizar' : 'Guardar'),
                onPressed: () {
                  _guardarMateria(esEditar: esEditar);
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  void _guardarMateria({required bool esEditar}) async {
    final materia = Materia(
      nMateria: _nMateriaController.text,
      descripcion: _descripcionController.text,
    );

    try {
      if (esEditar) {
        await DB.actualizarMateria(materia);
      } else {
        await DB.insertarMateria(materia);
      }

      Navigator.of(context).pop();
      _actualizarLista();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(esEditar ? 'Materia actualizada' : 'Materia guardada'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al guardar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _eliminarMateria(String nMateria) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Eliminación'),
        content: const Text(
          '¿Estás seguro de que deseas eliminar esta materia? Esto eliminará sus horarios y asistencias asociadas.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              try {
                await DB.eliminarMateria(nMateria);
                _actualizarLista();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Materia eliminada'),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error al eliminar: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
