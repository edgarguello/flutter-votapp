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

  static const addSelf = '+ Agregarme';

  /// Confirmation after a mark that also took charge of the voter.
  static String tookCharge(String fullName) => 'Quedaste a cargo de $fullName';

  /// Shown once per session: marking assigns you automatically.
  static const markingTakesChargeExplainer =
      'Al marcar a alguien, quedás automáticamente a cargo de esa persona en la '
      'columna "A cargo de". Podés deshacerlo tocando la misma opción de nuevo.';
  static const understood = 'Entendido';
}

abstract final class MemberStrings {
  static const noRoleTitle = 'Todavía no tenés un rol asignado';
  static const noRoleBody =
      'Un administrador o coordinador de la elección tiene que asignarte un rol '
      'para que puedas empezar a trabajar.';
  static const cannotGrantRole = 'No podés asignar ese rol';
  static const cannotChangeOwnRole = 'No podés cambiar tu propio rol';
  static const cannotManageMembers = 'No podés administrar miembros';
  static const cannotModifyMember =
      'No podés modificar a alguien con tu mismo rol o uno superior';
  static const tooManySectors =
      'Demasiados sectores para una sola persona. Máximo 10.';
  static const emptySector =
      'Un sector tiene que tener al menos una condición';
  static const cannotAssignOthers =
      'Solo podés agregarte a vos mismo en "a cargo de"';
}

abstract final class SectorStrings {
  static const noSectors = 'Todavía no tenés ningún sector habilitado';
  static const allSectors = 'Todos mis sectores';
}

abstract final class ConfigStrings {
  /// Vote options every new election starts with. The admin renames them to the
  /// actual movements once the election is set up.
  static const defaultVoteOptions = <String>[
    'Movimiento A',
    'Indeciso',
    'Movimiento B',
    'No Vota',
  ];

  /// Free-text column every new election starts with.
  static const defaultCustomColumnLabel = 'OBS';
  static const defaultCustomColumnFieldKey = 'obs';
}

/// Copy for the four states every data screen goes through. The voter roll is
/// empty until it is imported, so none of these are edge cases.
abstract final class StateStrings {
  // Empty — no data exists yet.
  static const emptyRollTitle = 'Todavía no hay padrón cargado';
  static const emptyRollBody =
      'Un administrador tiene que importar el padrón de esta elección para que '
      'puedas empezar a trabajar.';

  static const emptySectorTitle = 'No hay nadie en tus sectores';
  static const emptySectorBody =
      'El padrón está cargado, pero ninguna persona coincide con los sectores que '
      'tenés habilitados. Avisale a tu coordinador: puede que el sector esté mal '
      'configurado.';

  // No results — data exists, the filter excludes it.
  static const noResultsTitle = 'Ningún resultado';
  static const noResultsBody =
      'No encontramos a nadie con esos filtros. Probá con otro término o limpiá '
      'los filtros.';
  static const clearFilters = 'Limpiar filtros';

  // Loading.
  static const loadingRoll = 'Cargando padrón...';
  static const loadingMore = 'Cargando más filas...';

  // Error.
  static const errorTitle = 'No pudimos cargar el padrón';
  static const errorBody =
      'Revisá tu conexión y volvé a intentar. Si sigue fallando, avisale a un '
      'administrador.';
  static const retry = 'Reintentar';

  // Inline editing.
  static const saving = 'Guardando...';
  static const saveFailed = 'No se pudo guardar. Tocá para reintentar.';
}

abstract final class AuthStrings {
  static const appName = 'Votapp';

  static const signInTitle = 'Entrá a Votapp';
  static const registerTitle = 'Creá tu cuenta';
  static const email = 'Email';
  static const password = 'Contraseña';
  static const firstName = 'Nombre';
  static const lastName = 'Apellido';
  static const signIn = 'Entrar';
  static const register = 'Crear cuenta';
  static const signOut = 'Cerrar sesión';
  static const goToRegister = '¿No tenés cuenta? Registrate';
  static const goToSignIn = '¿Ya tenés cuenta? Entrá';

  // Validation
  static const emailRequired = 'Escribí tu email';
  static const emailInvalid = 'Ese email no parece válido';
  static const passwordRequired = 'Escribí tu contraseña';
  static const passwordTooShort = 'Mínimo 6 caracteres';
  static const nameRequired = 'Escribí tu nombre';
  static const lastNameRequired = 'Escribí tu apellido';

  // Firebase errors, in words the user can act on
  static const invalidEmail = 'Ese email no parece válido';
  static const userDisabled = 'Tu cuenta está deshabilitada. Hablá con un administrador.';
  static const wrongCredentials = 'Email o contraseña incorrectos';
  static const emailInUse = 'Ya existe una cuenta con ese email';
  static const weakPassword = 'La contraseña es muy débil. Usá al menos 6 caracteres.';
  static const tooManyAttempts =
      'Demasiados intentos. Esperá unos minutos y volvé a probar.';
  static const networkError = 'Sin conexión. Revisá tu internet.';
  static const genericAuthError = 'No pudimos completar la operación';

  // Joining an election
  static const joinTitle = 'Sumate a la elección';
  static const joinBody =
      'Completá tus datos para pedir el ingreso. Un administrador o coordinador '
      'te va a asignar un rol.';
  static const join = 'Pedir ingreso';
}
