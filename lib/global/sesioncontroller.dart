import 'package:get/get.dart';
import 'package:prueba_seminario1/servicios/servicioUsuario.dart';
import '../data/usuario.dart';

class SesionController extends GetxController {
  final UsuarioService servicio = UsuarioService();
  final usuario = Rxn<Usuario>();
  final token = RxnString();

  void setUsuario(Usuario u, {String? authToken}) {
    usuario.value = u;
    if (authToken != null) token.value = authToken;
    // No hace falta refresh porque reasignar value ya notifica.
  }

  Usuario? get getUsuario => usuario.value;
  String? get getToken => token.value;

  void limpiarSesion() {
    usuario.value = null;
    token.value = null;
  }

  // =========================
  // GETTERS CÓMODOS
  // =========================
  int getMonedas() => usuario.value?.monedas ?? 0;
  int getVidas() => usuario.value?.vidas ?? 0;
  int getExperiencia() => usuario.value?.experiencia ?? 0;
  int getNivelExperiencia() => usuario.value?.nivelExperiencia ?? 1;

  // =========================
  // SETTERS REACTIVOS
  // =========================
  void setMonedas(int v) {
    final u = usuario.value; if (u == null) return;
    u.monedas = v;
    usuario.refresh();
  }

  void setVidas(int v) {
    final u = usuario.value; if (u == null) return;
    u.vidas = v;
    usuario.refresh();
  }

  void setExperiencia(int v) {
    final u = usuario.value; if (u == null) return;
    u.experiencia = v;
    usuario.refresh();
  }

  void setNivelExperiencia(int v) {
    final u = usuario.value; if (u == null) return;
    u.nivelExperiencia = v;
    usuario.refresh();
  }

  // =========================
  // HELPERS DE INCREMENTO/DECREMENTO
  // =========================
  bool decrementarMoneda() {
    final u = usuario.value; if (u == null) return false;
    if (u.monedas <= 0) return false;
    u.monedas -= 1;
    usuario.refresh();
    return true;
  }

  void incrementarMoneda() {
    final u = usuario.value; if (u == null) return;
    u.monedas += 1;
    usuario.refresh();
  }

  bool decrementarVida() {
    final u = usuario.value; if (u == null) return false;
    if (u.vidas <= 0) return false;
    u.vidas -= 1;
    usuario.refresh();
    return true;
  }

  void incrementarVida() {
    final u = usuario.value; if (u == null) return;
    u.vidas += 1;
    usuario.refresh();
  }

  void agregarExperiencia(int delta) {
    final u = usuario.value; if (u == null) return;
    u.experiencia = (u.experiencia + delta);
    usuario.refresh();
  }

  void subirNivel({int experienciaInicial = 0}) {
    final u = usuario.value; if (u == null) return;
    u.nivelExperiencia += 1;
    u.experiencia = experienciaInicial; // si quieres resetear XP al subir
    usuario.refresh();
  }


  // =========================
  // (Opcional) Refrescar desde backend si lo necesitas
  // =========================
  Future<void> actualizardatos() async {
    if (usuario.value == null || token.value == null) return;
    final resp = await servicio.obtenerUsuarioPorId(usuario.value!.id, token.value!);
    if (resp != null && resp.status == 200 && resp.body is Usuario) {
      usuario.value = resp.body as Usuario; // reasigna (notifica)
    } else {
      print("❌ Error al refrescar usuario");
    }
  }
}
