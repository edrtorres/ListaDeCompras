/// Resultado de una operación del dominio: éxito con un valor o fallo con un
/// mensaje listo para mostrar. Evita usar excepciones para errores esperados.
sealed class Resultado<T> {
  const Resultado();
}

final class Exito<T> extends Resultado<T> {
  const Exito(this.valor);
  final T valor;
}

final class Fallo<T> extends Resultado<T> {
  const Fallo(this.mensaje);
  final String mensaje;
}
