class AppStrings {
  AppStrings._();

  static const appName = 'AcolheMed';
  static const slogan = 'Sua saúde, acolhida em cada conexão.';

  // Login
  static const welcome = 'Bem-vindo(a)!';
  static const loginSubtitle =
      'Informe o número do seu atendimento para continuar.';
  static const attendanceNumber = 'Número de atendimento';
  static const attendanceRequired = 'Informe o número de atendimento.';
  static const attendanceTooShort = 'O número deve ter 6 dígitos.';
  static const attendanceNotFound =
      'Número de atendimento não encontrado. Confira com a recepção.';
  static const genericError = 'Algo deu errado. Tente novamente.';
  static const enter = 'Acessar';
  static const loginTitle = 'Login';
  static const loginHelp =
      'O número de atendimento está na sua pulseira ou com a recepção.';
  static const scanQr = 'Ler QR code da pulseira';
  static const scanQrHint = 'Aponte a câmera para o QR code da pulseira.';
  static const qrInvalid =
      'QR code não reconhecido. Tente outro ou digite o número.';
  static const cameraDenied =
      'Sem acesso à câmera. Libere a câmera nas permissões do app ou digite o número de atendimento.';
  static const cameraError =
      'Não foi possível abrir a câmera. Digite o número de atendimento.';
  static const typeNumber = 'Digitar o número';
  static const nameTitle = 'Qual é o seu nome?';
  static const nameMessage =
      'Pulseira reconhecida! Informe seu nome para começar a usar o app.';
  static const nameHint = 'Seu nome';
  static const nameRequired = 'Informe seu nome para continuar.';
  static const continueLabel = 'Continuar';
  static const logout = 'Sair';
  static const logoutTitle = 'Sair do app?';
  static const logoutMessage = 'Você precisará informar o atendimento de novo.';

  // Home
  static const greeting = 'Olá';
  static const howCanWeHelp = 'Como podemos ajudar hoje?';
  static const bed = 'Leito';
  static const admission = 'Internação';
  static const emergency = 'Emergência';
  static const myRequests = 'Minhas solicitações';
  static const seeAll = 'Ver Todas';
  static const today = 'Hoje';
  static const noRequests = 'Você ainda não fez nenhuma solicitação.';

  // Solicitações
  static const sendRequest = 'Enviar solicitação';
  static const observationHint = 'Observação (opcional)';
  static const requestSent = 'Solicitação enviada para a enfermagem.';
  static const selectOption = 'Selecione uma opção para continuar.';
  static const sendFailed =
      'Não foi possível enviar. Verifique a conexão e tente de novo.';
  static String attendingBy(String name) => '$name está atendendo seu pedido';
  static String attendedBy(String name) => 'Atendido por $name';

  // Emergência
  static const emergencyTitle = 'Chamar emergência?';
  static const emergencyMessage =
      'A equipe de enfermagem será avisada imediatamente.';
  static const emergencySent = 'Emergência enviada! A equipe está a caminho.';
  static const emergencyFailed =
      'A emergência NÃO foi enviada. Use a campainha do leito ou chame a equipe.';
  static const emergencySending = 'Enviando...';
  static const emergencyActive = 'Emergência enviada';
  static const emergencyAlreadySent =
      'Sua emergência já foi enviada. A equipe está a caminho.';
  static const cancel = 'Cancelar';
  static const confirm = 'Confirmar';
}