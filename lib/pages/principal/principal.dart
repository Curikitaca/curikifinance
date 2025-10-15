import 'package:flutter/material.dart';
import 'package:prueba_seminario1/data/nivel.dart';
import 'package:prueba_seminario1/global/sesioncontroller.dart';
import 'package:prueba_seminario1/pages/modulos/modulos_controller.dart';
import 'package:prueba_seminario1/pages/principal/principal_controller.dart';
import 'package:get/get.dart';
import 'package:prueba_seminario1/componets/card.dart';
import 'package:prueba_seminario1/componets/nivelcomponent.dart';

class Principal extends StatefulWidget {
  Principal({super.key});

  @override
  State<Principal> createState() => _PrincipalState();
}

class _PrincipalState extends State<Principal> {
  final PrincipalController control = Get.put(PrincipalController());
  final ModulosController control1 = Get.put(ModulosController());
  final SesionController sesion = Get.find<SesionController>();

  bool _xpOpen = false; // ⬅️ controla mostrar/ocultar el panel de XP

  @override
  void initState() {
    super.initState();
    sesion.actualizardatos();
    control1.initialFetch(context);
    final idModulo = control1.seleccionado.value?.id ?? 1;
    control.cargarItems(idModulo);
  }

  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFDABD87),
        automaticallyImplyLeading: false,
        title: Obx(() {
          final user = sesion.getUsuario;
          if (user == null) return const Text("Cargando...");
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Toca para abrir/cerrar el panel integrado
              GestureDetector(
                onTap: () => setState(() => _xpOpen = !_xpOpen),
                child: Row(
                  children: [
                    Image.asset("assets/buho3.png", width: 40, height: 40),
                    const SizedBox(width: 5),
                    Text(
                      "nivel ${user.nivelExperiencia}",
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline, // indicio de que es tocable
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  Image.asset("assets/corazon.png", width: 30, height: 30),
                  const SizedBox(width: 5),
                  Text(
                    (user.vidas).toString(),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          );
        }),
      ),

      // BODY: panel integrado + contenido
      body: Obx(() {
        final user = sesion.getUsuario;
        final nivel = user?.nivelExperiencia ?? 1;
        final xpActual = user?.experiencia ?? 0;
        final xpReq = 100;
        final progreso = xpReq > 0 ? (xpActual / xpReq).clamp(0.0, 1.0) : 0.0;

        return Column(
          children: [
            // ======== PANEL DE XP INTEGRADO (debajo del AppBar) ========
            AnimatedContainer
            (
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              height: _xpOpen ? 92 : 0, // cambia la altura para “empujar” el contenido
              padding: _xpOpen ? const EdgeInsets.fromLTRB(12, 10, 12, 12) : EdgeInsets.zero,
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: _xpOpen
                    ? const [
                        BoxShadow(
                          blurRadius: 10,
                          spreadRadius: 1,
                          color: Colors.black12,
                          offset: Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: _xpOpen
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Icon(Icons.insights, size: 24),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Nivel $nivel',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: progreso,
                                  minHeight: 12,
                                  backgroundColor: Colors.grey.shade300,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '$xpActual / $xpReq XP',
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.keyboard_arrow_up),
                          tooltip: 'Ocultar',
                          onPressed: () => setState(() => _xpOpen = false),
                        ),
                      ],
                    )
                  : null,
            ),
            // ============================================================

            Expanded(
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  width: MediaQuery.of(context).size.width,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black),
                    color: const Color(0xFFEED89B),
                  ),
                  child: Column(
                    children: [
                      Center(
                        child: Cardcustom(
                          texto1: control1.seleccionado.value?.nombre ?? "Aritmetica",
                          textos2: "",
                          onTap: () {
                            control1.Moduloseleccionado(context, control1.seleccionado.value);
                            Navigator.pushReplacementNamed(context, '/Modulos');
                          },
                        ),
                      ),
                      Expanded(
                        child: Obx(() {
                          final items = control.items;
                          if (items.isEmpty) {
                            return const Center(child: CircularProgressIndicator());
                          }
                          return ListView.builder(
                            itemCount: items.length,
                            itemBuilder: (context, index) {
                              final item = items[index];
                              if (item["type"] == "section") {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  child: Center(
                                    child: Text(
                                      item["title"],
                                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                );
                              } else {
                                final nivelData = Nivel.fromJson(item["data"]);
                                final isDark = index % 2 != 0;
                                return Container(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  child: Row(
                                    mainAxisAlignment: index % 2 == 0
                                        ? MainAxisAlignment.start
                                        : MainAxisAlignment.end,
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          control.irInicioNivel(context, nivelData);
                                        },
                                        child: Nivelcomponent(
                                          isDark: isDark,
                                          nivelData: nivelData,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }
                            },
                          );
                        }),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}







