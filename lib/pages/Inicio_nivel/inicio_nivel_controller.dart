import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:prueba_seminario1/data/nivel.dart';
import 'package:prueba_seminario1/data/pregunta.dart';
import 'package:prueba_seminario1/data/respuesta.dart';
import 'package:prueba_seminario1/data/usuario.dart';
import 'package:prueba_seminario1/data/usuarioprogreso.dart';
import 'package:prueba_seminario1/servicios/servicioChat.dart';
import 'package:prueba_seminario1/servicios/servicioPreguntas.dart';
import 'package:prueba_seminario1/servicios/servicioUsuarioProgreso.dart';

class InicioNivelController extends GetxController {
  final UsuarioProgresoService usuarioProgresoservice = UsuarioProgresoService();
  final PreguntaService serviciopregunta = PreguntaService();
  final ChatService servicioChat = ChatService();

  // Lista reactiva para almacenar los mensajes del Chatbot
  final _messages = <String>[].obs;

  // ⬅️ CAMBIO: expón RxList o devuelve una copia List para evitar conflictos de tipos
  // Opción A (reactiva con GetX fuera del controller):
  RxList<String> get messages => _messages;
  // Opción B (si quieres lista inmutable fuera):
  // List<String> get messages => _messages.toList();

  // Función para manejar el botón de repasar y enviar preguntas al chatbot
Future<void> irChatbot(BuildContext context, Nivel nivelData) async {
  final r = await serviciopregunta.findAllCuestionarioporNivel(nivelData.id);
  if (r?.status != 200 || r!.body == null) {
    debugPrint('❌ Error al obtener cuestionario para nivel ${nivelData.id}');
    return;
  }

  final List<Pregunta> preguntasModelo = (r.body['preguntas'] as List<Pregunta>);
  final List<String> preguntas = preguntasModelo
      .map((p) => (p.pregunta ?? '').trim())
      .where((s) => s.isNotEmpty)
      .toList();

  // 👉 Navega de inmediato y pásale las preguntas; NO llames al servicio aquí
  Navigator.pushNamed(
    context,
    '/chatbot',
    arguments: {'preguntas': preguntas},
  );
}

  // Navegar a la pantalla principal
  void irPrincipal(BuildContext context) {
    Navigator.pushNamed(context, '/Home');
  }

  // Función para manejar el nivel y las preguntas
  Future<void> irNivel(BuildContext context, Nivel nivelData, Usuario? user) async {
    final cuestionarioResponse =
        await serviciopregunta.findAllCuestionarioporNivel(nivelData.id);

    if (cuestionarioResponse?.status != 200 || cuestionarioResponse!.body == null) {
      debugPrint('❌ Error al obtener cuestionario para nivel ${nivelData.id}');
      return;
    }

    // (Opcional pero recomendado) Casteos explícitos para evitar futuros type errors
    final List<Pregunta> preguntas =
        (cuestionarioResponse.body['preguntas'] as List<Pregunta>);
    final List<Respuesta> respuestas =
        (cuestionarioResponse.body['respuestas'] as List<Respuesta>);

    final List<Map<String, dynamic>> preguntasConRespuestas = preguntas.map((pregunta) {
      final respuestasDeEsta = respuestas.where((r) => r.idPregunta == pregunta.id).toList();
      return {
        'pregunta': pregunta,
        'respuestas': respuestasDeEsta,
      };
    }).toList();

    final progresoResponse = await usuarioProgresoservice
        .findProgresoPorUsuarioYNivel(user!.id, nivelData.id);

    late UsuarioProgreso progreso;

    if (progresoResponse?.status == 200 && progresoResponse!.body != null) {
      progreso = progresoResponse.body;
    } else {
      debugPrint('Progreso no encontrado, creando uno...');
      final crearResponse =
          await usuarioProgresoservice.crearProgreso(user.id, nivelData.id);
      progreso = crearResponse!.body;
    }

    // Navegar con los datos completos
    Navigator.pushNamed(
      context,
      '/quiz',
      arguments: {
        "preguntas": preguntasConRespuestas,
        "progreso": progreso,
        "usuario": user,
        "nivel": nivelData,
      },
    );
  }
}
