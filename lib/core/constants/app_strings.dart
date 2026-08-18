// User-facing copy. Spanish by convention — these are the strings the user reads.
// Keep every literal shown in the UI here, never inline in widgets or failures.

abstract final class ErrorMessages {
  static const server = 'Error de conexión con el servidor';
  static const auth = 'Error de autenticación';
  static const permission = 'No tenés permiso para esta acción';
  static const notFound = 'No se encontró el recurso solicitado';
  static const votersLoad = 'Error al cargar el padrón';
}

abstract final class VoterStrings {
  /// Shown in the vote-option column when a voter has not been marked yet.
  static const noVoteOption = 'Sin marcar';

  /// Shown in the "a cargo de" column when nobody is assigned.
  static const unassigned = 'Sin asignar';
}
