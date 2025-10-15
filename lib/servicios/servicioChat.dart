import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:prueba_seminario1/data/http_error.dart';
import '../configs/back.dart';

class ChatService {
  Future<String> enviarPreguntasAlChatbot(List<String> preguntas) async {
    final url = Uri.parse('$BASE_URL/api/chatbot/');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'preguntas': preguntas, // sin threadId
        }),
      );

      final hasBody = response.body.isNotEmpty;
      final responseData = hasBody ? json.decode(response.body) : null;

      if (response.statusCode == 200) {
        final reply = (responseData?['reply'] as String?) ?? '';
        return reply;
      } else {
        HttpError error;
        if (responseData is Map<String, dynamic>) {
          error = HttpError.fromJson(responseData);
        } else {
          error = HttpError(
            message: 'Error HTTP ${response.statusCode}',
            detail: 'El servidor no envió un JSON de error.',
          );
        }
        final msg = (error.message?.isNotEmpty == true)
            ? error.message!
            : 'Error al comunicarse con el backend';
        throw Exception(msg);
      }
    } catch (e) {
      print('❌ Error en enviarPreguntasAlChatbot: $e');
      throw Exception('Error al comunicarse con el servicio: $e');
    }
  }

  /// NUEVO: Enviar un mensaje libre (desde el TextField de la ChatBotPage)// lib/servicios/servicioChat.dart
Future<Map<String, dynamic>> enviarMensajeAlChatbot(String mensaje, {int? usuarioId}) async {
  final url = Uri.parse('$BASE_URL/api/chatbot/enviar');

  final response = await http.post(
    url,
    headers: {'Content-Type': 'application/json'},
    body: json.encode({
      'message': mensaje,
      if (usuarioId != null) 'usuarioId': usuarioId,
    }),
  );

  final hasBody = response.body.isNotEmpty;
  final data = hasBody ? json.decode(response.body) : null;

  if (response.statusCode == 200) {
    return {
      'reply': (data?['reply'] as String?) ?? '',
      'monedas': data?['monedas'] as int?, // 👈 saldo actualizado que manda tu backend
    };
  } else {
    // Manejo de error igual a tu plantilla
    HttpError error;
    if (data is Map<String, dynamic>) {
      error = HttpError.fromJson(data);
    } else {
      error = HttpError(
        message: 'Error HTTP ${response.statusCode}',
        detail: 'Sin JSON de error.',
      );
    }
    throw Exception(error.message ?? 'Error');
  }
}


}
