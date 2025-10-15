// lib/pages/chatbot/chatbot_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:prueba_seminario1/global/sesioncontroller.dart';
import 'package:prueba_seminario1/pages/chatbot/chatbot_controller.dart';

class ChatBotPage extends StatefulWidget {
  ChatBotPage({super.key});

  @override
  State<ChatBotPage> createState() => _ChatBotPageState();
}

class _ChatBotPageState extends State<ChatBotPage> {
  final SesionController sesion = Get.find<SesionController>();
  final TextEditingController _controller = TextEditingController();
  final ChatbotController controllerchat = Get.put(ChatbotController());

  final ScrollController _scroll = ScrollController();
  bool _bootstrapped = false;

  @override
  void initState() {
    super.initState();
    sesion.actualizardatos();

    // Auto-scroll cuando cambien los mensajes
    ever<List<String>>(controllerchat.messages, (_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_bootstrapped) return;
    _bootstrapped = true;

    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final List<String> preguntas = (args?['preguntas'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .where((s) => s.trim().isNotEmpty)
            .toList() ??
        [];

    controllerchat.cargarResumenInicial(preguntas);
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    // ⛔ Si no hay monedas, no envíes
    final monedas = sesion.getUsuario?.monedas ?? 0;
    if (monedas <= 0) {
      Get.snackbar(
        'Sin monedas',
        'No tienes monedas suficientes para enviar mensajes.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    _controller.clear();

    final user = sesion.getUsuario;     // usuario en sesión
    final usuarioId = user?.id;         // su ID

    controllerchat.enviarMensaje(text, usuarioId: usuarioId);
  }

  @override
  void dispose() {
    controllerchat.reset();
    Get.delete<ChatbotController>();
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF35C441),
        automaticallyImplyLeading: true,
        title: Obx(() {
          final user = sesion.getUsuario;
          if (user == null) return const Text("Cargando...");
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  ClipOval(
                    child: Image.asset("assets/toronivel.png", width: 40, height: 40, fit: BoxFit.cover),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    "Nivel ${user.nivelExperiencia}",
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Row(
                children: [
                  Image.asset("assets/moneda.png", width: 30, height: 30),
                  const SizedBox(width: 5),
                  Text(
                    user.monedas.toString(),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          );
        }),
      ),
      body: Stack(
        children: [
          Center(
            child: Opacity(
              opacity: 1,
              child: Image.asset('assets/roboticon.png', width: 200, height: 200, fit: BoxFit.cover),
            ),
          ),
          Column(
            children: [
              // ===== Lista de mensajes (orden cronológico, lo nuevo al final) =====
              Expanded(
                child: Obx(() {
                  final msgs = controllerchat.messages;
                  return ListView.builder(
                    controller: _scroll,
                    itemCount: msgs.length,
                    itemBuilder: (context, index) {
                      final isBot = index % 2 == 0; // si el primero es el bot (resumen)
                      return Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Align(
                          alignment: isBot ? Alignment.centerLeft : Alignment.centerRight,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                            decoration: BoxDecoration(
                              color: isBot ? const Color.fromARGB(255, 154, 211, 159) : Colors.grey[200],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              msgs[index],
                              style: const TextStyle(
                                fontFamily: 'Roboto',
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),

              // ===== Caja de texto y botón enviar (bloquea si no hay monedas) =====
              Obx(() {
                final monedas = sesion.getUsuario?.monedas ?? 0;
                final canSend = monedas > 0;

                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          style: const TextStyle(
                            fontFamily: 'Roboto',
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          decoration: InputDecoration(
                            hintText: canSend ? 'Escribe un mensaje' : 'Sin monedas…',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(5)),
                          ),
                          onSubmitted: (_) {
                            if (canSend) _sendMessage();
                          },
                          enabled: true, // puedes permitir escribir aunque no haya monedas
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: Image.asset('assets/send.png', width: 30, height: 30),
                        onPressed: canSend ? _sendMessage : null,
                        tooltip: canSend ? 'Enviar' : 'Sin monedas',
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 8),
            ],
          ),
        ],
      ),
    );
  }
}
