// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Zap';

  @override
  String get homeTitle => 'Zap';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get historyTitle => 'Historial';

  @override
  String get friendsTitle => 'Amigos';

  @override
  String get receiveTitle => 'Recibir';

  @override
  String get sendTitle => 'Enviar';

  @override
  String get themeTitle => 'Tema';

  @override
  String get languageTitle => 'Idioma';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get languageEnglish => 'Inglés';

  @override
  String get languageHindi => 'Hindi';

  @override
  String get trayOpenZap => 'Abrir Zap';

  @override
  String get trayStatusTransferring => 'Zap — Transfiriendo';

  @override
  String get trayStatusReady => 'Zap — Listo para recibir';

  @override
  String get trayCloseMessage =>
      'Zap sigue ejecutándose en la bandeja del sistema. Usa el menú de la bandeja para salir.';

  @override
  String get onboardingSkip => 'Omitir';

  @override
  String get onboardingContinue => 'Continuar';

  @override
  String get onboardingFinish => 'Empezar';

  @override
  String get onboardingSetupChecklist => 'Ejecutar lista de configuración';

  @override
  String onboardingStepLabel(int step, int total) {
    return 'Paso $step de $total';
  }

  @override
  String get onboardingDiscoverTitle => 'Descubre dispositivos';

  @override
  String get onboardingDiscoverDescription =>
      'Los dispositivos cercanos aparecen al instante. Sin emparejar, sin contraseñas: toca y listo.';

  @override
  String get onboardingSelectTitle => 'Elige tus archivos';

  @override
  String get onboardingSelectDescription =>
      'Fotos, vídeos, documentos. Júntalos y envía todo el conjunto de una vez.';

  @override
  String get onboardingTransferTitle => 'Transferencia instantánea';

  @override
  String get onboardingTransferDescription =>
      'Mira cómo los archivos cruzan la habitación en tiempo real. Sin nube, sin esperas.';

  @override
  String get onboardingVerifyTitle => 'Siempre verificado';

  @override
  String get onboardingVerifyDescription =>
      'Cada transferencia se verifica de extremo a extremo, así que los archivos llegan tal como se enviaron.';

  @override
  String get qrMyCodeTitle => 'Mi código QR';

  @override
  String get qrSetupNotReadyTitle => 'La configuración QR aún no está lista';

  @override
  String get qrSetupNotReadyMessage =>
      'Espera a que termine el registro del dispositivo y vuelve a abrir esta pantalla.';

  @override
  String get qrScanToConnect => 'Escanea para conectar';

  @override
  String get qrConnectionCode => 'Código de conexión';

  @override
  String get qrCopyConnectionCode => 'Copiar código';

  @override
  String get qrConnectionCodeCopied => 'Código de conexión copiado';

  @override
  String get qrShowConnectionDetails => 'Mostrar detalles de conexión';

  @override
  String get qrHideConnectionDetails => 'Ocultar detalles de conexión';

  @override
  String get qrConnectionDetailsWarning =>
      'Comparte este código solo con quien quieras conectarte.';

  @override
  String get ui4d2cf951 => 'Conectando…';

  @override
  String ui65393754(String p0) {
    return 'Recibiendo… $p0%';
  }

  @override
  String get ui76fc465e => 'Algo salió mal';

  @override
  String get uife2079dc => 'Zap';

  @override
  String get ui2fce4529 => 'Signal';

  @override
  String get uidb9cc3e => 'Pulse';

  @override
  String get uib6e9217c => 'Bloom';

  @override
  String get ui7354314e =>
      'Azul eléctrico con acentos ámbar cálidos en las transferencias.';

  @override
  String get uif39caff4 =>
      'Brillo social morado con acentos azules de conexión.';

  @override
  String get ui3c45c2e2 =>
      'Movimiento ámbar con acentos verdes vivos al completar.';

  @override
  String get ui29cc3b47 => 'Día';

  @override
  String get ui3f412a9e => 'Eclipse';

  @override
  String get uifc321421 => 'Medianoche';

  @override
  String get uic2954bc2 => 'Atrás';

  @override
  String get uicd86acc3 => 'Cerrar';

  @override
  String get ui9c70263c => 'Muestra de color';

  @override
  String get ui35afca3b => 'Cancelar';

  @override
  String get uif28e14cf => 'Enviar';

  @override
  String get uiabcd3a39 => 'Quitar archivo';

  @override
  String get uia0fee571 => 'Tipo de archivo';

  @override
  String get ui1a36a166 => 'Progreso';

  @override
  String get ui826bac69 => 'Copiar código';

  @override
  String get ui5a13e946 => 'Borrar búsqueda';

  @override
  String get ui500e3555 => 'Mostrar contraseña';

  @override
  String get uicd577cde => 'Ocultar contraseña';

  @override
  String get uid36a45c0 => 'Compartir no está listo. Inténtalo de nuevo.';

  @override
  String get ui71ab25f5 =>
      'No se pudieron leer algunos elementos seleccionados.';

  @override
  String get ui521fb838 => '¿Reemplazar los archivos seleccionados?';

  @override
  String get uif18a56fc =>
      'Tu borrador actual se reemplazará por los archivos del Explorador.';

  @override
  String get uie4d54f63 => 'Reemplazar';

  @override
  String get uic7d473a => '¿Salir de Zap?';

  @override
  String get uiac87c7d =>
      'Las transferencias activas se interrumpirán. Podrás reintentarlas cuando vuelvas a abrir Zap.';

  @override
  String get uic7b3d356 => 'Salir';

  @override
  String get ui545ead3e => 'El portapapeles está vacío';

  @override
  String get uicdff6b87 => 'No se pudo leer el portapapeles';

  @override
  String get uifbaf1b33 => 'Sincronización de destinos';

  @override
  String get ui2bb86d40 => 'Cargando dispositivos y destinos guardados';

  @override
  String get ui4e570d50 => 'Sincronización de amigos';

  @override
  String get ui327af582 => 'Cargando amigos y destinos compartidos';

  @override
  String get uiba669c74 => 'Transferencia en segundo plano';

  @override
  String get uic60cabbb =>
      'iOS permite unos 30 segundos: mantén la app abierta para archivos grandes.';

  @override
  String get uid3c61db7 => 'Centro de notificaciones';

  @override
  String get ui6d267c97 => 'Marcar todo como leído';

  @override
  String get ui797a9445 => 'Borrar todo';

  @override
  String get ui265915f3 => 'Descartar';

  @override
  String get uib057c8ee => 'Enviar al dispositivo';

  @override
  String get ui766a583e => 'Iniciar transferencia';

  @override
  String get uif629ec3e => 'Lista de configuración';

  @override
  String get ui27ad7c16 => 'Pegar desde el portapapeles';

  @override
  String get ui381d190f => 'Notificaciones';

  @override
  String get ui9cb97ca5 => 'Ocultarme';

  @override
  String get ui48363871 =>
      'Tus amigos te verán desconectado hasta que lo vuelvas a activar. Las transferencias que inicies tú seguirán funcionando.';

  @override
  String get ui24d8dcdf => 'No se pudo actualizar tu estado';

  @override
  String get ui48ef35cc => 'Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get uie9ec213f => 'Acciones rápidas';

  @override
  String get ui8f185e21 => 'Enviar texto o enlace';

  @override
  String get ui6bbd49b1 => 'Comparte notas y enlaces';

  @override
  String get ui34f48578 => 'Enviar archivos';

  @override
  String get uieae74749 => 'Comparte cualquier archivo o contenido';

  @override
  String get ui13badd69 => 'Recibir archivos';

  @override
  String get ui94f2d1a3 => 'Muestra el código QR para conectar';

  @override
  String get ui334aaf1b => 'Escanear QR';

  @override
  String get uiadef371b => 'Escanea el código QR de un dispositivo';

  @override
  String get ui4b058728 => 'Ajustes';

  @override
  String get ui4c7552b0 => 'Gestionar preferencias';

  @override
  String get ui50e888fe => 'Reciente';

  @override
  String get ui708cee6e => 'Sin actividad reciente';

  @override
  String get ui9e549ac6 => 'Tus transferencias completadas aparecerán aquí.';

  @override
  String get ui5213420e => 'Revisa tu bandeja de entrada';

  @override
  String get ui679a51e9 => 'Restablecer contraseña';

  @override
  String uidcd01328(String p0) {
    return 'Enviamos un enlace de restablecimiento a $p0';
  }

  @override
  String get ui1742ce50 =>
      'Introduce tu correo y te enviaremos un enlace de restablecimiento.';

  @override
  String get ui5b7ba2af => 'Volver a iniciar sesión';

  @override
  String get ui43352167 => 'Correo electrónico';

  @override
  String get ui94e61966 => 'email@example.com';

  @override
  String get uid36dc6d0 => 'Introduce tu correo electrónico';

  @override
  String get uib3bf70c => 'Introduce un correo electrónico válido';

  @override
  String get uie10f2988 => 'Enviar enlace';

  @override
  String get ui16437fb6 => 'Nombre de usuario guardado';

  @override
  String get uif074a3a2 => 'El nombre de usuario ya no está disponible';

  @override
  String get ui1086715 => 'Elige otro nombre de usuario e inténtalo de nuevo.';

  @override
  String get uife04fc0 => 'No se pudo guardar el nombre de usuario';

  @override
  String get uiddea5a0d => 'Elige tu nombre de usuario';

  @override
  String get uif86cc04a =>
      'Un nombre de usuario único permite que tus amigos te encuentren en Zap.';

  @override
  String get uiab43d664 => 'Continuar';

  @override
  String get ui1ed888f4 => 'Iniciemos sesión';

  @override
  String get ui377594b4 => 'Empieza con una cuenta registrada';

  @override
  String get ui2cc30838 => 'Contraseña';

  @override
  String get uif8b9b41 => 'Introduce tu contraseña';

  @override
  String get uic936ae54 => 'La contraseña debe tener al menos 6 caracteres';

  @override
  String get ui844e6efc => 'Recordarme';

  @override
  String get uie2619568 => '¿Olvidaste tu contraseña?';

  @override
  String get ui744be623 => 'Iniciar sesión';

  @override
  String get ui50dc6622 => 'Crear cuenta';

  @override
  String get ui54251ef9 => 'Crea una cuenta para continuar';

  @override
  String get ui3ec793ba => 'Correo de verificación enviado.';

  @override
  String get uid92a8284 => 'Correo verificado. Abriendo Zap.';

  @override
  String get ui39cc21f6 => 'Aún esperando la verificación.';

  @override
  String get ui50ec3767 => 'Verifica tu correo';

  @override
  String get ui8904008f => 'Abre el enlace que te enviamos y vuelve aquí.';

  @override
  String get uifdf49204 => 'Comprobar estado de verificación';

  @override
  String ui45102e8a(String p0) {
    return 'Reenviar correo ($p0 s)';
  }

  @override
  String get ui329d64e6 => 'Reenviar correo';

  @override
  String get ui7f914f2a => 'Introduce una dirección de correo válida.';

  @override
  String get uif481a681 => 'El correo o la contraseña son incorrectos.';

  @override
  String get ui8e631098 =>
      'Revisa tu correo y contraseña e inténtalo de nuevo.';

  @override
  String get uid3bc332e => 'Esta cuenta ha sido desactivada.';

  @override
  String get ui956341cc =>
      'No se pudo crear la cuenta. Prueba a iniciar sesión o usa otro correo.';

  @override
  String get uic9e0e45c => 'Elige una contraseña más segura.';

  @override
  String get ui3d1de66e =>
      'Demasiados intentos. Espera un momento e inténtalo de nuevo.';

  @override
  String get ui12b2ce2a =>
      'El inicio de sesión con correo y contraseña no está habilitado.';

  @override
  String get uidac1b838 =>
      'Ese método de inicio de sesión ya está vinculado a otra cuenta.';

  @override
  String get uia7731081 => 'Vuelve a iniciar sesión para continuar.';

  @override
  String get ui637088ba => 'Este enlace ha caducado. Solicita uno nuevo.';

  @override
  String get uia20799ab => 'Este enlace ya no es válido. Solicita uno nuevo.';

  @override
  String get ui1553cfbc => 'Ese nombre de usuario ya está en uso. Elige otro.';

  @override
  String get ui3cf999d2 => 'El nombre de usuario no cumple los requisitos.';

  @override
  String get uib583a9e3 => 'El formato del nombre de usuario no es válido.';

  @override
  String get uib3c04cad => 'No tienes permiso para realizar esta acción.';

  @override
  String get uiad7b0fa9 => 'Inicia sesión para continuar.';

  @override
  String get ui452214db =>
      'Servicio no disponible temporalmente. Inténtalo más tarde.';

  @override
  String get ui24546606 => 'Actualización instalada';

  @override
  String ui98f5003c(String p0) {
    return 'El parche $p0 se ha descargado. Reinicia Zap para terminar de aplicar la actualización.';
  }

  @override
  String get uic309c973 =>
      'Se ha descargado una nueva actualización. Reinicia Zap para terminar de aplicarla.';

  @override
  String get ui8dfd6c42 => 'Iniciando Zap…';

  @override
  String get uibbcf88 => 'Abriendo Zap…';

  @override
  String get uid36ed6cc => '3–20 letras, números o guiones bajos';

  @override
  String get ui1c08d4d9 => 'Nombre de usuario';

  @override
  String get uic6127a81 => 'tu_usuario';

  @override
  String get ui373bfc47 => 'Usa 3–20 letras, números o guiones bajos';

  @override
  String get uiacf22070 => 'Elige un nombre de usuario disponible';

  @override
  String get ui56a785a9 => 'Permitir que me encuentren por nombre de usuario';

  @override
  String get uid450faf4 =>
      'Este ajuste es independiente de la búsqueda por correo y puedes cambiarlo más tarde.';

  @override
  String get uif88ce2e9 => 'Seguridad de la contraseña';

  @override
  String get ui49614039 => 'Acepto los términos y condiciones';

  @override
  String get ui2e6acad => 'Términos obligatorios';

  @override
  String get ui909885ac => 'Acepta los términos y condiciones.';

  @override
  String get uid0c9f614 =>
      'Correo de verificación enviado. Revisa tu bandeja de entrada.';

  @override
  String get ui9010932f => 'Nombre completo';

  @override
  String get ui45e079f8 => 'Juan Pérez';

  @override
  String get ui55f3e10b => 'Introduce tu nombre';

  @override
  String get ui5ad9dc20 => 'Confirmar contraseña';

  @override
  String get uia8bf4976 => 'Las contraseñas no coinciden';

  @override
  String get ui2c681f6f => 'No se puede buscar en este momento';

  @override
  String uifb1ac22a(String p0, String p1) {
    return 'Aceptadas $p0/$p1 solicitudes';
  }

  @override
  String uie843d29a(String p0) {
    return 'Aceptadas $p0 solicitudes';
  }

  @override
  String ui2ae1864f(String p0, String p1) {
    return 'Rechazadas $p0/$p1 solicitudes';
  }

  @override
  String ui1d6dd199(String p0) {
    return 'Rechazadas $p0 solicitudes';
  }

  @override
  String get ui1b6055cb => 'Eliminar amigo';

  @override
  String uie3423280(String p0) {
    return '¿Seguro que quieres eliminar a $p0?';
  }

  @override
  String get ui21a5901d => 'Eliminar';

  @override
  String get ui690f1139 => 'Bloquear usuario';

  @override
  String ui36189d23(String p0) {
    return '¿Bloquear a $p0? No podrá encontrarte ni enviarte nuevas solicitudes.';
  }

  @override
  String get uibd074002 => 'Bloquear';

  @override
  String get uib0a2dbb9 => 'No se pudo bloquear al usuario';

  @override
  String get ui1e440972 => 'Busca primero a alguien que puedas añadir';

  @override
  String get ui765bc5a9 => 'Búsqueda por correo';

  @override
  String get ui3c2dfe59 => 'Oculto';

  @override
  String get ui9dada1a2 =>
      'Pueden encontrarte usando el principio de tu dirección de correo.';

  @override
  String get ui8acc49b4 =>
      'Tu perfil no aparecerá en la búsqueda por correo de Buscar personas.';

  @override
  String get uif955511d => 'Buscar personas';

  @override
  String get ui6e1e19e9 => 'Buscar por usuario o correo';

  @override
  String get ui63cc7b7a => 'Amigos';

  @override
  String get ui65720d51 => 'Gestiona tus conexiones y solicitudes';

  @override
  String get ui47a22ca6 => 'Solicitud de amistad enviada';

  @override
  String get ui499ffd12 => 'Nueva solicitud de amistad';

  @override
  String uie3932ed8(String p0) {
    return '$p0 te ha enviado una solicitud de amistad.';
  }

  @override
  String get ui8e251a0d => 'Amigo eliminado';

  @override
  String get ui83750471 => 'No se pudo eliminar al amigo';

  @override
  String get uia12c6979 => 'No se pudo actualizar el favorito';

  @override
  String get uid4027991 => 'Solicitud de amistad aceptada';

  @override
  String get uid349b94e => 'No se pudo aceptar la solicitud';

  @override
  String get ui3bde9a3a => 'Solicitud de amistad rechazada';

  @override
  String get ui584d551d => 'No se pudo rechazar la solicitud';

  @override
  String get ui84cf15cb => 'Solicitud de amistad cancelada';

  @override
  String get ui266258b4 => 'No se pudo cancelar la solicitud';

  @override
  String get uif4392052 => 'Usuario bloqueado';

  @override
  String get ui33be84c3 => 'Usuario desbloqueado';

  @override
  String get ui71322d9f => 'Detalles del amigo';

  @override
  String get ui13788018 => 'Compartir archivos rápido';

  @override
  String get ui95ed8147 => 'Quitar de favoritos';

  @override
  String get ui90dc84ec => 'Marcar como favorito';

  @override
  String get ui67624834 => 'Buscar amigos';

  @override
  String get ui5cf817d2 => 'Recibidas';

  @override
  String get ui3171a39a => 'Acciones en bloque';

  @override
  String get ui74b18739 => '¿Aceptar todas las solicitudes?';

  @override
  String ui4ecbf2b9(String p0) {
    return 'Se aceptarán $p0 solicitudes entrantes.';
  }

  @override
  String get ui77e04f49 => '¿Rechazar todas las solicitudes?';

  @override
  String uib763d4a9(String p0) {
    return 'Se rechazarán $p0 solicitudes entrantes.';
  }

  @override
  String get uie28dfb9f => 'Enviadas';

  @override
  String get uia183c9ef => 'Confirmar';

  @override
  String get ui3074e04b => 'Más acciones';

  @override
  String get uif42ffecf => 'Desconectado u oculto';

  @override
  String get ui50b26149 => 'Aceptar';

  @override
  String get ui58eaef39 => 'Rechazar';

  @override
  String get uif47caeb8 => 'Encuentra dispositivos cercanos al instante';

  @override
  String get ui4b7508ea =>
      'Los dispositivos de tu Wi-Fi local o punto de acceso aparecen enseguida. Sin códigos de emparejamiento, sin complicaciones.';

  @override
  String get uiecaa0a37 => 'Sin emparejamiento';

  @override
  String get ui3b47703b => 'Wi-Fi local y punto de acceso';

  @override
  String get ui91174e97 => 'Android y Windows';

  @override
  String get ui8da5a8b1 => 'Envía lo que sea, sin comprimir';

  @override
  String get uibe5273e7 =>
      'Fotos RAW, vídeos 4K, carpetas completas y archivos grandes. Todo llega idéntico bit a bit.';

  @override
  String get ui23b67f3b => '4K original y RAW';

  @override
  String get ui8cd313dd => 'Sin límite de tamaño';

  @override
  String get ui2d382b77 => 'Carpetas completas';

  @override
  String get uic6706d3a => 'Máxima velocidad, sin pasar por la nube';

  @override
  String get ui8dca926a =>
      'Los archivos viajan directamente de un dispositivo a otro con todo el ancho de banda local. Nada pasa por un servidor en la nube.';

  @override
  String get uiad890318 => 'Hasta 100+ MB/s';

  @override
  String get ui9cc40c3b => 'Cero almacenamiento en la nube';

  @override
  String get uibc3af3b2 => 'Funciona sin conexión';

  @override
  String get uidf37cdd1 => 'Privado por diseño';

  @override
  String get ui4b56bf67 =>
      'Conexión directa entre pares con verificación criptográfica. Tus transferencias nunca salen de la habitación.';

  @override
  String get uia7f835fc => 'Verificado de extremo a extremo';

  @override
  String get ui15661eb9 => '100 % en el dispositivo';

  @override
  String get ui4265a5f2 => 'Enlace P2P directo';

  @override
  String get uie83ca5ee => 'Empezar';

  @override
  String get ui65f50b6b => 'Ejecutar lista de configuración';

  @override
  String get ui49e4f6f5 => 'Calidad completa';

  @override
  String get ui9570ab7e => 'P2P directo';

  @override
  String get uid8afe88c => 'Compartir registros no está disponible en la web';

  @override
  String get ui6241dfc => 'Servicio de registros no disponible';

  @override
  String get uic595853 => 'Aún no hay archivo de registro';

  @override
  String get uid7ecab2a => 'El archivo de registro está vacío';

  @override
  String get ui47971dfd => 'Borrar registros no está disponible en la web';

  @override
  String get uid012157a => 'Registros borrados';

  @override
  String get ui5bce1716 => 'Exportación generada';

  @override
  String get ui2ffbfcdc => 'No se pudo generar la exportación';

  @override
  String get ui9c9a92a1 => 'Cuenta eliminada';

  @override
  String get ui644e46a1 => 'No se pudo eliminar la cuenta';

  @override
  String get ui76a85421 => 'Eliminar cuenta';

  @override
  String get ui5a7b4d74 => 'Confirmación';

  @override
  String get uicfeba444 => 'Escribe DELETE';

  @override
  String get ui7b5830fd => 'Introduce tu contraseña';

  @override
  String get uid8100383 => 'Eliminar definitivamente';

  @override
  String get ui40192f12 => 'Cuenta y datos';

  @override
  String get ui68ed19b4 => 'Zona de peligro';

  @override
  String get ui4cbbbdfc => 'Solicitar exportación';

  @override
  String get uie87485d0 => 'Exportación lista';

  @override
  String get ui6964bb19 => 'Descargar';

  @override
  String get ui37cb16ff => 'Política de privacidad';

  @override
  String get ui70ad7706 => 'Buscar actualizaciones';

  @override
  String get uif6458364 => 'Copiar correo';

  @override
  String get ui88c6d8b5 => 'Cerrar sesión';

  @override
  String get ui114b5092 => '¿Cerrar sesión de Zap en este dispositivo?';

  @override
  String get uicd17328e => 'Perfil';

  @override
  String get ui81f51acc => 'App';

  @override
  String get ui58fd874f => 'Transferencias';

  @override
  String get ui9ea4ff9 => 'Conexión';

  @override
  String get ui31018b9f => 'Apariencia';

  @override
  String get uida76db83 => 'Privacidad y descubrimiento';

  @override
  String get uifb84c56c => 'Cuenta y seguridad';

  @override
  String get ui837a3d6 => 'Configuración';

  @override
  String get ui18916907 => 'Soporte e información';

  @override
  String get uia0c93121 => 'Acceso a fotos y archivos';

  @override
  String get ui6a53f14d =>
      'Elige archivos para enviar y una carpeta para los archivos recibidos.';

  @override
  String get ui1684f7fd => 'Emparejamiento QR con la cámara';

  @override
  String get uibb8748ee => 'Para emparejar dispositivos escaneando códigos QR.';

  @override
  String get uied8c0511 => 'Notificaciones en segundo plano';

  @override
  String get ui8693f92b =>
      'Para avisarte cuando terminen las transferencias en segundo plano.';

  @override
  String get ui363398db => 'Aún no se ha generado ninguna exportación';

  @override
  String get uiff45ebb4 => 'Correo de soporte copiado';

  @override
  String get uie90c6bba => 'Envía tu primer archivo';

  @override
  String get ui829f4dad => 'Añade un amigo';

  @override
  String get ui3c004cbe => 'Configura alertas de transferencia';

  @override
  String get ui9978a05f => 'Escanea un código QR';

  @override
  String get ui547179c9 => 'Conecta un receptor QR';

  @override
  String get ui9eacf9c8 => 'Personaliza perfil y avatar';

  @override
  String get uibc3b88aa => 'En línea';

  @override
  String get ui31c91431 => 'Mostrar mi QR';

  @override
  String get ui27acf320 => 'Dispositivos';

  @override
  String get ui6c31e08c => 'Editar perfil';

  @override
  String uid479447a(String p0) {
    return '¿Enviar un enlace para restablecer la contraseña a $p0?';
  }

  @override
  String get ui54c6f521 => 'Enviar enlace';

  @override
  String get ui38e640cf => 'Correo de restablecimiento enviado';

  @override
  String get ui336da2ba => 'No se pudo enviar el correo de restablecimiento';

  @override
  String get ui54d2ca80 => 'Datos de la cuenta y exportación';

  @override
  String get uia4b2c4d7 =>
      'Exporta el historial de transferencias o gestiona los datos de la cuenta';

  @override
  String ui6d09e012(String p0) {
    return 'Enviar enlace de restablecimiento a $p0';
  }

  @override
  String get ui8a2b0259 => 'Seleccionar idioma';

  @override
  String get uif93c7238 => 'Seleccionar tema';

  @override
  String get ui4eaf7c92 => 'Tema';

  @override
  String get ui9a73db9b => 'Idioma';

  @override
  String uid238c97c(String p0) {
    return 'Actual: $p0';
  }

  @override
  String get uid1d5de63 => 'Enrutamiento de conexión';

  @override
  String get ui70ef668d => 'Ajustes de enrutamiento actualizados';

  @override
  String get uifc85b24a => 'Automático (recomendado)';

  @override
  String get uicfe7e163 =>
      'Elige automáticamente la ruta más rápida disponible.';

  @override
  String get ui22fab1fb => 'Forzar red local (LAN)';

  @override
  String get ui1569be44 =>
      'Solo conexiones directas. Los relés de internet están desactivados.';

  @override
  String get ui98651be4 => 'Relé de privacidad (solo TURN)';

  @override
  String get ui71aeb879 =>
      'Fuerza todo el tráfico por servidores relé. Oculta tu IP.';

  @override
  String get uieaa9a274 => 'Servidores STUN/TURN personalizados';

  @override
  String get ui71c0f1f0 => 'stun:my-server.com:3478\n(uno por línea, opcional)';

  @override
  String get ui61efb279 => 'Guardar cambios';

  @override
  String get ui7d7f936a => 'Automático (mejor ruta)';

  @override
  String get uib66ebd5a => 'Ajustes de conexión avanzados';

  @override
  String get ui2bf6e11a =>
      'No se pudieron actualizar los ajustes de escritorio. Inténtalo de nuevo.';

  @override
  String get uidb418603 => 'Comportamiento en escritorio';

  @override
  String get ui3a50cdbd => 'Al cerrar Zap';

  @override
  String get uibf2098b8 => 'Iniciar con Windows';

  @override
  String get uic9d7cf4d => 'Añadir Zap al menú Enviar a del Explorador';

  @override
  String get uia61983c1 => 'Transferencias completadas';

  @override
  String get uie72ef35f => 'Avisar al completar archivos';

  @override
  String get uic07e2bc4 => 'Solicitudes de transferencia';

  @override
  String get ui23d195e1 => 'Avisar de archivos entrantes';

  @override
  String get uid40ba662 => 'Efectos de sonido';

  @override
  String get ui9398a773 =>
      'Reproducir un sonido cuando las transferencias terminen o fallen';

  @override
  String get uiaf2641f5 => 'Respuesta háptica';

  @override
  String get uic21b5ad6 => 'Vibración al tocar y al terminar';

  @override
  String get uiecb1db73 => 'Horas de silencio y excepciones';

  @override
  String get ui442ba761 =>
      'Programa horas de silencio y configura alertas por amigo';

  @override
  String get uib9d1cbf9 =>
      'Búsqueda por usuario, visibilidad del correo, invitaciones y usuarios bloqueados';

  @override
  String get uia2e83a6c => 'Configurar permisos y opciones';

  @override
  String get uid3dc12ac => 'Contactar con soporte';

  @override
  String get ui541948d9 => 'Lee nuestros compromisos de privacidad';

  @override
  String get ui51325705 => 'Informar de un problema';

  @override
  String get uie8f636f6 => 'Envía registros o comentarios por correo';

  @override
  String get uid98ffb79 => 'Acerca de Zap';

  @override
  String get uie0635379 => 'Versión e información legal';

  @override
  String get ui9ccbf986 => 'Ubicación de guardado predeterminada';

  @override
  String get uic4e2f181 => 'Cargando…';

  @override
  String get ui254f60a5 => 'Eligiendo…';

  @override
  String get uia1de2fdd => 'Cambiar';

  @override
  String get uie1eb1c2f => 'Gestión de duplicados';

  @override
  String get uib10902e => 'Acción con archivos existentes';

  @override
  String get ui509b7286 => 'Aceptar automáticamente de amigos';

  @override
  String get uieeb2e737 => 'Omitir el diálogo para amigos de confianza';

  @override
  String get ui87c520ea => 'Datos y almacenamiento';

  @override
  String get ui2f9e56fd => 'Transferencias totales';

  @override
  String get ui8ff341c9 => 'Datos enviados';

  @override
  String get ui1ebf690 => 'Datos recibidos';

  @override
  String get uife7aeb98 => 'Total de datos movidos';

  @override
  String get uie54b24e9 => 'Borrar historial de transferencias';

  @override
  String get ui10a76e23 => '¿Borrar historial?';

  @override
  String get ui6cd71667 =>
      'Se eliminarán definitivamente todos los registros del historial de transferencias.';

  @override
  String get ui4a57fc2 => 'Borrar';

  @override
  String get uif77ba266 => 'Historial de transferencias borrado';

  @override
  String get uic737aba3 => 'El nombre no puede estar vacío';

  @override
  String get ui2247edc5 => 'Perfil actualizado';

  @override
  String get uia2efbfb7 => 'No se pudo actualizar el perfil';

  @override
  String get ui4e167b8c => 'Nombre visible';

  @override
  String get uida35da87 => 'Introduce tu nombre';

  @override
  String get ui319d40af => 'No se pudo cambiar el nombre de usuario';

  @override
  String get ui7dbb062c =>
      'Puede que ya esté en uso. Elige otro e inténtalo de nuevo.';

  @override
  String get ui9560812f => 'Cambiar nombre de usuario';

  @override
  String get ui4d2d5d68 => 'Guardar';

  @override
  String get uibe88f667 =>
      'Permiso del sistema y preferencias de alertas en la app';

  @override
  String get ui66fb0320 => 'Preferencias de alertas en la app';

  @override
  String get uic663e65c =>
      'Estos interruptores se guardan en este dispositivo y solo cambian lo que muestra Zap.';

  @override
  String get uie1ff4a96 => 'Solicitudes de transferencia entrantes';

  @override
  String get ui87ace084 =>
      'Muestra una alerta cuando alguien quiere enviarte un archivo.';

  @override
  String get ui84605b6d => 'Progreso de la transferencia';

  @override
  String get ui5d8a3798 =>
      'Muestra actualizaciones mientras hay una transferencia en curso.';

  @override
  String get ui970e09a8 => 'Transferencia completada';

  @override
  String get uibd5cf30d =>
      'Muestra una alerta final cuando termina la transferencia.';

  @override
  String get ui721abce4 => 'Horas de silencio';

  @override
  String get ui9eedccd0 =>
      'Silencia todas las notificaciones durante esta franja horaria local.';

  @override
  String get uia5605bc0 => 'Inicio (HH:mm)';

  @override
  String get uid596144d => 'Fin (HH:mm)';

  @override
  String get uic08934ed => 'Borrar horas de silencio';

  @override
  String get uia61b1804 => 'Guardar franja';

  @override
  String get ui79d57a06 => 'Excepciones avanzadas';

  @override
  String get uiea0dd92d =>
      'Activa excepciones de preferencias por amigo o por dispositivo.';

  @override
  String get ui2eed3132 => 'Excepciones por amigo';

  @override
  String get ui99605347 => 'Permite reglas de notificación por contacto.';

  @override
  String get ui25d3a27d => 'Gestionar reglas de amigos';

  @override
  String ui8d39bbdf(String p0) {
    return '$p0 configuradas';
  }

  @override
  String get ui5c7cd9d8 => 'Excepciones por dispositivo';

  @override
  String get ui3e9afb6a =>
      'Permite reglas de notificación por dispositivo de destino.';

  @override
  String get ui97aa1d3 => 'Gestionar reglas de dispositivos';

  @override
  String get ui760aaee6 => 'Notificaciones activadas';

  @override
  String get ui43bcacf1 =>
      'Las notificaciones siguen desactivadas. Puedes activarlas más tarde en los ajustes del sistema.';

  @override
  String get uif66eef1d =>
      'No se pudieron guardar las preferencias de notificaciones';

  @override
  String get uid5487daf => 'Reglas de notificación de amigos';

  @override
  String get uif998f5a9 => 'Reglas de notificación de dispositivos';

  @override
  String get ui340586f3 => 'Solicitudes';

  @override
  String get uieb58d4c7 => 'Finalización';

  @override
  String get uifff00206 =>
      'Controla el descubrimiento por usuario y correo, las solicitudes y los bloqueos';

  @override
  String get uiedfc4af6 => 'Sin nombre de usuario';

  @override
  String get uia9ac1cbb => 'Encontrarme por nombre de usuario';

  @override
  String get uia70e3092 =>
      'Pueden encontrar tu cuenta por el inicio de tu nombre de usuario. Esto no cambia la visibilidad en la búsqueda por correo.';

  @override
  String get ui1ac70285 => 'Aceptar nuevas solicitudes de amistad';

  @override
  String get ui432b5f5c =>
      'Desactívalo para dejar de recibir solicitudes nuevas desde Buscar personas y QR.';

  @override
  String get ui21e3bb05 => 'Mostrar mi estado en línea';

  @override
  String get ui9e3aa962 =>
      'Desactívalo para aparecer desconectado ante tus amigos mientras usas Zap.';

  @override
  String get ui987c7d5f => 'Desbloquear';

  @override
  String get ui1ed50feb => 'Todos los archivos';

  @override
  String get ui277ef7e2 => '¿Descartar los archivos seleccionados?';

  @override
  String get uifbcf46f0 =>
      'Tienes un lote de transferencia listo. Si sales ahora, se quitarán los archivos seleccionados.';

  @override
  String get ui1e706c21 => 'Descartar';

  @override
  String get uid233d38c => 'Seguir editando';

  @override
  String get ui4dce18e => 'Seleccionar archivos';

  @override
  String get ui17ec53cb => 'Imágenes';

  @override
  String get ui63609fed => 'Vídeos';

  @override
  String get ui88971439 => 'Audio';

  @override
  String get ui8fcacbf2 => 'Documentos';

  @override
  String get ui542fed8a => 'Carpetas';

  @override
  String uifee74d6e(String p0, String p1) {
    return 'Seleccionados $p0 - total $p1';
  }

  @override
  String get uib27e438d => 'Elige primero los archivos y después un destino.';

  @override
  String get uie71d1b30 => 'Archivos';

  @override
  String get uia6478e7c => 'Tamaño';

  @override
  String get ui7914d749 => 'Estimado';

  @override
  String get ui48d3f4c1 =>
      'Más rápido en la misma Wi-Fi, más lento por internet.';

  @override
  String get uif99fb30d => 'Quitar archivos no válidos';

  @override
  String get ui7c773c02 => 'No hay archivos seleccionados';

  @override
  String get uib1bca6e =>
      'Añade archivos o una carpeta para crear un lote de transferencia.';

  @override
  String get uife07306 => 'Nombre';

  @override
  String get uid155d06d => 'Tipo';

  @override
  String get uieb66e456 => 'Ruta';

  @override
  String get ui8dd31791 => 'Hecho';

  @override
  String get uib7b36609 => 'Elegir destino';

  @override
  String get uidd45c7bb => 'Añadir archivos';

  @override
  String get uiee6f9829 => 'Escanear un código QR en su lugar';

  @override
  String get uiee58d1e6 => 'Archivo no válido';

  @override
  String get uic554a193 => 'El tamaño del archivo no es válido.';

  @override
  String get uif1892a1a => 'Archivo demasiado grande';

  @override
  String ui3ee793bb(String p0) {
    return 'El tamaño máximo es $p0 GB.';
  }

  @override
  String get ui625e6b4b => 'No se puede enviar desde este dispositivo';

  @override
  String get ui15fdc3ba =>
      'Este dispositivo no puede hacer conexiones directas. Actualiza Zap o envía desde otro dispositivo.';

  @override
  String get uia7785792 => 'Se requiere amistad';

  @override
  String get uif572bb6b => 'Solo puedes enviar archivos a amigos.';

  @override
  String get ui1ad8fd82 => 'Lote demasiado grande';

  @override
  String uif1a39bc(String p0) {
    return 'El tamaño total supera los $p0 GB.';
  }

  @override
  String get uiad344b0c => 'Tu amigo parece desconectado';

  @override
  String ui6683a89c(String p0) {
    return '$p0 parece desconectado. ¿Enviar la solicitud de todos modos?';
  }

  @override
  String get ui95b82514 => 'Enviar de todos modos';

  @override
  String get ui81d492e6 => 'Límite alcanzado';

  @override
  String ui2bdd8816(String p0, String p1, String p2) {
    return 'Puedes enviar hasta $p0 solicitud(es) cada $p1 al mismo destinatario. Inténtalo de nuevo en $p2.';
  }

  @override
  String ui4ef954ed(String p0) {
    return '$p0 transferencia(s) en cola';
  }

  @override
  String get ui6fb649ee =>
      'No se pudo iniciar la transferencia. Inténtalo de nuevo.';

  @override
  String get uie3cc5c0a => 'Quitado de la cola';

  @override
  String get uifc966021 => 'Dispositivo no listo';

  @override
  String get uiae9f3da4 => 'Inténtalo de nuevo en un momento.';

  @override
  String get ui9021f278 => 'Esperando la conexión del remitente…';

  @override
  String get ui92243173 => 'Transferencia aceptada';

  @override
  String get ui6c1f346c => 'Solicitud ya gestionada';

  @override
  String get ui4896335f => 'Otro dispositivo la aceptó o la rechazó.';

  @override
  String get ui14d643a6 => 'Error al aceptar';

  @override
  String get uiae4bc148 => 'Abre Zap e intenta aceptar de nuevo en un momento.';

  @override
  String get ui9b539395 => 'Transferencia completada.';

  @override
  String get ui7c1c51d0 => 'El remitente detuvo la transferencia.';

  @override
  String get ui878b22e0 =>
      'Se agotó el tiempo esperando el progreso del remitente.';

  @override
  String get uicdb373ba =>
      'Permiso denegado al leer el progreso del remitente.';

  @override
  String get ui7128e835 => 'No se pudo leer el progreso del remitente.';

  @override
  String ui8abd0241(String p0) {
    return 'Recibiendo de $p0';
  }

  @override
  String get ui38a50b10 => 'Usando tus ajustes de recepción guardados.';

  @override
  String get ui1aeb17a2 => 'Archivos entrantes';

  @override
  String get uiaf565765 => 'Archivo entrante';

  @override
  String get ui708f6d67 => 'No hay suficiente almacenamiento';

  @override
  String get ui9a8f1dc1 => 'Elige otra carpeta e inténtalo de nuevo.';

  @override
  String get ui7b9999aa => 'Toca Reintentar para seguir enviando.';

  @override
  String get uie8a961bd => 'Los archivos originales ya no están disponibles.';

  @override
  String get ui18c6da5f =>
      'Los archivos que faltaban se quitaron de este reintento.';

  @override
  String get ui8036af59 => 'Reintentar';

  @override
  String get ui34a5f472 => 'Esperando aceptación…';

  @override
  String get uif5910557 => 'Enviar de nuevo';

  @override
  String get ui8d95e2ad => 'Reintentar lote';

  @override
  String get uia884d27c => 'Falló la solicitud de transferencia';

  @override
  String get ui3688ca7f => 'Toca Cancelar para detener';

  @override
  String get ui6437cb8b => 'Reintentar conexión';

  @override
  String get uie182a7a6 => 'La conexión directa está abierta.';

  @override
  String get ui5bfa2ae0 => 'El destinatario confirmó que guardó el archivo.';

  @override
  String ui93faae63(String p0) {
    return 'Cancelado por $p0.';
  }

  @override
  String get ui7cbb7401 => 'Transferencia cancelada.';

  @override
  String get ui9b839d1 =>
      'Permiso denegado al comprobar el estado de la solicitud.';

  @override
  String get ui1bae747e =>
      'La solicitud de transferencia ya no está disponible';

  @override
  String get ui61753079 => 'El destinatario no aceptó la transferencia.';

  @override
  String get ui3434c2ff => 'Tu amigo no aceptó la transferencia.';

  @override
  String get ui3e21cc4b => 'Tu amigo no aceptó la transferencia';

  @override
  String get uia9b0c64 => 'Cancelado por ti.';

  @override
  String get uidc1b10a2 => 'Cancelado por ti';

  @override
  String get ui35eb80b5 => 'Transferencia cancelada';

  @override
  String get uif93b3e8e =>
      'Se agotó el tiempo de conexión. Inténtalo de nuevo.';

  @override
  String get uidf515d7 => '¿Cancelar la transferencia?';

  @override
  String uib454ab75(String p0) {
    return 'Esto detendrá $p0 y terminará la sesión actual.';
  }

  @override
  String get ui8228f82b => 'Mantener transferencia';

  @override
  String get ui5f355512 => 'Cancelar transferencia';

  @override
  String get ui6d23bbbc => 'Deteniendo la transferencia…';

  @override
  String get uib6e11c0e => 'Archivo recibido';

  @override
  String get ui538b10e9 => 'Abrir';

  @override
  String get ui63890d31 => 'Mostrar en la carpeta';

  @override
  String get uia130993f => 'Hay otra transferencia en curso';

  @override
  String get ui17da6d71 =>
      'Termina la transferencia actual e inténtalo de nuevo.';

  @override
  String ui10380094(String p0) {
    return 'Sesión actual: $p0';
  }

  @override
  String get ui3f5decad => 'Archivo e historial eliminados';

  @override
  String get uifd4a0565 => 'Quitado del historial';

  @override
  String get uia8594442 => 'El archivo ya no está disponible';

  @override
  String get uibd78d3a1 => 'Abrir no está disponible en esta plataforma';

  @override
  String get ui7607c754 => 'Mostrar no está disponible en esta plataforma';

  @override
  String uie369b5f1(String p0) {
    return 'El dispositivo \"$p0\" se reconectó. Reanudando la transferencia fallida…';
  }

  @override
  String ui9dd9e17a(String p0) {
    return 'Tu amigo \"$p0\" está en línea. Reanudando la transferencia fallida…';
  }

  @override
  String get ui9ed8952 => 'Los archivos seleccionados ya no están disponibles';

  @override
  String uic2540667(String p0) {
    return '$p0 archivos preparados para reenviar';
  }

  @override
  String get uifed724f6 => 'Archivo listo. Elige un destino para enviarlo.';

  @override
  String get uiba26331a => 'El lote ya no está disponible';

  @override
  String get uic658d87d => 'Los archivos ya no están disponibles';

  @override
  String ui56056156(String p0) {
    return 'Enviando de nuevo a $p0…';
  }

  @override
  String ui9a89f696(String p0) {
    return '$p0 archivos';
  }

  @override
  String get uia2a24532 => 'Detalles del archivo y la transferencia';

  @override
  String get uic6ad2d39 => 'Información del archivo';

  @override
  String get ui84aecf35 => 'Estado en el disco';

  @override
  String get ui789c166c => 'Disponible localmente';

  @override
  String get ui21b18e23 => 'No está en el dispositivo';

  @override
  String get uifd6a4df1 => 'Ruta de almacenamiento';

  @override
  String get ui8f1204 => 'Información de la transferencia';

  @override
  String get ui61fefc0a => 'Dirección';

  @override
  String get ui1e9b3a8b => 'Archivo enviado';

  @override
  String get uifb1b510 => 'Archivo recibido';

  @override
  String get ui3d8e8284 => 'Otra parte';

  @override
  String get ui282db3b3 => 'Completado el';

  @override
  String get ui6ed44af3 => 'Ruta de transferencia';

  @override
  String get uic2fe21db => 'Seguridad';

  @override
  String get ui5a874e8 => 'Cifrado de extremo a extremo';

  @override
  String get uic01ba290 => 'Conexión estándar';

  @override
  String get uibd385078 => 'Copiado al portapapeles';

  @override
  String get uiaf6bd13a => 'Reanudar al reconectar';

  @override
  String get ui53557dd =>
      'Inicia la transferencia automáticamente cuando el otro dispositivo esté en línea';

  @override
  String get ui210d68ec => 'Compartir comprobante';

  @override
  String get ui2514b55c => 'Reenviar archivo';

  @override
  String get ui74b93237 => 'Comprobante exportado correctamente';

  @override
  String get ui2094b3ad => 'No se pudo exportar el comprobante';

  @override
  String get ui500bcacd => 'La ruta del archivo no es válida';

  @override
  String get ui1acb7a85 => 'No se pudo abrir el archivo';

  @override
  String get ui8d6d2c2f => 'Error al abrir el archivo';

  @override
  String get ui59caa9be => 'No se pudo compartir el archivo';

  @override
  String get ui3e890e04 => 'Abrir en…';

  @override
  String get ui4f856dd8 => 'Compartir';

  @override
  String get uiec24245 => 'Detalles';

  @override
  String get uie3e47f => 'El archivo ya no existe en el disco';

  @override
  String get uiff50eb3 => 'Vista previa no compatible con este tipo de archivo';

  @override
  String get ui7beee351 => 'Eliminar archivos';

  @override
  String ui91b42fd0(String p0) {
    return '$p0 transferencias seleccionadas se eliminarán definitivamente de este dispositivo y del historial.';
  }

  @override
  String get ui5797ea6a => 'Eliminar';

  @override
  String get uie7409664 => 'Aún no hay transferencias';

  @override
  String get uie7ed6381 =>
      'Las transferencias completadas, fallidas, caducadas y canceladas aparecerán aquí para que puedas abrirlas, reenviarlas y recuperarlas rápidamente.';

  @override
  String get ui3f5279c5 => 'Datos';

  @override
  String get ui9c85df05 => 'Abrir archivo';

  @override
  String get ui136a35ae => 'Ver detalles';

  @override
  String get uib26d54ce => 'Seleccionar / Acción en bloque';

  @override
  String get ui5f9ef9c3 => 'Quitar del historial';

  @override
  String get uicc200e59 => 'Desconocido';

  @override
  String get uif333e253 => 'Cifrado';

  @override
  String get ui7d96597f => 'Historial';

  @override
  String uic25fc0d8(String p0, String p1, String p2) {
    return '$p0 transferencias  •  $p1 enviadas  •  $p2 de volumen';
  }

  @override
  String get ui3813826e => 'Borrar historial';

  @override
  String get uic8612678 => 'Eliminar archivo';

  @override
  String uiea033631(String p0) {
    return '\"$p0\" se eliminará definitivamente de este dispositivo y del historial.';
  }

  @override
  String get uid485938d => 'Abrir con…';

  @override
  String get ui1236df3e => 'Compartir archivo';

  @override
  String get ui38781f66 => 'Reenviar lote';

  @override
  String get ui121c8c1e => 'Reenviar';

  @override
  String get ui5d8d5261 =>
      'Aceptado automáticamente por dispositivo de confianza';

  @override
  String uid2ed9494(String p0) {
    return 'Guardando en $p0';
  }

  @override
  String uiddec938b(String p0) {
    return 'Descargando $p0…';
  }

  @override
  String get ui7348bc60 =>
      'Preparando el dispositivo seleccionado para recibir automáticamente.';

  @override
  String get ui1c278f46 =>
      'El dispositivo destinatario confirmó que guardó el archivo.';

  @override
  String get uibf2605b5 =>
      'El dispositivo destinatario no se conectó a tiempo.';

  @override
  String get ui7ecf7d6a => 'Tiempo de conexión agotado';

  @override
  String get ui9d6aad16 => 'Revisa tu red e inténtalo de nuevo.';

  @override
  String get ui57610f00 => 'No se pudo cancelar la transferencia';

  @override
  String get ui7a27ff7d => 'Escanear código';

  @override
  String get ui912a6556 => 'Introducir código';

  @override
  String get ui5d7875 => 'Código o enlace de conexión';

  @override
  String get uidb89a899 => 'Conectar';

  @override
  String ui69e2109a(String p0) {
    return 'Enviando a $p0';
  }

  @override
  String get ui213e90fa => 'Intentar de nuevo';

  @override
  String get ui14f08730 => 'Código manual';

  @override
  String get ui87f62cb7 => 'Comprobando…';

  @override
  String get uicc19f4c0 => 'Mi código';

  @override
  String get ui9662f8e6 => 'Enlace copiado al portapapeles';

  @override
  String get uia15f37e4 => 'Copiar enlace de conexión';

  @override
  String get ui8aa23e3f => 'Ocultar detalles';

  @override
  String get uidc152062 => 'Mostrar detalles';

  @override
  String get ui81adfaaa => 'Código de conexión copiado';

  @override
  String get ui26237259 =>
      'El código de conexión debe empezar por \"Zap://connect\"';

  @override
  String get uia726bd10 => 'Formato de código de conexión no válido';

  @override
  String get uid1dcc966 =>
      'Al código de conexión le falta información necesaria';

  @override
  String get ui1db070cf =>
      'Al código de conexión le falta la información del usuario. Pega el enlace completo.';

  @override
  String uifeb00abc(String p0) {
    return 'Conectando con $p0…';
  }

  @override
  String get uidfbac333 =>
      'El dispositivo aún no está registrado. Inténtalo de nuevo en un momento.';

  @override
  String get ui91379574 => 'Debes iniciar sesión para conectar';

  @override
  String get ui70048249 => 'No se pudo procesar el código de conexión';

  @override
  String get uic5358468 => 'Escanear código QR';

  @override
  String get uida059c79 => 'Apunta la cámara a un código QR de Zap';

  @override
  String ui330fe8a5(String p0) {
    return '¿Enviar a $p0?';
  }

  @override
  String get ui86b3c8a8 =>
      'Comprueba el nombre en el otro dispositivo antes de enviar.';

  @override
  String get ui65293d55 => 'Conexión manual';

  @override
  String get uia16fe8e4 =>
      'El escaneo QR no está disponible en esta plataforma. Introduce el código de conexión manualmente:';

  @override
  String get uicbc2fe2 => 'Código de conexión';

  @override
  String get uief97074d => 'Zap://connect?id=...';

  @override
  String get ui659f8cca => 'Se necesita permiso de cámara';

  @override
  String get uid014e1bd =>
      'El acceso a la cámara está bloqueado en los ajustes del sistema. Abre Ajustes para activarlo o introduce el código de conexión manualmente.';

  @override
  String get uic55522fc =>
      'Se necesita acceso a la cámara para escanear códigos QR. Abre Ajustes para activarlo o introduce el código de conexión manualmente.';

  @override
  String get ui1336b4d6 => 'Abrir ajustes';

  @override
  String get ui34462 => 'Introducir manualmente';

  @override
  String get uif96641ba =>
      'Selecciona primero los archivos que quieres compartir';

  @override
  String get ui79b86482 => 'Seleccionar dispositivo cercano';

  @override
  String get ui14c7dcec => 'Sesión iniciada con tu cuenta';

  @override
  String ui5f6451c1(String p0) {
    return 'Dispositivo $p0';
  }

  @override
  String get uiad97af38 => 'Esperando la conexión activa.';

  @override
  String get uidb6dc985 => 'Lote cancelado por el usuario.';

  @override
  String ui24e3c7be(String p0) {
    return 'Se omitió un archivo ilegible: $p0';
  }

  @override
  String get uif5dcb0bb => 'Seleccionar amigo';

  @override
  String get ui6d441aba => 'Conexión local no disponible';

  @override
  String get ui9620257b =>
      'Selecciona un dispositivo cercano en la misma Wi-Fi o punto de acceso, o elige Internet.';

  @override
  String ui6e664a47(String p0) {
    return 'No se encontró ningún usuario con el correo $p0';
  }

  @override
  String get ui567eaecc => 'El destinatario rechazó la transferencia.';

  @override
  String get ui5717ee8e =>
      'A la solicitud aceptada le falta el dispositivo de destino.';

  @override
  String get ui28765aea => 'No hay respuesta del destinatario.';

  @override
  String get uie1be7ddb => 'Aquí no se admiten carpetas';

  @override
  String get uia55cd584 =>
      'La selección de carpetas está disponible en las versiones para móvil y escritorio.';

  @override
  String get ui52b8bfaa => 'La carpeta está vacía';

  @override
  String get uiaa3f8ce0 =>
      'Elige una carpeta que contenga archivos para compartir.';

  @override
  String get ui58742b43 => 'Carpeta añadida';

  @override
  String uiec8c7db2(String p0, String p1) {
    return '$p0 archivos añadidos desde $p1.';
  }

  @override
  String uicc0eb1a(String p0) {
    return '$p0 archivos duplicados omitidos';
  }

  @override
  String get ui835808fb => 'Transferencia iniciada';

  @override
  String ui856d5122(String p0, String p1) {
    return '$p0 archivos en cola para $p1.';
  }

  @override
  String get ui300cf4c9 =>
      'Conecta ambos dispositivos a la misma Wi-Fi o punto de acceso, o elige Internet.';

  @override
  String get uibdb86db1 => 'Elige archivos primero';

  @override
  String get ui1d90bf8e =>
      'Elige uno o más archivos antes de seleccionar un destino.';

  @override
  String get ui894da8a3 => 'Debes iniciar sesión para enviar archivos';

  @override
  String get uiee3b7825 => 'El reenvío reciente no está disponible aquí';

  @override
  String get ui7898aac4 =>
      'Usa el selector normal para elegir archivos en el navegador.';

  @override
  String get uie6036a04 => 'El último archivo ya no está disponible';

  @override
  String ui4757389d(String p0) {
    return 'Elige otro archivo para enviar a $p0.';
  }

  @override
  String get uie70470ef =>
      'Elige un dispositivo en la misma Wi-Fi o punto de acceso, o usa Internet.';

  @override
  String get ui8aca607b => 'Aceptado en este dispositivo.';

  @override
  String get uid365c52f => 'Esperando conexión…';

  @override
  String get uia83cf3e4 => 'Inicio de sesión obligatorio';

  @override
  String get uifc27d663 => 'Inicia sesión antes de enviar archivos.';

  @override
  String get ui141b4d41 => 'Verifica primero tu correo';

  @override
  String get ui82ed0536 =>
      'Revisa tu bandeja de entrada, verifica tu cuenta y vuelve a intentarlo.';

  @override
  String get uic66ecba3 =>
      'Expulsada: se alcanzó el máximo de transferencias remotas activas.';

  @override
  String get ui9710b1e6 => 'Transferencia expulsada';

  @override
  String ui222d636a(String p0) {
    return 'Se alcanzó el límite de $p0 transferencias remotas activas. Se canceló la transferencia más antigua.';
  }

  @override
  String get uia20e7220 => 'Solicitud de archivo entrante';

  @override
  String get ui9396bdf6 => 'Guardando en la carpeta que elegiste.';

  @override
  String uif03a7352(String p0) {
    return 'Esto detendrá $p0 y eliminará la conexión actual.';
  }

  @override
  String get ui7a1a59cc => 'Enviar a';

  @override
  String get ui792e2160 => 'Elige un destinatario y después los archivos.';

  @override
  String ui31d6d95d(String p0) {
    return 'Elige un destinatario para $p0.';
  }

  @override
  String get uic627bfbe => 'Cambiar archivos';

  @override
  String get ui95bc003f => 'Buscar destinatarios';

  @override
  String get ui301a1bca => 'Cerca';

  @override
  String get ui17b9f9c => 'Mis dispositivos';

  @override
  String get ui2db80312 => 'Recepción Wi-Fi directa no disponible';

  @override
  String get uif71092f2 =>
      'Este dispositivo no pudo iniciar su servidor de transferencia local, así que otros dispositivos no pueden enviarle archivos directamente por Wi-Fi. Las transferencias por internet siguen funcionando.';

  @override
  String get uid740be84 => 'Ruta: socket LAN';

  @override
  String get ui44cad7a6 => 'Guardado en este dispositivo por LAN.';

  @override
  String get uif9663874 => 'Omitido porque el archivo ya existe.';

  @override
  String get ui2b5d3fd5 => 'Guardado en el dispositivo destinatario por LAN.';

  @override
  String ui32ab404a(String p0) {
    return 'Falló la transferencia LAN: $p0';
  }

  @override
  String ui927195cc(String p0) {
    return 'Ruta: socket LAN | $p0';
  }

  @override
  String uif0a4409(String p0, String p1) {
    return 'Ruta: socket LAN | $p0 | $p1';
  }

  @override
  String get ui9dadb872 => 'Ruta: Cerca nativo';

  @override
  String get ui5e6f1bf1 =>
      'Guardado en este dispositivo mediante Cerca nativo.';

  @override
  String get ui2a951d42 => 'Archivo cercano entrante';

  @override
  String get ui48eddaf4 =>
      'El destinatario rechazó la transferencia Cerca nativa.';

  @override
  String get ui69cd4420 => 'Vuelve a iniciar sesión para usar Cerca.';

  @override
  String get ui54878ff8 =>
      'Cerca necesita que este dispositivo termine de registrarse.';

  @override
  String get uif36a7f67 => 'Cerca no pudo iniciarse. Inténtalo de nuevo.';

  @override
  String uic06fb671(String p0) {
    return 'Visible en Cerca durante $p0';
  }

  @override
  String uib026ff84(String p0) {
    return 'Cerca no pudo iniciarse. $p0';
  }

  @override
  String get uif0447a17 =>
      'Conéctate a la misma Wi-Fi o punto de acceso para usar Compartir local.';

  @override
  String get uic52d5021 => 'Cerca está listo.';

  @override
  String get ui3b79aa8 => 'Cancelado por el receptor.';

  @override
  String get ui1a22b397 =>
      'Toca Reintentar para continuar en la misma red local.';

  @override
  String get ui584b2813 => 'Verificar dispositivo cercano';

  @override
  String get uie526e4a9 => 'El código coincide';

  @override
  String get uiaef49b77 => 'La sesión de Cerca caducó';

  @override
  String get ui1172895a => 'Abre Compartir cerca e inténtalo de nuevo.';

  @override
  String get uibff05de0 => 'Cerca no disponible';

  @override
  String get ui7dd1497a => 'Se rechazó la transferencia Cerca';

  @override
  String get uic48aaa77 => '¿Cancelar la transferencia?';

  @override
  String get ui76e862a => 'Continuar';

  @override
  String get ui8f6e8163 => 'Transferencia fallida';

  @override
  String get ui8e848f3 =>
      'No se pudo leer el archivo seleccionado en esta sesión.';

  @override
  String get ui993a9730 => 'LAN';

  @override
  String get ui7bfbbbbc => 'Directa';

  @override
  String get uibeea5c62 => 'Relé';

  @override
  String get uic0cc603d => 'Equilibrado';

  @override
  String get uie7f50dc1 => 'Optimizado para LAN';

  @override
  String get ui55e92233 => 'Optimizado para relé';

  @override
  String get uibecb56cc =>
      'Revisa la transferencia en este dispositivo para continuar.';

  @override
  String get ui8061cac0 => 'Transferencia entrante';

  @override
  String ui66888157(String p0) {
    return '$p0 está listo para revisar.';
  }

  @override
  String get uieaf9dad1 => 'Solo conexiones directas';

  @override
  String get uia966d0f0 =>
      'Los servidores relé no están accesibles ahora. Las transferencias usarán conexiones directas y pueden fallar en redes restrictivas.';

  @override
  String uid66e00f2(String p0) {
    return 'Acción necesaria: revisa $p0';
  }

  @override
  String ui75655f13(String p0) {
    return '$p0 quiere enviarte un archivo';
  }

  @override
  String get ui7f9bd4c => 'No se pudo recibir este archivo';

  @override
  String get uia62c1875 => 'No se pudo enviar este archivo';

  @override
  String get uia4392345 => 'Recibiendo';

  @override
  String get ui83fd00e9 => 'Enviando';

  @override
  String get uie84a8faf => 'Entregado';

  @override
  String get uiffb5b7dd => 'Esperando a que el destinatario lo guarde';

  @override
  String get ui4d2c3701 => 'Te avisa cuando alguien quiere enviarte archivos';

  @override
  String get ui5be345b4 => 'Muestra los archivos mientras se envían o reciben';

  @override
  String get ui1d2c3b8b => 'Transferencias finalizadas';

  @override
  String get uif92c11a3 => 'Te avisa cuando una transferencia termina o falla';

  @override
  String get uiae17e2d0 => 'Actualizaciones de transferencia en vivo';

  @override
  String get ui9d70a4 =>
      'Muestra las transferencias activas como actualización en vivo en la barra de estado';

  @override
  String get ui4f5a851d => 'Transferencias en segundo plano';

  @override
  String get ui8cc7feb0 =>
      'Mantiene las transferencias activas mientras Zap está en segundo plano';

  @override
  String get ui682e977 => 'Otras actualizaciones';

  @override
  String get uid5e1cfac => 'Otras notificaciones de Zap';

  @override
  String get ui3ecdc898 => 'Transferencia en curso';

  @override
  String get uid63ab2d5 =>
      'Manteniendo tu transferencia activa en segundo plano';

  @override
  String get ui9ddc09b => 'Guardado en este dispositivo';

  @override
  String get uib3eed218 => 'Guardado en el dispositivo destinatario';

  @override
  String get ui7d00138b => 'Transferencia activa en este dispositivo';

  @override
  String get uie51a102 => 'Transferencia activa al destinatario';

  @override
  String get ui8877d311 => 'Abre Zap para ver esta actualización';

  @override
  String ui76965f17(String p0, String p1) {
    return '$p0 quiere enviarte \"$p1\"';
  }

  @override
  String get ui2ac7a3f9 => 'Preparando la recepción';

  @override
  String get uif74cf0e => 'Preparando la transferencia';

  @override
  String get uic9854ac => 'Transferencia rechazada';

  @override
  String get uidb2a1cea => 'No se pudo aceptar la transferencia';

  @override
  String get uif7b0257e => 'No se pudo rechazar la transferencia';

  @override
  String get ui4f748fdf => 'Solicitud de transferencia';

  @override
  String get ui183bdd3 =>
      'Abre Zap para terminar de aceptar esta transferencia.';

  @override
  String get ui85d95242 => 'Abre Zap para terminar de rechazar esta solicitud.';

  @override
  String get uicc29904e =>
      'No se pudo abrir la app a tiempo. Intenta compartir de nuevo.';

  @override
  String get uic5e1f8b =>
      'Wi-Fi directo no disponible: usando la ruta por internet';

  @override
  String get ui126befb6 => 'Auto';

  @override
  String get ui8570d5 => 'Forzar directa';

  @override
  String get uid8ab261d => 'Forzar relé';

  @override
  String get ui7a9b0017 => 'Conservar ambos';

  @override
  String get ui60d134c0 => 'Reemplazar existente';

  @override
  String get ui75072687 => 'Omitir duplicado';

  @override
  String get ui3d54363b => 'Conexión autenticada lista.';

  @override
  String get uie030dc74 => 'Se agotó el tiempo de la prueba.';

  @override
  String get ui9dd9ee2a =>
      'La subida LAN falló después de iniciar la transferencia';

  @override
  String get ui28b223a8 => 'Local';

  @override
  String get uida0f373 => 'Remoto';

  @override
  String get ui96668938 => 'Prefiere una conexión local; si no, usa internet.';

  @override
  String get ui328845a1 =>
      'Usa la misma Wi-Fi o punto de acceso. Sin recurrir a internet.';

  @override
  String get ui2ea7ce3d =>
      'Usa una conexión a internet para llegar a otro dispositivo.';

  @override
  String ui9cbdb4d(String p0, String p1) {
    return 'No se pudo enviar \"$p0\" a $p1';
  }

  @override
  String ui77b9c131(String p0, String p1) {
    return 'No se pudo recibir \"$p0\" de $p1';
  }

  @override
  String get ui3352afdc => 'Pendiente';

  @override
  String get ui383a8dc6 => 'Esperando aceptación';

  @override
  String get ui41d09a60 => 'Aceptada';

  @override
  String get ui30e84ec7 => 'Conectando';

  @override
  String get uiabc58ffc => 'Transfiriendo';

  @override
  String get uif47b555d => 'Recuperando';

  @override
  String get uiec88aab2 => 'Completada';

  @override
  String get ui5579c3d4 => 'Fallida';

  @override
  String get uia62b09bc => 'Cancelada';

  @override
  String get ui478d190e => 'Sin verificar';

  @override
  String get uic89721e5 => 'Verificado';

  @override
  String get uicfc2598b => 'Verificación fallida';

  @override
  String get uife5bd142 => 'Verificación omitida';

  @override
  String get uif7f62b49 => 'Más tarde';

  @override
  String get ui8614a9ee => 'Activar';

  @override
  String get ui2e823442 => 'Recibir';

  @override
  String get uic4e23f84 => 'Mostrar código QR';

  @override
  String get ui3bc0e3b7 => 'Escanea para conectar';

  @override
  String get ui3dd0a1d9 =>
      'Elige un archivo y envíalo a otro dispositivo de tu cuenta.';

  @override
  String get uie13c6bd0 =>
      'Escanea primero y elige archivos solo cuando se encuentre un dispositivo.';

  @override
  String get uic0a8e29e => 'Elige un archivo y envíalo a uno de tus contactos.';

  @override
  String get ui2fce5efe =>
      'Deja que tus propios dispositivos escaneen y se conecten rápidamente.';

  @override
  String get ui90344cd2 => 'Recepción cercana detenida';

  @override
  String get uib3e104e6 => 'Este dispositivo ya no es visible en la red local.';

  @override
  String get uid9b1545a => 'Recepción cercana activada';

  @override
  String get uidb25d2e4 =>
      'Este dispositivo es visible en la misma red local durante 15 minutos.';

  @override
  String get ui37c9f0fa => 'Usar internet';

  @override
  String get ui6a7bbb34 => 'Añadir amigo';

  @override
  String get uiaff0c27f => 'Opciones de conexión';

  @override
  String get uiafa6c0a3 => 'Buscar de nuevo';

  @override
  String get uib46dd872 => 'No se pudo previsualizar este contenido.';

  @override
  String get ui658f3664 => 'Copiar';

  @override
  String get ui173a8def => 'Abrir enlace';

  @override
  String get ui1ecc4ef9 => 'No se pudo abrir este enlace.';

  @override
  String get ui6d2a6275 =>
      'Tu borrador actual se reemplazará por este texto o enlace.';

  @override
  String get uiff76963e =>
      'No se pudo preparar este contenido. Inténtalo de nuevo.';

  @override
  String get ui8cffd9d1 => 'Texto o enlace HTTP/HTTPS';

  @override
  String get uif2d8afbf => 'Elegir destinatario';

  @override
  String get ui98bfff6f => 'Preparando';

  @override
  String get uic9450e48 => 'Esperando';

  @override
  String get ui299ee3d4 => 'Verificando';

  @override
  String get uied8ccc73 => 'Preparando canal seguro';

  @override
  String get ui4a737cc6 => 'Esperando la confirmación del otro dispositivo';

  @override
  String get uib0a79728 => 'Moviendo archivos';

  @override
  String get uic9bf778 => 'Comprobando la integridad';

  @override
  String get ui6dc68a8b => 'Comprobante disponible en el Historial';

  @override
  String get ui675d458e => 'Reintenta desde los botones de acción';

  @override
  String get ui5207cfce => 'Reanuda o reenvía desde el Historial';

  @override
  String get ui59ec076 => 'Se necesita una actualización para continuar.';

  @override
  String get ui5edca568 => 'La app está actualizada.';

  @override
  String get ui40c424d6 =>
      'El estado de actualización de la app aún no se ha cargado.';

  @override
  String get ui27b05f68 => 'Buscando actualizaciones';

  @override
  String get ui825b7695 => 'Actualización obligatoria';

  @override
  String get uibbbbda26 => 'Reiniciar para actualizar';

  @override
  String get ui676409df => 'Actualización disponible';

  @override
  String get ui889579c => 'No se pudo iniciar la actualización';

  @override
  String uib883fc60(String p0) {
    return 'Falló la función en la nube (HTTP $p0)';
  }

  @override
  String get ui4941342a =>
      'Se agotó el tiempo de la operación. Revisa la conexión e inténtalo de nuevo.';

  @override
  String get uia7c8539 =>
      'Red no disponible. Vuelve a conectarte e inténtalo de nuevo.';

  @override
  String get ui20fb27c9 =>
      'Falló el acceso al almacenamiento. Comprueba la disponibilidad del archivo y los permisos.';

  @override
  String get ui79280c61 =>
      'Se necesita un permiso para continuar. Actualiza los ajustes de acceso.';

  @override
  String get ui7fc42596 =>
      'El servicio no está disponible temporalmente. Inténtalo de nuevo en breve.';

  @override
  String get ui73a78f5c =>
      'Acceso denegado. Comprueba los permisos de la cuenta e inténtalo de nuevo.';

  @override
  String get ui4877bc61 =>
      'La autenticación caducó. Vuelve a iniciar sesión e inténtalo de nuevo.';

  @override
  String get uib61a81f9 =>
      'No se puede contactar con el servicio. Revisa la conexión e inténtalo de nuevo.';

  @override
  String get uibaf32f26 =>
      'El servicio no está disponible ahora. Inténtalo de nuevo en un momento.';

  @override
  String get uib3e407d5 =>
      'Se detectó un problema de red. Revisa la conexión e inténtalo de nuevo.';

  @override
  String get ui6a8b7280 =>
      'El servicio no está disponible en este momento. Inténtalo de nuevo en breve.';

  @override
  String get ui4670fe76 =>
      'Entrada no válida o datos no compatibles. Compruébalo e inténtalo de nuevo.';

  @override
  String get uif7eb6dc4 => 'Tiempo agotado';

  @override
  String get uiddf203fe =>
      'Las actualizaciones no están disponibles en esta versión.';

  @override
  String get ui23ca2c1c =>
      'Usa una versión de lanzamiento de Shorebird para probar las actualizaciones en la app.';

  @override
  String get uia96577a4 => 'La app ya está actualizada.';

  @override
  String get uib37ba663 => 'Actualización disponible.';

  @override
  String get ui2ea337a6 =>
      'Shorebird aún no expone el tamaño del parche ni el progreso de descarga.';

  @override
  String get ui429ca228 => 'Actualización descargada correctamente.';

  @override
  String ui4f0090fc(String p0) {
    return 'El parche $p0 está listo y se aplicará tras reiniciar.';
  }

  @override
  String get uia7fb6121 => 'Reinicia la app para aplicar el parche descargado.';

  @override
  String get uibe6379ec =>
      'Hay una actualización descargada esperando a aplicarse.';

  @override
  String uidd414563(String p0) {
    return 'El parche $p0 está listo. Reinicia la app para terminar de actualizar.';
  }

  @override
  String get ui2aebbf4 => 'Reinicia la app para terminar de actualizar.';

  @override
  String get ui910d6c54 => 'Traza de la pila:';

  @override
  String get uicb4844e6 => 'Rechazar';

  @override
  String get ui744f18ca => 'Aceptar seleccionados';

  @override
  String uia8ce5bdf(String p0) {
    return 'Espacio libre: $p0';
  }

  @override
  String get ui539307de => 'Descargas';

  @override
  String get uif8f3c436 => 'Otros archivos';

  @override
  String get ui6749c5ea => 'Escribe algún texto o un enlace.';

  @override
  String get ui403528f5 => 'El texto debe ocupar 64 KiB o menos.';

  @override
  String get uibafcdd26 => 'Introduce un enlace HTTP o HTTPS válido.';

  @override
  String get ui93a27e55 => 'Error al restablecer';

  @override
  String get ui743c7de0 => 'Inténtalo de nuevo.';

  @override
  String get uib62966b7 => 'Error al iniciar sesión';

  @override
  String get uibb5088ab => 'Error al reenviar';

  @override
  String get ui5a5fd5d => 'Inténtalo de nuevo pronto.';

  @override
  String get ui6dc44571 => 'Error al actualizar';

  @override
  String get uicd97d886 => 'Error al registrarse';

  @override
  String get uia57007d7 => 'No se pudo actualizar el nombre';

  @override
  String get uia636709e => 'No se pudieron enviar los registros';

  @override
  String get uiddf4f36b =>
      'Comprueba el acceso al almacenamiento e inténtalo de nuevo.';

  @override
  String get ui68939bad => 'No se pudieron borrar los registros';

  @override
  String get ui96b112a1 => 'No se pudieron actualizar los ajustes';

  @override
  String get uif74b459a => 'No se pudo desbloquear al usuario';

  @override
  String get ui433d7a46 => 'No se pudo aceptar la solicitud de transferencia.';

  @override
  String get uidab04c8e => 'Intenta cancelar de nuevo.';

  @override
  String get ui111d6118 => 'No se pudo borrar el historial';

  @override
  String get uid85891e0 => 'No se pudo quitar el elemento';

  @override
  String get ui37b532df => 'No se pudo preparar el reenvío';

  @override
  String get ui659e4021 =>
      'Comprueba la disponibilidad de los archivos e inténtalo de nuevo.';

  @override
  String get ui9a1e579f => 'Falló la transferencia remota';

  @override
  String get ui43abdc9 =>
      'Revisa la conexión y la disponibilidad del destino, e inténtalo de nuevo.';

  @override
  String get ui4593fae8 => 'No se pudo encontrar al usuario';

  @override
  String get ui6631dde3 =>
      'Revisa el correo y la conexión, e inténtalo de nuevo.';

  @override
  String get ui91d68789 => 'No se pudieron elegir los archivos';

  @override
  String get ui2194336e =>
      'Comprueba el acceso al almacenamiento e inténtalo de nuevo.';

  @override
  String get ui939972b6 => 'No se pudo elegir la carpeta';

  @override
  String get uif99572e0 =>
      'Comprueba los permisos de acceso a la carpeta e inténtalo de nuevo.';

  @override
  String get ui6e13cbcb => 'Revisa la conexión e intenta enviarlo de nuevo.';

  @override
  String get uiff9fd14e =>
      'Comprueba la disponibilidad del destinatario e inténtalo de nuevo.';

  @override
  String get ui5f8d9a4a =>
      'No se pudo iniciar la transferencia Cerca. Inténtalo de nuevo.';

  @override
  String get uia79b77ff =>
      'No se pudo contactar con el dispositivo de destino. Inténtalo de nuevo en un momento.';

  @override
  String get ui55c5943a => 'Falló la transferencia Cerca';

  @override
  String get uiebb598e8 =>
      'Asegúrate de que ambos dispositivos estén en la misma red e inténtalo de nuevo.';

  @override
  String get ui5dd76094 =>
      'Se produjo un error inesperado. El equipo ha sido notificado.';

  @override
  String get ui14515e31 => 'Dispositivo desconocido';

  @override
  String get uicc810ae4 => 'Compartir enlace copiado';

  @override
  String get ui27e1123 => 'Compartir texto copiado';

  @override
  String get ui4b0fd830 => 'Toca × para descartar';

  @override
  String get uibbd12f21 => 'Comparte directamente entre dispositivos';

  @override
  String get uib71d4612 =>
      'Selecciona fotos, vídeos o carpetas para enviarlos directamente a dispositivos cercanos o amigos.';

  @override
  String get uicb7a044f => 'Visible para amigos';

  @override
  String get uidbaec539 => 'Oculto: toca para hacerte visible';

  @override
  String get uia9789e95 => 'Actualización de Zap';

  @override
  String get ui642d8934 => 'Buscar actualizaciones';

  @override
  String get uiedd06259 => 'Versión no disponible';

  @override
  String ui1609c444(String p0) {
    return 'Versión actual: $p0';
  }

  @override
  String get ui6f2c7466 => 'Al continuar, aceptas nuestra';

  @override
  String get ui2526541f => 'Política de privacidad';

  @override
  String get uid63843d4 => 'Transfiere a la velocidad de la luz';

  @override
  String get uic47c37c8 => 'Desconectado';

  @override
  String get uid0efcbee => 'Aceptar todas';

  @override
  String get ui60937e5e => 'Rechazar todas';

  @override
  String get uiccc53ed6 => 'Quitar de favoritos';

  @override
  String get ui7c6c19ed => 'Favorito';

  @override
  String ui75995d2b(String p0) {
    return '$p0 · Pendiente';
  }

  @override
  String get uic197c7e2 => 'Omitir';

  @override
  String get ui1742fd3e => 'MacBook Pro';

  @override
  String get ui8d5a8c84 => 'Listo para recibir';

  @override
  String get uif3e05a2c => 'Pixel 9 de Alex';

  @override
  String get ui5f1c1daf => 'Misma red Wi-Fi';

  @override
  String get uib8b931bf => 'Vacation_RAW';

  @override
  String get uiaed3c5d8 => '48 archivos · 4,8 GB';

  @override
  String get uia36eb1db => 'Project_Film_4K.mov';

  @override
  String get uifb771552 => 'ProRes · 8,2 GB';

  @override
  String get uie427b7c => 'Verificado de extremo a extremo';

  @override
  String get ui959e38be => 'Código de seguridad:';

  @override
  String get uic02ae80 => 'Las transferencias nunca salen de tu red local';

  @override
  String get ui694c5671 => '58 MB/s';

  @override
  String get uibdaa9426 => '3,2 GB de 4,5 GB';

  @override
  String get uife5eef91 => 'Quedan 18 s';

  @override
  String get uia143683f =>
      'Esto elimina definitivamente tu cuenta, tu perfil y los metadatos de tus transferencias. Escribe DELETE para desbloquear la acción final.';

  @override
  String get ui819f3fe => 'Tus datos';

  @override
  String get uib307f160 =>
      'Genera un paquete con los ajustes de tu cuenta y las estadísticas de metadatos de transferencias.';

  @override
  String uic748bef3(String p0) {
    return 'Última solicitud: $p0';
  }

  @override
  String get uib10d4f4e =>
      'Una vez que elimines tu cuenta, no hay vuelta atrás.';

  @override
  String get uia620b366 => '¿Preguntas o solicitudes de datos?';

  @override
  String get ui3d2097b4 => 'Primera configuración';

  @override
  String get ui32e60e16 => 'Terminaré más tarde';

  @override
  String get uib281961f => 'Más cosas que probar';

  @override
  String get ui603ef3f7 => 'Actividad y almacenamiento';

  @override
  String get ui6a180d15 => 'Gestionar archivos';

  @override
  String uif8c2e14f(String p0, String p1) {
    return 'Zap ha movido $p0 en $p1 transferencias.';
  }

  @override
  String get ui7ca39490 => 'Todos los sistemas activos';

  @override
  String get ui77006e3e => 'Configuración del sistema';

  @override
  String get ui884edc85 => 'Ya puedes enviar y recibir archivos al instante.';

  @override
  String get ui72bb6e29 =>
      'Concede los permisos necesarios a continuación para activar el uso compartido cercano.';

  @override
  String ui917dae9(String p0, String p1) {
    return '$p0 de $p1 configurados';
  }

  @override
  String get ui7da450dc =>
      'Elige cómo enruta Zap tu conexión y configura servidores STUN/TURN personalizados.';

  @override
  String get uie352a53a => 'Minimizar a la bandeja';

  @override
  String get uief198661 => 'Salir de la app';

  @override
  String get uib4bb78d9 => 'Elegir avatar';

  @override
  String get ui6e3c0713 => 'Elegir color de fondo';

  @override
  String get uif9528907 =>
      'Controla el permiso del sistema por separado de las tres categorías de alertas de abajo.';

  @override
  String get ui97c1cc57 =>
      'Las notificaciones del sistema están bloqueadas, así que estas preferencias se aplicarán cuando se restaure el permiso.';

  @override
  String get ui83fd046f => 'Visibilidad en la búsqueda por correo';

  @override
  String get ui1fc1a882 => 'Personas bloqueadas';

  @override
  String get ui4a4ae4ba => 'No hay nadie bloqueado ahora mismo.';

  @override
  String get uic2c76cb1 => 'Editar';

  @override
  String get ui138f40b0 => 'Explorar archivos';

  @override
  String get ui43efba47 =>
      'Elige fotos, vídeos, documentos o archivos comprimidos';

  @override
  String get uif4acc73a => 'Listo para elegir destino';

  @override
  String get ui74a0ae7 => 'Prepara tu cola de envío';

  @override
  String uid7a29917(String p0) {
    return 'A $p0 archivos les falta la ruta. Quítalos o reemplázalos antes de enviar.';
  }

  @override
  String get ui13d0aec => '0 archivos · 0 KB';

  @override
  String uic4eeaa73(String p0, String p1) {
    return '$p0 listos | $p1';
  }

  @override
  String get ui3bef723f => 'No hay detalles disponibles';

  @override
  String get ui72a02209 => 'No se encontraron archivos multimedia';

  @override
  String get ui927aaf9a => 'No se pudo reproducir el vídeo';

  @override
  String get uibcade02b => 'Estadísticas';

  @override
  String ui3826ddde(String p0) {
    return '$p0 seleccionados';
  }

  @override
  String get ui2124c3c5 => 'Volumen de 7 días';

  @override
  String uidfa4f7c7(String p0) {
    return 'Máx.: $p0';
  }

  @override
  String get uibba2a3f0 => 'Mostrar';

  @override
  String get uiade3b28d => 'Eliminar archivo e historial';

  @override
  String uiece34790(String p0, String p1) {
    return '$p0 • $p1 archivo';
  }

  @override
  String get ui8300979f => 'Resumen del lote';

  @override
  String get uiee83229e => 'Resumen de la transferencia';

  @override
  String get uic5f11e28 => 'Transferencia correcta';

  @override
  String get ui1b927d2 => 'Enviado a:';

  @override
  String get ui72ad2498 => 'Recibido de:';

  @override
  String get uib4a5eeab => 'Escaneo con cámara no disponible';

  @override
  String get ui4bc33d06 =>
      'Introduce el código de conexión que aparece en el otro dispositivo para emparejar y enviar tus archivos.';

  @override
  String get ui21350d43 => 'Conexión establecida';

  @override
  String get uicba1427f => 'Escaneando el QR de conexión…';

  @override
  String get uid781bc61 => 'Aún no se puede mostrar tu código';

  @override
  String get ui9391d555 =>
      'Terminando la configuración de este dispositivo. Inténtalo de nuevo en un momento.';

  @override
  String get ui90a7e9cd =>
      'Inicia sesión en Zap para que los dispositivos cercanos puedan verificar que eres tú.';

  @override
  String ui7d564449(String p0) {
    return 'Dispositivo: $p0';
  }

  @override
  String ui58007d04(String p0) {
    return 'Usuario: $p0';
  }

  @override
  String get uifd349395 =>
      'No hay dispositivos cercanos disponibles ahora mismo';

  @override
  String get ui5808e843 => 'Cerca local';

  @override
  String get ui5c29b1fb => 'No se encontraron amigos';

  @override
  String ui1cae4d3b(String p0) {
    return 'Aceptado automáticamente de $p0: la transferencia está empezando';
  }

  @override
  String ui6199fa64(String p0) {
    return 'Compara este código con $p0 antes de enviar.';
  }

  @override
  String ui5455f616(String p0) {
    return 'Pide a $p0 que confirme este código antes de recibir archivos.';
  }

  @override
  String ui4289de6b(String p0) {
    return '¿Detener $p0 ahora? Se eliminarán los datos parciales y la transferencia no se reanudará.';
  }

  @override
  String get uif174705b => 'Activar actualizaciones en la barra de estado';

  @override
  String get ui1d350ed9 =>
      'Consulta el progreso de las transferencias en tiempo real en la barra de estado y en las notificaciones continuas.';

  @override
  String get ui4da23db0 => 'Elige un destinatario y después los archivos';

  @override
  String get uib7833b1d =>
      'Elige primero los archivos y después a dónde enviarlos.';

  @override
  String get ui5ba40b6c =>
      'Elige cómo deben enviar archivos otros dispositivos a este.';

  @override
  String get ui9a76fea7 => 'Transferencias activas';

  @override
  String get ui4e66f4c5 => 'No hay destinatarios disponibles';

  @override
  String get ui18f82bd3 =>
      'Conecta ambos dispositivos a la misma Wi-Fi o punto de acceso y abre Zap. El modo local no recurrirá a internet.';

  @override
  String get uid3ffc33f =>
      'Conecta ambos dispositivos a internet y abre Zap. Añade un amigo o escanea su código QR para conectar.';

  @override
  String get ui76d1b7d7 =>
      'Abre Zap en otro dispositivo. Usa la misma Wi-Fi para una conexión local o añade un amigo para enviar por internet.';

  @override
  String get ui8fd4cc07 => 'Actividad reciente';

  @override
  String get uia475d9f3 => 'Ver todo';

  @override
  String get ui1b4eb2a => 'Automático (recomendado)';

  @override
  String get ui3e142d5e => 'Texto';

  @override
  String get ui8e08e589 => 'Enlace';

  @override
  String ui7e289577(String p0, String p1) {
    return 'Archivo $p0 de $p1';
  }

  @override
  String get uide98eb3e => 'No se pudo mostrar esta pantalla:';

  @override
  String get uif1c67ab1 => 'Guardar en';

  @override
  String get uief87c8fb => 'Si el archivo ya existe';

  @override
  String get uic6e4fcbf =>
      'Las próximas solicitudes usarán tu carpeta guardada y tu política de duplicados.';

  @override
  String ui3f51462b(String p0) {
    return 'Tamaño seleccionado: $p0';
  }

  @override
  String get ui823681e8 => 'Archivos para recibir';

  @override
  String uie7855fa0(String p0, String p1) {
    return '$p0/$p1 seleccionados';
  }

  @override
  String uic75b62f6(String p0, String p1) {
    return '$p0 archivos · $p1';
  }

  @override
  String get ui52f50eae => 'Inicio';

  @override
  String get ui6de87ae9 => 'Débil';

  @override
  String get ui82fa0d53 => 'Aceptable';

  @override
  String get ui7a8c7df8 => 'Buena';

  @override
  String get uidad409a => 'Fuerte';

  @override
  String get ui1b9ae0bb => 'English';

  @override
  String get ui6afed25 => 'Tema claro pergamino cálido';

  @override
  String get ui55e3ba2f => 'Tema oscuro carbón profundo';

  @override
  String get uif6fe6860 => 'Negro OLED puro';

  @override
  String get ui6a4179d8 => 'No se necesita ningún permiso adicional';

  @override
  String get ui3966b4e5 =>
      'Este dispositivo puede mostrar alertas de Zap sin una solicitud de notificaciones aparte.';

  @override
  String get ui59a6ebea => 'Notificaciones activadas';

  @override
  String get uiab0ffc47 =>
      'Las alertas de transferencia están activadas en este dispositivo.';

  @override
  String get uibdb15edc => 'Notificaciones desactivadas';

  @override
  String get ui81aead6b =>
      'Actívalas para recibir solicitudes de transferencia y alertas de progreso.';

  @override
  String get ui3fe0ca70 => 'Bloqueadas en los ajustes del sistema';

  @override
  String get uiea76c8ab =>
      'Abre los ajustes del sistema para volver a activar las notificaciones.';

  @override
  String get ui79d04770 => 'Ver historial';

  @override
  String get ui4e4885ac => 'Ver comprobante';

  @override
  String get ui5353e207 => 'Transferencia de Zap';

  @override
  String get uid48ce16f => 'Preparando la recepción…';

  @override
  String get uid6a53243 => 'Acción necesaria en este dispositivo';

  @override
  String get ui67dde974 => 'Solicitud entrante';

  @override
  String get ui444dd63a => 'Preparando el envío';

  @override
  String get ui349f4172 => 'Transferencia saliente';

  @override
  String get uie6cbf045 => 'Conectando con el remitente';

  @override
  String get ui980aa8d3 => 'Conectando con el destinatario';

  @override
  String get ui1c282c33 => 'Aceptada. Esperando al remitente';

  @override
  String get ui92a54e06 => 'Esperando aprobación';

  @override
  String get ui38be57e4 => 'Recibiendo en este dispositivo';

  @override
  String get ui5d93a339 => 'Enviando al destinatario';

  @override
  String get ui6e0a640c => 'Reanudando la recepción';

  @override
  String get uif4f6d601 => 'Reanudando el envío';

  @override
  String get uid285f18e => 'Guardando en este dispositivo';

  @override
  String get uia613a292 => 'Esperando que el destinatario confirme el guardado';

  @override
  String get ui652ef2f5 => 'Finalizando la recepción';

  @override
  String get ui4a9494b6 => 'Finalizando el envío';

  @override
  String get ui699ef19 => 'Transferencia completada';

  @override
  String get ui36df4431 =>
      'Se conservó el archivo existente en este dispositivo';

  @override
  String get ui3bd2fc46 => 'El destinatario conservó el archivo existente';

  @override
  String get uia5d944ca => 'Transferencia omitida';

  @override
  String get uia16b60bf => 'No se pudo guardar en este dispositivo';

  @override
  String get ui1cd10190 => 'El destinatario no pudo guardar el archivo';

  @override
  String get ui5290260f => 'Transferencia detenida';

  @override
  String get uid95075eb => 'Actualización de la transferencia';

  @override
  String get ui9e437c74 => 'En cola';

  @override
  String get ui86e0e3ee => 'Finalizando';

  @override
  String get uiSidebarExpand => 'Expandir barra lateral';

  @override
  String get uiSidebarCollapse => 'Contraer barra lateral';

  @override
  String get uiManageSavedDevice => 'Gestionar dispositivo guardado';

  @override
  String get uiRemoveSavedDevice => 'Quitar dispositivo guardado';

  @override
  String uiQueuePosition(String p0) {
    return 'Cola n.º $p0';
  }

  @override
  String get uiaf34335c => 'Internet';

  @override
  String get ui62fda38d => 'Cómo se conecta';

  @override
  String get ui4b91d34b => 'Usar internet en su lugar';

  @override
  String get uic5f1f3fb => 'Cerca cuando sea posible; si no, por internet.';

  @override
  String get ui982b5338 =>
      'Solo misma Wi-Fi o punto de acceso. No necesita internet.';

  @override
  String get ui1b5b590f =>
      'Funciona en cualquier lugar mientras ambos dispositivos estén en línea.';

  @override
  String get uie99bd022 => 'Buscando dispositivos…';

  @override
  String get uie3f24339 => 'Abre Zap en tu otro dispositivo o añade un amigo.';

  @override
  String get uife31b3f8 =>
      'Abre Zap en un dispositivo de la misma Wi-Fi o punto de acceso.';

  @override
  String get ui13820c38 =>
      'Añade un amigo o escanea su código QR para conectar.';

  @override
  String get uifd8a0849 => 'Todo lo que envíes o recibas aparecerá aquí.';

  @override
  String uif61870e7(String p0) {
    return '$p0 transferencias en curso';
  }

  @override
  String get ui502b7d7a => 'Mantén Zap abierto hasta que termine';

  @override
  String get ui1aed6aaa =>
      'iOS pausa las transferencias unos 30 segundos después de salir de la app.';

  @override
  String get ui5d0f1e01 => 'Suelta archivos para enviarlos';

  @override
  String get ui32d7a557 => 'Omitida';

  @override
  String get uif050c067 => 'Rechazada';

  @override
  String get uid29421ef => 'Sin coincidencias';

  @override
  String get uic7dd223e => 'Nada coincide con tu búsqueda o filtros.';

  @override
  String get ui240d53c9 => 'Borrar filtros';

  @override
  String get ui4c107cc7 => 'Buscando transferencias anteriores…';

  @override
  String get uie7c0775e => 'Hoy';

  @override
  String get ui93ae68c7 => 'Ayer';

  @override
  String get uif0a1b2c3 => 'Seleccionar carpeta para compartir';

  @override
  String ui3c9d5e71(String p0) {
    return 'Se omitieron $p0 elemento(s) ilegible(s)';
  }

  @override
  String ui7a2e4b90(String p0) {
    return 'Escaneando carpeta… $p0 archivos';
  }

  @override
  String get uid4e6f803 =>
      'Comparte con tus dispositivos y amigos por internet.';

  @override
  String get uiSenderCancelled => 'El remitente canceló';

  @override
  String get uiChooseReceiveFolder =>
      'Elige dónde guardar los archivos recibidos';

  @override
  String get uiVerifyEmailPending =>
      'Aún no está verificado. Abre el enlace del correo que te enviamos y vuelve a comprobarlo. Puede tardar un minuto; revisa también la carpeta de spam.';

  @override
  String get uiVerifyEmailWrongAddress => '¿Dirección incorrecta?';

  @override
  String get uiVerifyEmailUseDifferent => 'Usar otro correo';

  @override
  String get uiTransferSendingNow => 'Enviando…';

  @override
  String get uiTransferReceivingNow => 'Recibiendo…';

  @override
  String get uiTransferSending => 'Enviando';

  @override
  String get uiTransferReceiving => 'Recibiendo';

  @override
  String uiTransferTimeLeft(String p0) {
    return 'Quedan unos $p0';
  }

  @override
  String uiTransferToTarget(String p0) {
    return 'Para $p0';
  }

  @override
  String uiTransferFromTarget(String p0) {
    return 'De $p0';
  }

  @override
  String get uiTransferWaitingForSender => 'Esperando al remitente';

  @override
  String uiTransferWaitingForNamed(String p0) {
    return 'Esperando a que $p0 envíe';
  }

  @override
  String get uiTransferFailedSendHint =>
      'La conexión se cortó antes de terminar este archivo. Puedes volver a enviarlo desde el Historial.';

  @override
  String get uiTransferFailedReceiveHint =>
      'La conexión se cortó antes de terminar este archivo. Pide al remitente que lo vuelva a enviar.';

  @override
  String get uiTargetNearbyDevice => 'Dispositivo cercano';

  @override
  String get uiTargetOnYourNetwork => 'En tu red';

  @override
  String get uiTargetCloseBy => 'Cerca';

  @override
  String get uiTargetOpenZapOnDevice => 'Abre Zap en este dispositivo';

  @override
  String get uiTargetOnYourWifi => 'En tu Wi-Fi';

  @override
  String get uiTargetNotFoundNearby => 'Aún no está cerca';

  @override
  String get uiTargetOverInternet => 'Por internet';

  @override
  String get uiTargetOfflineRequest => 'Desconectado · recibirá una solicitud';

  @override
  String get uiTargetFriendFallback => 'Amigo';

  @override
  String get uiTargetRoleMyDevice => 'Mi dispositivo';

  @override
  String get uiTargetAvailable => 'Disponible';

  @override
  String get uiModeAutoSummary =>
      'Se conecta automáticamente: cerca cuando es posible; si no, por internet.';

  @override
  String get uiHotspotHelpLink => '¿Sin Wi-Fi? Usa un punto de acceso';

  @override
  String get uiHotspotHelpTitle => 'Comparte sin Wi-Fi';

  @override
  String get uiHotspotHelpIntro =>
      'El punto de acceso de un teléfono puede ser la red. Zap envía directamente entre los dos dispositivos.';

  @override
  String get uiHotspotStepTurnOn =>
      'En un teléfono, activa el punto de acceso móvil en Ajustes.';

  @override
  String get uiHotspotStepJoin =>
      'En el otro dispositivo, conéctate a la red Wi-Fi de ese punto de acceso.';

  @override
  String get uiHotspotStepOpen =>
      'Abre Zap en ambos. El otro dispositivo aparecerá en Cerca.';

  @override
  String get uiHotspotHelpNoData =>
      'Los archivos enviados así no usan datos móviles.';

  @override
  String get uiHotspotHelpDone => 'Entendido';

  @override
  String uiPickerNoMatches(String p0) {
    return 'Nadie coincide con \"$p0\"';
  }

  @override
  String get uiFileCountOne => '1 archivo';

  @override
  String uiFileCountMany(String p0) {
    return '$p0 archivos';
  }

  @override
  String uiFilesQueuedOne(String p0) {
    return '1 archivo en cola para $p0.';
  }

  @override
  String uiFilesAddedOne(String p0) {
    return '1 archivo añadido desde $p0.';
  }

  @override
  String get uiDuplicatesSkippedOne => '1 archivo duplicado omitido';

  @override
  String get uiMissingPathOne =>
      'A 1 archivo le falta la ruta. Quítalo o reemplázalo antes de enviar.';

  @override
  String get uiPickerNoOneYet => 'Aún no hay a quién enviar';

  @override
  String get uiSelectionDirectPicks => 'Archivos elegidos';

  @override
  String get uiSelectionRootFolder => 'Carpeta principal';

  @override
  String get uiCancelAll => 'Cancelar todo';

  @override
  String get uiCancelAllTitle => '¿Cancelar todas las transferencias?';

  @override
  String uiCancelAllBody(String p0) {
    return 'Se detendrán $p0 transferencias en curso.';
  }

  @override
  String uiTransferBytesOf(String p0, String p1) {
    return '$p0 de $p1';
  }

  @override
  String uiFriendInternetLimitNote(String p0) {
    return 'Tus amigos pueden recibir hasta $p0 por envío a través de internet. Tus propios dispositivos admiten más.';
  }

  @override
  String get uiDropToAddFiles => 'Suelta para añadir archivos';

  @override
  String get uiBrowseOrDropFiles =>
      'Suelta archivos aquí o elige fotos, vídeos, documentos o archivos comprimidos';

  @override
  String get uiUndo => 'Deshacer';

  @override
  String get uiSelectionClearedOne => 'Se quitó 1 archivo de tu selección';

  @override
  String uiSelectionClearedMany(String p0) {
    return 'Se quitaron $p0 archivos de tu selección';
  }

  @override
  String uiDurationSeconds(String p0) {
    return '$p0 s';
  }

  @override
  String uiDurationMinutes(String p0) {
    return '$p0 min';
  }

  @override
  String uiDurationHours(String p0) {
    return '$p0 h';
  }

  @override
  String uiNavItemWithCount(String p0, String p1) {
    return '$p0, $p1 nuevos';
  }

  @override
  String get uiSignOut => 'Cerrar sesión';

  @override
  String get uiHandleRules =>
      'Los nombres de usuario solo pueden tener letras, números y guiones bajos (3-20 caracteres)';

  @override
  String get uiHandleAvailable => 'Disponible';

  @override
  String get uiHandleTaken => 'Ese nombre de usuario ya está en uso';

  @override
  String get uiHandleCheckFailed =>
      'No se pudo comprobar la disponibilidad. Inténtalo de nuevo.';

  @override
  String get uiRestartApp => 'Reiniciar la app';

  @override
  String get uiZapUser => 'Usuario de Zap';

  @override
  String get uiSetupFilesReady => 'El selector de archivos está listo.';

  @override
  String get uiSetupNoSetupNeeded => 'No requiere configuración';

  @override
  String get uiSetupCameraWeb =>
      'Tu navegador pedirá acceso a la cámara cuando escanees.';

  @override
  String get uiSetupCameraReady => '¡Ya luce oficial!';

  @override
  String get uiSetupNearbyTitle => 'Compartir cerca';

  @override
  String get uiSetupNearbyReady => 'Zap puede encontrar teléfonos cerca de ti.';

  @override
  String get uiSetupNotificationsReady =>
      '¡Alertas de transferencia activadas!';

  @override
  String uiSetupTimeSeconds(String p0) {
    return '~ $p0 s';
  }

  @override
  String get uiChecklistAllActive => '¡Todo activo!';

  @override
  String get uiChecklistHalfway => '¡Más de la mitad hecha!';

  @override
  String get uiChecklistGreatStart => '¡Buen comienzo! Sigue así.';

  @override
  String get uiChecklistAlreadyDone => 'Ya hecho';

  @override
  String get uiSaveFolderIos =>
      'Se guarda en la carpeta de documentos de la app (gestionada por iOS)';

  @override
  String get uiSaveFolderAndroid =>
      'Se guarda en Downloads/Zap (gestionada por Android)';

  @override
  String get uiChooseDefaultReceiveFolder =>
      'Elige la carpeta de recepción predeterminada';

  @override
  String get uiSaveFolderWeb => 'Tu navegador guarda las descargas.';

  @override
  String get uiAnalyticsTitle => 'Ayúdanos a mejorar el producto';

  @override
  String get uiAnalyticsSubtitle =>
      'Compartir datos anónimos de conexión y rendimiento';

  @override
  String get uiUpdatePreferenceSaveFailed =>
      'No se pudo guardar la preferencia de actualización. Inténtalo de nuevo.';

  @override
  String get uiDiscoveryOn =>
      'Ahora pueden encontrarte por tu nombre de usuario';

  @override
  String get uiDiscoveryOff => 'Búsqueda por nombre de usuario desactivada';

  @override
  String get uiVisibilityUpdated => 'Visibilidad actualizada';

  @override
  String get uiFriendRequestsOn => 'Solicitudes de amistad activadas';

  @override
  String get uiFriendRequestsOff => 'Solicitudes de amistad desactivadas';

  @override
  String get uiPresenceOnline => 'Tus amigos te ven en línea';

  @override
  String get uiPresenceOffline => 'Ahora apareces desconectado';

  @override
  String get uiTurnOnNotifications => 'Activar notificaciones';

  @override
  String get uiOpenSystemSettings => 'Abrir ajustes del sistema';

  @override
  String get uiNoDevicesFound => 'No se encontraron dispositivos';

  @override
  String get uiFriendRequestSent => 'Solicitud enviada';

  @override
  String get uiFriendRequestReceived => 'Solicitud recibida';

  @override
  String get uiNoPendingRequests => 'No hay solicitudes pendientes';

  @override
  String get uiNoPendingRequestsBody =>
      'Las nuevas solicitudes aparecerán aquí.';

  @override
  String get uiAddFirstFriend => 'Agrega a tu primer amigo';

  @override
  String get uiAddFirstFriendBody =>
      'Comparte archivos por internet con personas de confianza.';

  @override
  String uiIncomingRequestFrom(String p0) {
    return 'Solicitud entrante • $p0';
  }

  @override
  String get uiRemoveSavedDeviceTitle => '¿Quitar el dispositivo guardado?';

  @override
  String uiRemoveSavedDeviceBody(String p0, String p1) {
    return '¿Quitar «$p0» de tu lista de dispositivos? Volverá a aparecer si abres Zap en ese dispositivo.\n\nÚltima actividad: $p1';
  }

  @override
  String get uiSavedDeviceRemoved => 'Dispositivo guardado quitado';

  @override
  String get uiRemoveDeviceFailed =>
      'No se pudo quitar el dispositivo. Inténtalo de nuevo.';

  @override
  String uiSentToPeer(String p0) {
    return 'Enviado a $p0';
  }

  @override
  String uiReceivedFromPeer(String p0) {
    return 'Recibido de $p0';
  }

  @override
  String get uiDismissPreview => 'Cerrar vista previa';

  @override
  String get uiCategoryMusicAudio => 'Música y audio';

  @override
  String get uiCategoryDocuments => 'Documentos';

  @override
  String get uiCategoryArchives => 'Archivos comprimidos';

  @override
  String get uiTransferWasCancelled => 'La transferencia se canceló.';

  @override
  String get uiTransferFailedToComplete =>
      'La transferencia no se pudo completar.';

  @override
  String get uiInvalidQrCode => 'Código QR no válido';

  @override
  String get uiFileSendFailed => 'No se pudo enviar el archivo';

  @override
  String get uiNoNotificationsYet => 'Aún no hay notificaciones';

  @override
  String get uiNoNotificationsBody =>
      'Aquí aparecerán las transferencias y solicitudes de amistad.';

  @override
  String uiAlertSettingOn(String p0) {
    return '$p0: activado';
  }

  @override
  String uiAlertSettingOff(String p0) {
    return '$p0: desactivado';
  }

  @override
  String get uiGreetingAnonymous => 'Hola';

  @override
  String uiGreetingNamed(String p0) {
    return 'Hola, $p0';
  }

  @override
  String get uiKeychainError =>
      'Zap no pudo acceder al llavero seguro. Instala la última versión para Mac y permite el acceso al llavero de macOS si te lo pide.';

  @override
  String get uiDesktopUpdateTitle => 'Actualizaciones de la app';

  @override
  String get uiDesktopUpdatePreference => 'Preferencia de actualización';

  @override
  String get uiDesktopUpdateManual => 'Solo comprobaciones manuales';

  @override
  String get uiDesktopUpdateNotify => 'Avisarme al iniciar';

  @override
  String get uiDesktopUpdateAutomatic => 'Instalar automáticamente al iniciar';

  @override
  String get uiDesktopUpdateCheck => 'Buscar actualizaciones';

  @override
  String get uiDesktopUpdateInstall => 'Instalar y reiniciar';

  @override
  String get uiDesktopUpdateCancel => 'Cancelar la actualización pendiente';

  @override
  String get uiDesktopUpdateDescription =>
      'La comprobación se repite cada 6 horas mientras Zap está abierto. Las actualizaciones esperan a que terminen las transferencias activas.';

  @override
  String get uiDesktopUpdateManualDescription =>
      'Zap solo comprueba cuando eliges Buscar actualizaciones. La instalación espera a que terminen las transferencias activas.';

  @override
  String get uiDesktopUpdateUnconfigured =>
      'Las actualizaciones no están disponibles en esta versión. Instala una versión oficial.';

  @override
  String get uiDesktopUpdateAvailableTitle => 'Hay una actualización de Zap';

  @override
  String uiDesktopUpdateAvailableBody(String p0) {
    return 'Zap $p0 está listo. Abre Ajustes → Actualizaciones de la app para instalarlo.';
  }

  @override
  String get uiDesktopUpdateIdle => 'Comprueba cuando quieras.';

  @override
  String get uiDesktopUpdateChecking => 'Buscando actualizaciones…';

  @override
  String get uiDesktopUpdateCurrent => 'Tienes la versión más reciente.';

  @override
  String uiDesktopUpdateVersionAvailable(String p0) {
    return 'La versión $p0 está disponible.';
  }

  @override
  String uiDesktopUpdateDownloading(String p0) {
    return 'Descargando actualización… $p0 %';
  }

  @override
  String get uiDesktopUpdateWaiting =>
      'Actualización descargada. Esperando a que terminen las transferencias para reiniciar.';

  @override
  String get uiDesktopUpdateInstalling =>
      'Instalando actualización. Zap se volverá a abrir…';

  @override
  String get uiDesktopUpdateReadOnly =>
      'Mueve Zap a una carpeta de Aplicaciones con permiso de escritura y vuelve a intentarlo.';

  @override
  String get uiDesktopUpdateFailed =>
      'No se pudo completar la actualización. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get uiChecklistGetStarted => '¡Vamos a configurarlo todo!';

  @override
  String get uiThemeMatchDevice => 'Como el dispositivo';

  @override
  String get uiThemeMatchDeviceHint => 'Claro u oscuro, según tu dispositivo';

  @override
  String get uiLanguageMatchDevice => 'Idioma del dispositivo';

  @override
  String get uiRiskyFilesWarning =>
      'Algunos archivos pueden ejecutar código en tu dispositivo (por ejemplo, .apk o .exe). Acéptalos solo si confías en el remitente.';

  @override
  String uiTransferFromSender(String p0) {
    return 'De $p0';
  }

  @override
  String uiAlwaysAcceptFrom(String p0) {
    return 'Aceptar siempre de $p0';
  }

  @override
  String get uiSomeone => 'Alguien';

  @override
  String get uiThisFriend => 'este amigo';

  @override
  String get uiDeclineFailed => 'No se pudo rechazar la solicitud';

  @override
  String get uiShareUsageDataTitle => '¿Compartir datos de uso?';

  @override
  String get uiShareUsageDataBody =>
      'Los informes de fallos anónimos y las estadísticas de uso nos ayudan a corregir errores. Tus archivos nunca se incluyen. Puedes cambiarlo cuando quieras en Ajustes.';

  @override
  String get uiNotNow => 'Ahora no';

  @override
  String get uiAllow => 'Permitir';

  @override
  String get uiOpenWithDefaultApp => 'Abrir con la app predeterminada';

  @override
  String get uiSendWithAnotherApp => 'Enviar con otra app';

  @override
  String get uiSendRequest => 'Enviar solicitud';

  @override
  String get uiResendMessageCopied =>
      'Mensaje copiado. Pégalo y envíaselo al remitente.';

  @override
  String get uiCopyResendRequest => 'Copiar solicitud de reenvío';

  @override
  String uiResendRequestNamed(String p0, String p1) {
    return '$p0, \"$p1\" no terminó de llegar a mi dispositivo. ¿Puedes enviarlo de nuevo? Zap continúa desde donde se detuvo.';
  }

  @override
  String uiResendRequestUnnamed(String p0) {
    return '\"$p0\" no terminó de llegar a mi dispositivo. ¿Puedes enviarlo de nuevo? Zap continúa desde donde se detuvo.';
  }

  @override
  String uiAskNameToSendAgain(String p0) {
    return 'Pídele a $p0 que lo envíe de nuevo.';
  }

  @override
  String get uiConnectionDroppedBeforeFinish =>
      'La conexión se cortó antes de que terminara este archivo.';

  @override
  String get uiStalled => 'Detenido';

  @override
  String get uiCalculating => 'Calculando…';

  @override
  String get uiBulkRemovedOne => '1 eliminado del historial';

  @override
  String uiBulkRemovedOther(String p0) {
    return '$p0 eliminados del historial';
  }

  @override
  String uiBulkRemovedFailed(String p0, String p1) {
    return '$p0 eliminados, $p1 con error';
  }

  @override
  String get uiBulkSkippedOne =>
      '1 omitido: el archivo ya no está en este dispositivo';

  @override
  String uiBulkSkippedOther(String p0) {
    return '$p0 omitidos: los archivos ya no están en este dispositivo';
  }

  @override
  String get uiSearchHistory => 'Buscar en el historial';

  @override
  String get uiSharedStat => 'Compartido';

  @override
  String get uiFileKindImage => 'Imagen';

  @override
  String get uiFileKindVideo => 'Vídeo';

  @override
  String get uiFileKindDocument => 'Documento';

  @override
  String get uiFileKindArchive => 'Archivo comprimido';

  @override
  String get uiFileKindFile => 'Archivo';

  @override
  String get uiSelect => 'Seleccionar';

  @override
  String get uiReview => 'Revisar';

  @override
  String get uiWaitingForYourDecision => 'Esperando tu decisión';

  @override
  String get uiLocalConnectionUnavailableDetail =>
      'Conexión local no disponible. Elige un dispositivo cercano en la misma red Wi-Fi o usa Internet.';

  @override
  String get uiCouldNotSignOut =>
      'No se pudo cerrar sesión. Inténtalo de nuevo.';

  @override
  String get uiAddFriendCodeOnlyId =>
      'Este código solo tiene un ID. Pídele que comparta su @usuario y búscalo aquí.';

  @override
  String get uiAddFriendScanMismatch =>
      'Esta persona no coincide con el código escaneado. No se envió ninguna solicitud.';

  @override
  String uiAddPersonTitle(String p0) {
    return '¿Añadir a $p0?';
  }

  @override
  String get uiAddPersonBody =>
      'Zap les enviará una solicitud de amistad. Comprueba que sea la persona correcta.';

  @override
  String get uiFriendCodeScanHint =>
      'Este es un código de amigo. Usa «Buscar personas» para añadir amigos.';

  @override
  String get uiTorchOff => 'Apagar la linterna';

  @override
  String get uiTorchOn => 'Encender la linterna';

  @override
  String get uiShareConnectionLink => 'Compartir enlace de conexión';

  @override
  String get uiQrConnectLabel => 'Código QR para conectar con este dispositivo';

  @override
  String uiInternetLimitBanner(String p0) {
    return 'Más de $p0: envía por Wi-Fi o a un dispositivo cercano; por Internet fallará.';
  }

  @override
  String uiStorageNoSpace(String p0) {
    return 'No hay espacio suficiente en $p0: elige otra carpeta.';
  }

  @override
  String uiStorageCannotSave(String p0) {
    return 'No se puede guardar en $p0: elige otra carpeta.';
  }

  @override
  String get uiYou => 'Tú';

  @override
  String get uiAdd => 'Añadir';

  @override
  String get uiYourEmail => 'tu correo electrónico';

  @override
  String get uiAboutLegalese => '© 2026 Autores de Zap';

  @override
  String get uiDeleteConfirmPhrase => 'ELIMINAR';

  @override
  String uiTypePhrase(String p0) {
    return 'Escribe $p0';
  }

  @override
  String uiDeleteAccountConfirmBody(String p0) {
    return 'Esto elimina definitivamente tu cuenta, tu perfil y los metadatos de tus transferencias. Escribe $p0 para desbloquear la acción final.';
  }
}
