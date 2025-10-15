// lib/pages/chatbot/chatbot_controller.dart
import 'package:get/get.dart';
import 'package:prueba_seminario1/global/sesioncontroller.dart';
import 'package:prueba_seminario1/servicios/servicioChat.dart';

class ChatbotController extends GetxController {
  final ChatService _chatService = ChatService();

  /// Mensajes del chat en orden cronológico (el último es el más nuevo).
  final RxList<String> messages = <String>[].obs;

  /// Carga el resumen inicial a partir de las preguntas (como mensaje del bot)
  Future<void> cargarResumenInicial(List<String> preguntas) async {
    // 1) placeholder del bot (antiguo, quedará más arriba cuando lleguen nuevos)
    messages.add('🤖 Analizando tus preguntas...');

    try {
      final reply = await _chatService.enviarPreguntasAlChatbot(preguntas);
      // 2) reemplaza el placeholder (último) por el resumen real
      messages.removeLast();
      messages.add(reply);
    } catch (e) {
      messages.removeLast();
      messages.add('❌ No pude obtener el resumen. Intenta de nuevo.');
    }
  }

  /// Envía un mensaje libre y agrega la respuesta del bot debajo
 // lib/pages/chatbot/chatbot_controller.dart
Future<void> enviarMensaje(String texto, {int? usuarioId}) async {
  final msg = texto.trim();
  if (msg.isEmpty) return;

  messages.add(msg);
  messages.add('🤖 Escribiendo...');

  try {
    final result = await _chatService.enviarMensajeAlChatbot(msg, usuarioId: usuarioId);
    final reply = (result['reply'] as String?) ?? '';
    final nuevasMonedas = result['monedas'] as int?;

    messages.removeLast();
    messages.add(reply);

    // 👇 refleja el saldo real que ya descontó el backend
    if (nuevasMonedas != null) {
      final sesion = Get.find<SesionController>();
      sesion.setMonedas(nuevasMonedas);
    }
  } catch (e) {
    messages.removeLast();
    messages.add('❌ No pude responder. Intenta nuevamente.');
  }
}

  void reset() => messages.clear();

  @override
  void onClose() {
    reset();
    super.onClose();
  }
}
