import 'package:flutter/material.dart';
import 'package:prueba_seminario1/componets/boton.dart';
import 'package:prueba_seminario1/data/nivel.dart';
import 'package:prueba_seminario1/data/usuario.dart';
import 'package:prueba_seminario1/global/sesioncontroller.dart';
import 'package:prueba_seminario1/pages/Inicio_nivel/inicio_nivel_controller.dart';
import 'package:get/get.dart';

class InicioNivel extends StatelessWidget {

  InicioNivelController control = Get.put(InicioNivelController());
  InicioNivel({super.key});

  @override
  Widget build(BuildContext context) {
    final nivelData = ModalRoute.of(context)!.settings.arguments as Nivel;
    final SesionController sesion = Get.find<SesionController>();
    final Usuario? user = sesion.getUsuario;
    
    return Scaffold(
      backgroundColor: const Color(0xFFEED89B),
      body: Center(
        child: Container(
          padding: EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/buo1.PNG', width: 150, height: 150),
              SizedBox(height: 20),
              SizedBox(
                width: 200,
                height: 150,
                child: Center(
                  child: Text(
                    "Supera esta prueba para saltar  a la siguiente etapa",
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              SizedBox(height: 100),
              boton(
                data: "Empezar",
                onPressed: () {
                  control.irNivel(context, nivelData, user);
                },
              ),
              SizedBox(height: 20),
              // Barra de separación
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: 1,
                    width: 140,
                    color: Colors.black,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      'o',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
                    ),
                  ),
                  Container(
                    height: 1,
                    width: 140,
                    color: Colors.black,
                  ),
                ],
              ),
              SizedBox(height: 20),
              // Aquí agregamos la imagen circular encima de "Repasar"
              Center(
                child: Column(
                  children: [
                    // Imagen circular (robot)
                    CircleAvatar(
                      radius: 30, // Tamaño de la imagen circular
                      backgroundImage: AssetImage('assets/robot1.png'), // Ruta de la imagen
                    ),
                    SizedBox(height: 8),
                    GestureDetector(
                      onTap: () {
                        control.irChatbot(context, nivelData);
                      },
                      child: Text(
                        'Repasar',
                        style: TextStyle(
                          color: Colors.black,  
                          fontWeight: FontWeight.bold,
                          fontSize: 22
                        ) 
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
