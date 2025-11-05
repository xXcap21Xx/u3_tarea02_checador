import 'package:flutter/material.dart';
import 'package:u3_tarea02_checador/basedatos.dart';
import 'package:u3_tarea02_checador/models/modeloAsistencia.dart';

class paginaAsistencia extends StatefulWidget {
  const paginaAsistencia({Key? key}) : super(key: key);

  @override
  State<paginaAsistencia> createState() => _paginaAsistenciaState();
}

class _paginaAsistenciaState extends State<paginaAsistencia> {
  late Future<List<Map<String, dynamic>>> _horariosHoy;

  @override
  void initState() {
    super.initState();
    _actualizarHorarios();
  }

  void _actualizarHorarios() {
    setState(() {
      _horariosHoy = DB.getHorariosCompletosParaHoy();
    });
  }

  String _getFechaHoy() {
    return DateTime.now().toIso8601String().substring(0, 10);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          _actualizarHorarios();
        },
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _horariosHoy,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Text('Error al cargar horarios: ${snapshot.error}'),
              );
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(
                child: Text(
                  'No hay horarios registrados para hoy.\nDesliza hacia abajo para refrescar.',
                  textAlign: TextAlign.center,
                ),
              );
            }

            final horarios = snapshot.data!;

            return ListView.builder(
              itemCount: horarios.length,
              itemBuilder: (context, index) {
                final item = horarios[index];
                final int nHorario = item['nHorario'];
                final int? idAsistencia = item['idAsistencia'];
                final int? asistenciaStatus = item['asistencia'];

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  elevation: 3,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    isThreeLine: true,
                    title: Text(
                      item['materiaDescripcion'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Text(
                      "Prof: ${item['profesorNombre']}\n"
                      "${item['hora']} - Edif: ${item['edificio']}, Salón: ${item['salon']}",
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                    trailing: _buildTrailingWidget(
                      asistenciaStatus,
                      nHorario,
                      idAsistencia,
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildTrailingWidget(
    int? asistenciaStatus,
    int nHorario,
    int? idAsistencia,
  ) {
    if (asistenciaStatus == null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.check_circle, color: Colors.green, size: 30),
            onPressed: () {
              _registrarAsistencia(nHorario, true);
            },
          ),
          IconButton(
            icon: const Icon(Icons.cancel, color: Colors.red, size: 30),
            onPressed: () {
              _registrarAsistencia(nHorario, false);
            },
          ),
        ],
      );
    } else {
      bool asistio = asistenciaStatus == 1;
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            asistio ? Icons.check_circle_outline : Icons.cancel_outlined,
            color: asistio ? Colors.green : Colors.red,
            size: 15,
          ),
          Text(
            asistio ? "Asistió" : "Faltó",
            style: TextStyle(color: asistio ? Colors.green : Colors.red),
          ),
          SizedBox(
            height: 20,
            child: TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              child: const Text('Deshacer', style: TextStyle(fontSize: 12)),
              onPressed: () {
                _deshacerAsistencia(idAsistencia!);
              },
            ),
          ),
        ],
      );
    }
  }

  void _registrarAsistencia(int nHorario, bool asistio) async {
    try {
      final asistencia = Asistencia(
        nHorario: nHorario,
        fecha: _getFechaHoy(),
        asistencia: asistio,
      );
      await DB.insertarAsistencia(asistencia);

      _actualizarHorarios();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(asistio ? 'Asistencia registrada' : 'Falta registrada'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al registrar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _deshacerAsistencia(int idAsistencia) async {
    try {
      await DB.eliminarAsistencia(idAsistencia);

      _actualizarHorarios();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registro de asistencia deshecho'),
          backgroundColor: Colors.orange,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al deshacer: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
