// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Zap';

  @override
  String get homeTitle => 'Zap';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get historyTitle => 'Histórico';

  @override
  String get friendsTitle => 'Amigos';

  @override
  String get receiveTitle => 'Receber';

  @override
  String get sendTitle => 'Enviar';

  @override
  String get themeTitle => 'Tema';

  @override
  String get languageTitle => 'Idioma';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get languageEnglish => 'Inglês';

  @override
  String get languageHindi => 'Hindi';

  @override
  String get trayOpenZap => 'Abrir o Zap';

  @override
  String get trayStatusTransferring => 'Zap — Transferindo';

  @override
  String get trayStatusReady => 'Zap — Pronto para receber';

  @override
  String get trayCloseMessage =>
      'O Zap continua em execução na bandeja do sistema. Use o menu da bandeja para sair.';

  @override
  String get onboardingSkip => 'Pular';

  @override
  String get onboardingContinue => 'Continuar';

  @override
  String get onboardingFinish => 'Começar';

  @override
  String get onboardingSetupChecklist => 'Executar checklist de configuração';

  @override
  String onboardingStepLabel(int step, int total) {
    return 'Etapa $step de $total';
  }

  @override
  String get onboardingDiscoverTitle => 'Descubra dispositivos';

  @override
  String get onboardingDiscoverDescription =>
      'Dispositivos próximos aparecem na hora. Sem pareamento, sem senhas: é só tocar e pronto.';

  @override
  String get onboardingSelectTitle => 'Escolha seus arquivos';

  @override
  String get onboardingSelectDescription =>
      'Fotos, vídeos, documentos. Junte tudo e envie o conjunto de uma vez.';

  @override
  String get onboardingTransferTitle => 'Transferência instantânea';

  @override
  String get onboardingTransferDescription =>
      'Veja os arquivos atravessarem a sala em tempo real. Sem nuvem, sem espera.';

  @override
  String get onboardingVerifyTitle => 'Sempre verificado';

  @override
  String get onboardingVerifyDescription =>
      'Cada transferência é verificada de ponta a ponta, então os arquivos chegam exatamente como foram enviados.';

  @override
  String get qrMyCodeTitle => 'Meu QR code';

  @override
  String get qrSetupNotReadyTitle =>
      'A configuração do QR ainda não está pronta';

  @override
  String get qrSetupNotReadyMessage =>
      'Aguarde o registro do dispositivo terminar e abra esta tela novamente.';

  @override
  String get qrScanToConnect => 'Escaneie para conectar';

  @override
  String get qrConnectionCode => 'Código de conexão';

  @override
  String get qrCopyConnectionCode => 'Copiar código';

  @override
  String get qrConnectionCodeCopied => 'Código de conexão copiado';

  @override
  String get qrShowConnectionDetails => 'Mostrar detalhes da conexão';

  @override
  String get qrHideConnectionDetails => 'Ocultar detalhes da conexão';

  @override
  String get qrConnectionDetailsWarning =>
      'Compartilhe este código apenas com quem você quer se conectar.';

  @override
  String get ui4d2cf951 => 'Conectando…';

  @override
  String ui65393754(String p0) {
    return 'Recebendo… $p0%';
  }

  @override
  String get ui76fc465e => 'Algo deu errado';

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
      'Azul elétrico com detalhes âmbar quentes nas transferências.';

  @override
  String get uif39caff4 => 'Brilho social roxo com detalhes azuis de conexão.';

  @override
  String get ui3c45c2e2 =>
      'Movimento âmbar com detalhes verdes vivos de conclusão.';

  @override
  String get ui29cc3b47 => 'Dia';

  @override
  String get ui3f412a9e => 'Eclipse';

  @override
  String get uifc321421 => 'Meia-noite';

  @override
  String get uic2954bc2 => 'Voltar';

  @override
  String get uicd86acc3 => 'Fechar';

  @override
  String get ui9c70263c => 'Amostra de cor';

  @override
  String get ui35afca3b => 'Cancelar';

  @override
  String get uif28e14cf => 'Enviar';

  @override
  String get uiabcd3a39 => 'Remover arquivo';

  @override
  String get uia0fee571 => 'Tipo de arquivo';

  @override
  String get ui1a36a166 => 'Progresso';

  @override
  String get ui826bac69 => 'Copiar código';

  @override
  String get ui5a13e946 => 'Limpar pesquisa';

  @override
  String get ui500e3555 => 'Mostrar senha';

  @override
  String get uicd577cde => 'Ocultar senha';

  @override
  String get uid36a45c0 =>
      'O compartilhamento não está pronto. Tente novamente.';

  @override
  String get ui71ab25f5 => 'Alguns itens selecionados não puderam ser lidos.';

  @override
  String get ui521fb838 => 'Substituir os arquivos selecionados?';

  @override
  String get uif18a56fc =>
      'Seu rascunho atual será substituído pelos arquivos do Explorador.';

  @override
  String get uie4d54f63 => 'Substituir';

  @override
  String get uic7d473a => 'Sair do Zap?';

  @override
  String get uiac87c7d =>
      'As transferências ativas serão interrompidas. Você pode tentar de novo quando abrir o Zap outra vez.';

  @override
  String get uic7b3d356 => 'Sair';

  @override
  String get ui545ead3e => 'A área de transferência está vazia';

  @override
  String get uicdff6b87 => 'Não foi possível ler a área de transferência';

  @override
  String get uifbaf1b33 => 'Sincronização de destinos';

  @override
  String get ui2bb86d40 => 'Carregando dispositivos e destinos salvos';

  @override
  String get ui4e570d50 => 'Sincronização de amigos';

  @override
  String get ui327af582 => 'Carregando amigos e destinos compartilhados';

  @override
  String get uiba669c74 => 'Transferência em segundo plano';

  @override
  String get uic60cabbb =>
      'O iOS permite cerca de 30 segundos: mantenha o app aberto para arquivos grandes.';

  @override
  String get uid3c61db7 => 'Central de notificações';

  @override
  String get ui6d267c97 => 'Marcar tudo como lido';

  @override
  String get ui797a9445 => 'Limpar tudo';

  @override
  String get ui265915f3 => 'Dispensar';

  @override
  String get uib057c8ee => 'Enviar para o dispositivo';

  @override
  String get ui766a583e => 'Iniciar transferência';

  @override
  String get uif629ec3e => 'Checklist de configuração';

  @override
  String get ui27ad7c16 => 'Colar da área de transferência';

  @override
  String get ui381d190f => 'Notificações';

  @override
  String get ui9cb97ca5 => 'Ficar oculto';

  @override
  String get ui48363871 =>
      'Seus amigos verão você offline até você reativar isso. As transferências que você iniciar continuam funcionando.';

  @override
  String get ui24d8dcdf => 'Não foi possível atualizar seu status';

  @override
  String get ui48ef35cc => 'Verifique sua conexão e tente novamente.';

  @override
  String get uie9ec213f => 'Ações rápidas';

  @override
  String get ui8f185e21 => 'Enviar texto ou link';

  @override
  String get ui6bbd49b1 => 'Compartilhe notas e links';

  @override
  String get ui34f48578 => 'Enviar arquivos';

  @override
  String get uieae74749 => 'Compartilhe qualquer arquivo ou mídia';

  @override
  String get ui13badd69 => 'Receber arquivos';

  @override
  String get ui94f2d1a3 => 'Mostre o QR code para conectar';

  @override
  String get ui334aaf1b => 'Escanear QR';

  @override
  String get uiadef371b => 'Escaneie o QR code de um dispositivo';

  @override
  String get ui4b058728 => 'Configurações';

  @override
  String get ui4c7552b0 => 'Gerenciar preferências';

  @override
  String get ui50e888fe => 'Recentes';

  @override
  String get ui708cee6e => 'Nenhuma atividade recente';

  @override
  String get ui9e549ac6 => 'Suas transferências concluídas aparecerão aqui.';

  @override
  String get ui5213420e => 'Confira sua caixa de entrada';

  @override
  String get ui679a51e9 => 'Redefinir senha';

  @override
  String uidcd01328(String p0) {
    return 'Enviamos um link de redefinição para $p0';
  }

  @override
  String get ui1742ce50 =>
      'Digite seu e-mail e enviaremos um link de redefinição.';

  @override
  String get ui5b7ba2af => 'Voltar para o login';

  @override
  String get ui43352167 => 'E-mail';

  @override
  String get ui94e61966 => 'email@example.com';

  @override
  String get uid36dc6d0 => 'Digite seu e-mail';

  @override
  String get uib3bf70c => 'Digite um e-mail válido';

  @override
  String get uie10f2988 => 'Enviar link de redefinição';

  @override
  String get ui16437fb6 => 'Nome de usuário salvo';

  @override
  String get uif074a3a2 => 'Nome de usuário não está mais disponível';

  @override
  String get ui1086715 => 'Escolha outro nome de usuário e tente novamente.';

  @override
  String get uife04fc0 => 'Não foi possível salvar o nome de usuário';

  @override
  String get uiddea5a0d => 'Escolha seu nome de usuário';

  @override
  String get uif86cc04a =>
      'Um nome de usuário único permite que seus amigos encontrem você no Zap.';

  @override
  String get uiab43d664 => 'Continuar';

  @override
  String get ui1ed888f4 => 'Vamos entrar';

  @override
  String get ui377594b4 => 'Comece com uma conta registrada';

  @override
  String get ui2cc30838 => 'Senha';

  @override
  String get uif8b9b41 => 'Digite sua senha';

  @override
  String get uic936ae54 => 'A senha precisa ter pelo menos 6 caracteres';

  @override
  String get ui844e6efc => 'Lembrar de mim';

  @override
  String get uie2619568 => 'Esqueceu a senha?';

  @override
  String get ui744be623 => 'Entrar';

  @override
  String get ui50dc6622 => 'Criar conta';

  @override
  String get ui54251ef9 => 'Crie uma conta para continuar';

  @override
  String get ui3ec793ba => 'E-mail de verificação enviado.';

  @override
  String get uid92a8284 => 'E-mail verificado. Abrindo o Zap.';

  @override
  String get ui39cc21f6 => 'Ainda aguardando a verificação.';

  @override
  String get ui50ec3767 => 'Verifique seu e-mail';

  @override
  String get ui8904008f => 'Abra o link que enviamos e volte aqui.';

  @override
  String get uifdf49204 => 'Verificar status da verificação';

  @override
  String ui45102e8a(String p0) {
    return 'Reenviar e-mail ($p0 s)';
  }

  @override
  String get ui329d64e6 => 'Reenviar e-mail';

  @override
  String get ui7f914f2a => 'Digite um endereço de e-mail válido.';

  @override
  String get uif481a681 => 'O e-mail ou a senha estão incorretos.';

  @override
  String get ui8e631098 => 'Confira seu e-mail e senha e tente novamente.';

  @override
  String get uid3bc332e => 'Esta conta foi desativada.';

  @override
  String get ui956341cc =>
      'Não foi possível criar a conta. Tente entrar ou use outro e-mail.';

  @override
  String get uic9e0e45c => 'Escolha uma senha mais forte.';

  @override
  String get ui3d1de66e =>
      'Muitas tentativas. Aguarde um momento e tente novamente.';

  @override
  String get ui12b2ce2a => 'O login com e-mail e senha não está ativado.';

  @override
  String get uidac1b838 =>
      'Esse método de login já está vinculado a outra conta.';

  @override
  String get uia7731081 => 'Entre novamente para continuar.';

  @override
  String get ui637088ba => 'Este link expirou. Solicite um novo.';

  @override
  String get uia20799ab => 'Este link não é mais válido. Solicite um novo.';

  @override
  String get ui1553cfbc =>
      'Esse nome de usuário já está em uso. Escolha outro.';

  @override
  String get ui3cf999d2 => 'O nome de usuário não atende aos requisitos.';

  @override
  String get uib583a9e3 => 'O formato do nome de usuário é inválido.';

  @override
  String get uib3c04cad => 'Você não tem permissão para realizar esta ação.';

  @override
  String get uiad7b0fa9 => 'Entre para continuar.';

  @override
  String get ui452214db =>
      'Serviço temporariamente indisponível. Tente mais tarde.';

  @override
  String get ui24546606 => 'Atualização instalada';

  @override
  String ui98f5003c(String p0) {
    return 'O patch $p0 foi baixado. Reinicie o Zap para concluir a atualização.';
  }

  @override
  String get uic309c973 =>
      'Uma nova atualização foi baixada. Reinicie o Zap para concluir a aplicação.';

  @override
  String get ui8dfd6c42 => 'Iniciando o Zap…';

  @override
  String get uibbcf88 => 'Abrindo o Zap…';

  @override
  String get uid36ed6cc => '3–20 letras, números ou sublinhados';

  @override
  String get ui1c08d4d9 => 'Nome de usuário';

  @override
  String get uic6127a81 => 'seu_usuario';

  @override
  String get ui373bfc47 => 'Use 3–20 letras, números ou sublinhados';

  @override
  String get uiacf22070 => 'Escolha um nome de usuário disponível';

  @override
  String get ui56a785a9 => 'Permitir que me encontrem pelo nome de usuário';

  @override
  String get uid450faf4 =>
      'Esta configuração é separada da pesquisa por e-mail e pode ser alterada depois.';

  @override
  String get uif88ce2e9 => 'Força da senha';

  @override
  String get ui49614039 => 'Concordo com os termos e condições';

  @override
  String get ui2e6acad => 'Termos obrigatórios';

  @override
  String get ui909885ac => 'Aceite os termos e condições.';

  @override
  String get uid0c9f614 =>
      'E-mail de verificação enviado. Confira sua caixa de entrada.';

  @override
  String get ui9010932f => 'Nome completo';

  @override
  String get ui45e079f8 => 'João Silva';

  @override
  String get ui55f3e10b => 'Digite seu nome';

  @override
  String get ui5ad9dc20 => 'Confirmar senha';

  @override
  String get uia8bf4976 => 'As senhas não coincidem';

  @override
  String get ui2c681f6f => 'Não foi possível pesquisar agora';

  @override
  String uifb1ac22a(String p0, String p1) {
    return '$p0/$p1 solicitações aceitas';
  }

  @override
  String uie843d29a(String p0) {
    return '$p0 solicitações aceitas';
  }

  @override
  String ui2ae1864f(String p0, String p1) {
    return '$p0/$p1 solicitações recusadas';
  }

  @override
  String ui1d6dd199(String p0) {
    return '$p0 solicitações recusadas';
  }

  @override
  String get ui1b6055cb => 'Remover amigo';

  @override
  String uie3423280(String p0) {
    return 'Tem certeza de que deseja remover $p0?';
  }

  @override
  String get ui21a5901d => 'Remover';

  @override
  String get ui690f1139 => 'Bloquear usuário';

  @override
  String ui36189d23(String p0) {
    return 'Bloquear $p0? Essa pessoa não poderá encontrar você nem enviar novas solicitações.';
  }

  @override
  String get uibd074002 => 'Bloquear';

  @override
  String get uib0a2dbb9 => 'Não foi possível bloquear o usuário';

  @override
  String get ui1e440972 => 'Pesquise primeiro alguém que você possa adicionar';

  @override
  String get ui765bc5a9 => 'Pesquisa por e-mail';

  @override
  String get ui3c2dfe59 => 'Oculto';

  @override
  String get ui9dada1a2 =>
      'As pessoas podem encontrar você pelo início do seu endereço de e-mail.';

  @override
  String get ui8acc49b4 =>
      'Seu perfil não aparecerá na pesquisa por e-mail de Encontrar pessoas.';

  @override
  String get uif955511d => 'Encontrar pessoas';

  @override
  String get ui6e1e19e9 => 'Pesquisar por usuário ou e-mail';

  @override
  String get ui63cc7b7a => 'Amigos';

  @override
  String get ui65720d51 => 'Gerencie suas conexões e solicitações';

  @override
  String get ui47a22ca6 => 'Solicitação de amizade enviada';

  @override
  String get ui499ffd12 => 'Nova solicitação de amizade';

  @override
  String uie3932ed8(String p0) {
    return '$p0 enviou uma solicitação de amizade para você.';
  }

  @override
  String get ui8e251a0d => 'Amigo removido';

  @override
  String get ui83750471 => 'Falha ao remover amigo';

  @override
  String get uia12c6979 => 'Falha ao atualizar favorito';

  @override
  String get uid4027991 => 'Solicitação de amizade aceita';

  @override
  String get uid349b94e => 'Falha ao aceitar a solicitação';

  @override
  String get ui3bde9a3a => 'Solicitação de amizade recusada';

  @override
  String get ui584d551d => 'Falha ao recusar a solicitação';

  @override
  String get ui84cf15cb => 'Solicitação de amizade cancelada';

  @override
  String get ui266258b4 => 'Falha ao cancelar a solicitação';

  @override
  String get uif4392052 => 'Usuário bloqueado';

  @override
  String get ui33be84c3 => 'Usuário desbloqueado';

  @override
  String get ui71322d9f => 'Detalhes do amigo';

  @override
  String get ui13788018 => 'Compartilhamento rápido de arquivos';

  @override
  String get ui95ed8147 => 'Remover dos favoritos';

  @override
  String get ui90dc84ec => 'Marcar como favorito';

  @override
  String get ui67624834 => 'Pesquisar amigos';

  @override
  String get ui5cf817d2 => 'Recebidas';

  @override
  String get ui3171a39a => 'Ações em massa';

  @override
  String get ui74b18739 => 'Aceitar todas as solicitações?';

  @override
  String ui4ecbf2b9(String p0) {
    return 'Isso vai aceitar $p0 solicitações recebidas.';
  }

  @override
  String get ui77e04f49 => 'Recusar todas as solicitações?';

  @override
  String uib763d4a9(String p0) {
    return 'Isso vai recusar $p0 solicitações recebidas.';
  }

  @override
  String get uie28dfb9f => 'Enviadas';

  @override
  String get uia183c9ef => 'Confirmar';

  @override
  String get ui3074e04b => 'Mais ações';

  @override
  String get uif42ffecf => 'Offline ou oculto';

  @override
  String get ui50b26149 => 'Aceitar';

  @override
  String get ui58eaef39 => 'Recusar';

  @override
  String get uif47caeb8 => 'Encontre dispositivos próximos na hora';

  @override
  String get ui4b7508ea =>
      'Dispositivos no seu Wi-Fi local ou hotspot aparecem imediatamente. Sem códigos de pareamento, sem complicação.';

  @override
  String get uiecaa0a37 => 'Sem pareamento';

  @override
  String get ui3b47703b => 'Wi-Fi local e hotspot';

  @override
  String get ui91174e97 => 'Android e Windows';

  @override
  String get ui8da5a8b1 => 'Envie qualquer coisa, sem compressão';

  @override
  String get uibe5273e7 =>
      'Fotos RAW, vídeos 4K, pastas inteiras e arquivos grandes. Tudo chega idêntico, bit a bit.';

  @override
  String get ui23b67f3b => '4K original e RAW';

  @override
  String get ui8cd313dd => 'Sem limite de tamanho';

  @override
  String get ui2d382b77 => 'Pastas inteiras';

  @override
  String get uic6706d3a => 'Velocidade máxima, sem desvio pela nuvem';

  @override
  String get ui8dca926a =>
      'Os arquivos vão direto de um dispositivo para outro com toda a largura de banda local. Nada passa por um servidor na nuvem.';

  @override
  String get uiad890318 => 'Até 100+ MB/s';

  @override
  String get ui9cc40c3b => 'Zero armazenamento na nuvem';

  @override
  String get uibc3af3b2 => 'Funciona offline';

  @override
  String get uidf37cdd1 => 'Privado por padrão';

  @override
  String get ui4b56bf67 =>
      'Conexão direta ponto a ponto com verificação criptográfica. Suas transferências nunca saem do ambiente.';

  @override
  String get uia7f835fc => 'Verificado de ponta a ponta';

  @override
  String get ui15661eb9 => '100% no dispositivo';

  @override
  String get ui4265a5f2 => 'Link P2P direto';

  @override
  String get uie83ca5ee => 'Começar';

  @override
  String get ui65f50b6b => 'Executar checklist de configuração';

  @override
  String get ui49e4f6f5 => 'Qualidade total';

  @override
  String get ui9570ab7e => 'P2P direto';

  @override
  String get uid8afe88c =>
      'O compartilhamento de logs não está disponível na web';

  @override
  String get ui6241dfc => 'Serviço de logs indisponível';

  @override
  String get uic595853 => 'Ainda não há arquivo de log';

  @override
  String get uid7ecab2a => 'O arquivo de log está vazio';

  @override
  String get ui47971dfd => 'Limpar logs não está disponível na web';

  @override
  String get uid012157a => 'Logs limpos';

  @override
  String get ui5bce1716 => 'Exportação gerada';

  @override
  String get ui2ffbfcdc => 'Não foi possível gerar a exportação';

  @override
  String get ui9c9a92a1 => 'Conta excluída';

  @override
  String get ui644e46a1 => 'Não foi possível excluir a conta';

  @override
  String get ui76a85421 => 'Excluir conta';

  @override
  String get ui5a7b4d74 => 'Confirmação';

  @override
  String get uicfeba444 => 'Digite DELETE';

  @override
  String get ui7b5830fd => 'Digite sua senha';

  @override
  String get uid8100383 => 'Excluir permanentemente';

  @override
  String get ui40192f12 => 'Conta e dados';

  @override
  String get ui68ed19b4 => 'Zona de perigo';

  @override
  String get ui4cbbbdfc => 'Solicitar exportação';

  @override
  String get uie87485d0 => 'Exportação pronta';

  @override
  String get ui6964bb19 => 'Baixar';

  @override
  String get ui37cb16ff => 'Política de privacidade';

  @override
  String get ui70ad7706 => 'Verificar atualizações';

  @override
  String get uif6458364 => 'Copiar e-mail';

  @override
  String get ui88c6d8b5 => 'Sair';

  @override
  String get ui114b5092 => 'Sair do Zap neste dispositivo?';

  @override
  String get uicd17328e => 'Perfil';

  @override
  String get ui81f51acc => 'App';

  @override
  String get ui58fd874f => 'Transferências';

  @override
  String get ui9ea4ff9 => 'Conexão';

  @override
  String get ui31018b9f => 'Aparência';

  @override
  String get uida76db83 => 'Privacidade e descoberta';

  @override
  String get uifb84c56c => 'Conta e segurança';

  @override
  String get ui837a3d6 => 'Configuração';

  @override
  String get ui18916907 => 'Suporte e sobre';

  @override
  String get uia0c93121 => 'Acesso a fotos e arquivos';

  @override
  String get ui6a53f14d =>
      'Escolha arquivos para enviar e uma pasta para os arquivos recebidos.';

  @override
  String get ui1684f7fd => 'Pareamento por QR com a câmera';

  @override
  String get uibb8748ee => 'Para parear dispositivos escaneando QR codes.';

  @override
  String get uied8c0511 => 'Notificações em segundo plano';

  @override
  String get ui8693f92b =>
      'Para avisar você quando as transferências terminarem em segundo plano.';

  @override
  String get ui363398db => 'Nenhuma exportação gerada ainda';

  @override
  String get uiff45ebb4 => 'E-mail de suporte copiado';

  @override
  String get uie90c6bba => 'Envie seu primeiro arquivo';

  @override
  String get ui829f4dad => 'Adicione um amigo';

  @override
  String get ui3c004cbe => 'Configure alertas de transferência';

  @override
  String get ui9978a05f => 'Escaneie um QR code';

  @override
  String get ui547179c9 => 'Conecte um receptor por QR';

  @override
  String get ui9eacf9c8 => 'Personalize perfil e avatar';

  @override
  String get uibc3b88aa => 'Online';

  @override
  String get ui31c91431 => 'Mostrar meu QR';

  @override
  String get ui27acf320 => 'Dispositivos';

  @override
  String get ui6c31e08c => 'Editar perfil';

  @override
  String uid479447a(String p0) {
    return 'Enviar um link de redefinição de senha para $p0?';
  }

  @override
  String get ui54c6f521 => 'Enviar link';

  @override
  String get ui38e640cf => 'E-mail de redefinição de senha enviado';

  @override
  String get ui336da2ba => 'Falha ao enviar o e-mail de redefinição';

  @override
  String get ui54d2ca80 => 'Dados da conta e exportação';

  @override
  String get uia4b2c4d7 =>
      'Exporte o histórico de transferências ou gerencie os dados da conta';

  @override
  String ui6d09e012(String p0) {
    return 'Enviar link de redefinição de senha para $p0';
  }

  @override
  String get ui8a2b0259 => 'Selecionar idioma';

  @override
  String get uif93c7238 => 'Selecionar tema';

  @override
  String get ui4eaf7c92 => 'Tema';

  @override
  String get ui9a73db9b => 'Idioma';

  @override
  String uid238c97c(String p0) {
    return 'Atual: $p0';
  }

  @override
  String get uid1d5de63 => 'Roteamento da conexão';

  @override
  String get ui70ef668d => 'Configurações de roteamento atualizadas';

  @override
  String get uifc85b24a => 'Automático (recomendado)';

  @override
  String get uicfe7e163 =>
      'Escolhe automaticamente a rota mais rápida disponível.';

  @override
  String get ui22fab1fb => 'Forçar rede local (LAN)';

  @override
  String get ui1569be44 =>
      'Somente conexões diretas. Relés pela internet ficam desativados.';

  @override
  String get ui98651be4 => 'Relé de privacidade (somente TURN)';

  @override
  String get ui71aeb879 =>
      'Força todo o tráfego por servidores de relé. Oculta seu IP.';

  @override
  String get uieaa9a274 => 'Servidores STUN/TURN personalizados';

  @override
  String get ui71c0f1f0 => 'stun:my-server.com:3478\n(um por linha, opcional)';

  @override
  String get ui61efb279 => 'Salvar alterações';

  @override
  String get ui7d7f936a => 'Automático (melhor rota)';

  @override
  String get uib66ebd5a => 'Configurações avançadas de conexão';

  @override
  String get ui2bf6e11a =>
      'Não foi possível atualizar as configurações da área de trabalho. Tente novamente.';

  @override
  String get uidb418603 => 'Comportamento no computador';

  @override
  String get ui3a50cdbd => 'Ao fechar o Zap';

  @override
  String get uibf2098b8 => 'Iniciar com o Windows';

  @override
  String get uic9d7cf4d => 'Adicionar o Zap ao menu Enviar para do Explorador';

  @override
  String get uia61983c1 => 'Transferências concluídas';

  @override
  String get uie72ef35f => 'Avisar quando os arquivos forem concluídos';

  @override
  String get uic07e2bc4 => 'Solicitações de transferência';

  @override
  String get ui23d195e1 => 'Alertar sobre arquivos recebidos';

  @override
  String get uid40ba662 => 'Efeitos sonoros';

  @override
  String get ui9398a773 =>
      'Tocar um som quando as transferências terminarem ou falharem';

  @override
  String get uiaf2641f5 => 'Resposta tátil';

  @override
  String get uic21b5ad6 => 'Vibração em toques e resultados';

  @override
  String get uiecb1db73 => 'Horário silencioso e exceções';

  @override
  String get ui442ba761 =>
      'Programe períodos de silêncio e configure alertas por amigo';

  @override
  String get uib9d1cbf9 =>
      'Pesquisa por usuário, visibilidade do e-mail, convites e usuários bloqueados';

  @override
  String get uia2e83a6c => 'Configurar permissões e opções';

  @override
  String get uid3dc12ac => 'Falar com o suporte';

  @override
  String get ui541948d9 => 'Leia nossos compromissos de privacidade';

  @override
  String get ui51325705 => 'Relatar um problema';

  @override
  String get uie8f636f6 => 'Envie logs ou feedback por e-mail';

  @override
  String get uid98ffb79 => 'Sobre o Zap';

  @override
  String get uie0635379 => 'Versão e informações legais';

  @override
  String get ui9ccbf986 => 'Local padrão para salvar';

  @override
  String get uic4e2f181 => 'Carregando…';

  @override
  String get ui254f60a5 => 'Escolhendo…';

  @override
  String get uia1de2fdd => 'Alterar';

  @override
  String get uie1eb1c2f => 'Tratamento de duplicados';

  @override
  String get uib10902e => 'Ação para arquivos existentes';

  @override
  String get ui509b7286 => 'Aceitar automaticamente de amigos';

  @override
  String get uieeb2e737 => 'Pular a confirmação para amigos confiáveis';

  @override
  String get ui87c520ea => 'Dados e armazenamento';

  @override
  String get ui2f9e56fd => 'Total de transferências';

  @override
  String get ui8ff341c9 => 'Dados enviados';

  @override
  String get ui1ebf690 => 'Dados recebidos';

  @override
  String get uife7aeb98 => 'Total de dados movidos';

  @override
  String get uie54b24e9 => 'Limpar histórico de transferências';

  @override
  String get ui10a76e23 => 'Limpar histórico?';

  @override
  String get ui6cd71667 =>
      'Isso vai excluir permanentemente todos os registros do histórico de transferências.';

  @override
  String get ui4a57fc2 => 'Limpar';

  @override
  String get uif77ba266 => 'Histórico de transferências limpo';

  @override
  String get uic737aba3 => 'O nome não pode ficar vazio';

  @override
  String get ui2247edc5 => 'Perfil atualizado';

  @override
  String get uia2efbfb7 => 'Falha ao atualizar o perfil';

  @override
  String get ui4e167b8c => 'Nome de exibição';

  @override
  String get uida35da87 => 'Digite seu nome';

  @override
  String get ui319d40af => 'Não foi possível alterar o nome de usuário';

  @override
  String get ui7dbb062c =>
      'Ele pode já estar em uso. Escolha outro e tente novamente.';

  @override
  String get ui9560812f => 'Alterar nome de usuário';

  @override
  String get ui4d2d5d68 => 'Salvar';

  @override
  String get uibe88f667 =>
      'Permissão do sistema e preferências de alertas no app';

  @override
  String get ui66fb0320 => 'Preferências de alertas no app';

  @override
  String get uic663e65c =>
      'Estas opções ficam salvas neste dispositivo e só mudam o que o Zap mostra.';

  @override
  String get uie1ff4a96 => 'Solicitações de transferência recebidas';

  @override
  String get ui87ace084 =>
      'Mostra um alerta quando alguém quer enviar um arquivo para você.';

  @override
  String get ui84605b6d => 'Progresso da transferência';

  @override
  String get ui5d8a3798 =>
      'Mostra atualizações enquanto uma transferência está em andamento.';

  @override
  String get ui970e09a8 => 'Conclusão da transferência';

  @override
  String get uibd5cf30d =>
      'Mostra um alerta final quando a transferência termina.';

  @override
  String get ui721abce4 => 'Horário silencioso';

  @override
  String get ui9eedccd0 =>
      'Silencia todas as notificações neste intervalo de horário local.';

  @override
  String get uia5605bc0 => 'Início (HH:mm)';

  @override
  String get uid596144d => 'Fim (HH:mm)';

  @override
  String get uic08934ed => 'Limpar horário silencioso';

  @override
  String get uia61b1804 => 'Salvar intervalo';

  @override
  String get ui79d57a06 => 'Exceções avançadas';

  @override
  String get uiea0dd92d =>
      'Ative exceções de preferências por amigo ou por dispositivo.';

  @override
  String get ui2eed3132 => 'Exceções por amigo';

  @override
  String get ui99605347 => 'Permite regras de notificação por contato.';

  @override
  String get ui25d3a27d => 'Gerenciar regras de amigos';

  @override
  String ui8d39bbdf(String p0) {
    return '$p0 configuradas';
  }

  @override
  String get ui5c7cd9d8 => 'Exceções por dispositivo';

  @override
  String get ui3e9afb6a =>
      'Permite regras de notificação específicas por dispositivo de destino.';

  @override
  String get ui97aa1d3 => 'Gerenciar regras de dispositivos';

  @override
  String get ui760aaee6 => 'Notificações ativadas';

  @override
  String get ui43bcacf1 =>
      'As notificações continuam desativadas. Você pode ativá-las depois nas configurações do sistema.';

  @override
  String get uif66eef1d =>
      'Não foi possível salvar as preferências de notificação';

  @override
  String get uid5487daf => 'Regras de notificação de amigos';

  @override
  String get uif998f5a9 => 'Regras de notificação de dispositivos';

  @override
  String get ui340586f3 => 'Solicitações';

  @override
  String get uieb58d4c7 => 'Conclusão';

  @override
  String get uifff00206 =>
      'Controle a descoberta por usuário e e-mail, as solicitações e os bloqueios';

  @override
  String get uiedfc4af6 => 'Nenhum nome de usuário definido';

  @override
  String get uia9ac1cbb => 'Encontrar-me pelo nome de usuário';

  @override
  String get uia70e3092 =>
      'As pessoas podem encontrar sua conta pelo início do nome de usuário. Isso não muda a visibilidade na pesquisa por e-mail.';

  @override
  String get ui1ac70285 => 'Aceitar novas solicitações de amizade';

  @override
  String get ui432b5f5c =>
      'Desative para parar de receber novas solicitações por Encontrar pessoas e QR.';

  @override
  String get ui21e3bb05 => 'Mostrar meu status online';

  @override
  String get ui9e3aa962 =>
      'Desative para aparecer offline para os amigos enquanto usa o Zap.';

  @override
  String get ui987c7d5f => 'Desbloquear';

  @override
  String get ui1ed50feb => 'Todos os arquivos';

  @override
  String get ui277ef7e2 => 'Descartar os arquivos selecionados?';

  @override
  String get uifbcf46f0 =>
      'Você tem um lote de transferência pronto. Se sair agora, os arquivos selecionados serão removidos.';

  @override
  String get ui1e706c21 => 'Descartar';

  @override
  String get uid233d38c => 'Continuar editando';

  @override
  String get ui4dce18e => 'Selecionar arquivos';

  @override
  String get ui17ec53cb => 'Imagens';

  @override
  String get ui63609fed => 'Vídeos';

  @override
  String get ui88971439 => 'Áudio';

  @override
  String get ui8fcacbf2 => 'Docs';

  @override
  String get ui542fed8a => 'Pastas';

  @override
  String uifee74d6e(String p0, String p1) {
    return '$p0 selecionados - total $p1';
  }

  @override
  String get uib27e438d => 'Escolha os arquivos primeiro e depois um destino.';

  @override
  String get uie71d1b30 => 'Arquivos';

  @override
  String get uia6478e7c => 'Tamanho';

  @override
  String get ui7914d749 => 'Estimado';

  @override
  String get ui48d3f4c1 =>
      'Mais rápido no mesmo Wi-Fi, mais lento pela internet.';

  @override
  String get uif99fb30d => 'Remover arquivos inválidos';

  @override
  String get ui7c773c02 => 'Nenhum arquivo selecionado';

  @override
  String get uib1bca6e =>
      'Adicione arquivos ou uma pasta para montar um lote de transferência.';

  @override
  String get uife07306 => 'Nome';

  @override
  String get uid155d06d => 'Tipo';

  @override
  String get uieb66e456 => 'Caminho';

  @override
  String get ui8dd31791 => 'Concluído';

  @override
  String get uib7b36609 => 'Escolher destino';

  @override
  String get uidd45c7bb => 'Adicionar arquivos';

  @override
  String get uiee6f9829 => 'Escanear um QR code em vez disso';

  @override
  String get uiee58d1e6 => 'Arquivo inválido';

  @override
  String get uic554a193 => 'O tamanho do arquivo não é válido.';

  @override
  String get uif1892a1a => 'Arquivo muito grande';

  @override
  String ui3ee793bb(String p0) {
    return 'O tamanho máximo é $p0 GB.';
  }

  @override
  String get ui625e6b4b => 'Não é possível enviar deste dispositivo';

  @override
  String get ui15fdc3ba =>
      'Este dispositivo não consegue fazer conexões diretas. Atualize o Zap ou envie de outro dispositivo.';

  @override
  String get uia7785792 => 'É preciso ser amigo';

  @override
  String get uif572bb6b => 'Você só pode enviar arquivos para amigos.';

  @override
  String get ui1ad8fd82 => 'Lote muito grande';

  @override
  String uif1a39bc(String p0) {
    return 'O tamanho total passa de $p0 GB.';
  }

  @override
  String get uiad344b0c => 'O amigo parece offline';

  @override
  String ui6683a89c(String p0) {
    return '$p0 parece offline. Enviar a solicitação mesmo assim?';
  }

  @override
  String get ui95b82514 => 'Enviar mesmo assim';

  @override
  String get ui81d492e6 => 'Limite atingido';

  @override
  String ui2bdd8816(String p0, String p1, String p2) {
    return 'Você pode enviar até $p0 solicitação(ões) a cada $p1 para o mesmo destinatário. Tente novamente em $p2.';
  }

  @override
  String ui4ef954ed(String p0) {
    return '$p0 transferência(s) na fila';
  }

  @override
  String get ui6fb649ee =>
      'Não foi possível iniciar a transferência. Tente novamente.';

  @override
  String get uie3cc5c0a => 'Removido da fila';

  @override
  String get uifc966021 => 'Dispositivo não está pronto';

  @override
  String get uiae9f3da4 => 'Tente novamente em instantes.';

  @override
  String get ui9021f278 => 'Aguardando a conexão do remetente…';

  @override
  String get ui92243173 => 'Transferência aceita';

  @override
  String get ui6c1f346c => 'Solicitação já tratada';

  @override
  String get ui4896335f => 'Outro dispositivo aceitou ou recusou.';

  @override
  String get ui14d643a6 => 'Falha ao aceitar';

  @override
  String get uiae4bc148 => 'Abra o Zap e tente aceitar novamente em instantes.';

  @override
  String get ui9b539395 => 'Transferência concluída.';

  @override
  String get ui7c1c51d0 => 'O remetente interrompeu a transferência.';

  @override
  String get ui878b22e0 =>
      'O tempo esgotou aguardando o progresso do remetente.';

  @override
  String get uicdb373ba => 'Permissão negada ao ler o progresso do remetente.';

  @override
  String get ui7128e835 => 'Não foi possível ler o progresso do remetente.';

  @override
  String ui8abd0241(String p0) {
    return 'Recebendo de $p0';
  }

  @override
  String get ui38a50b10 => 'Usando seus padrões de recebimento salvos.';

  @override
  String get ui1aeb17a2 => 'Arquivos recebidos';

  @override
  String get uiaf565765 => 'Arquivo recebido';

  @override
  String get ui708f6d67 => 'Armazenamento insuficiente';

  @override
  String get ui9a8f1dc1 => 'Escolha outra pasta e tente novamente.';

  @override
  String get ui7b9999aa => 'Toque em Tentar novamente para continuar enviando.';

  @override
  String get uie8a961bd => 'Os arquivos originais não estão mais disponíveis.';

  @override
  String get ui18c6da5f =>
      'Os arquivos ausentes foram removidos desta nova tentativa.';

  @override
  String get ui8036af59 => 'Tentar novamente';

  @override
  String get ui34a5f472 => 'Aguardando aceitação…';

  @override
  String get uif5910557 => 'Enviar novamente';

  @override
  String get ui8d95e2ad => 'Tentar lote novamente';

  @override
  String get uia884d27c => 'A solicitação de transferência falhou';

  @override
  String get ui3688ca7f => 'Toque em Cancelar para parar';

  @override
  String get ui6437cb8b => 'Tentar conexão novamente';

  @override
  String get uie182a7a6 => 'A conexão direta está aberta.';

  @override
  String get ui5bfa2ae0 => 'O destinatário confirmou que o arquivo foi salvo.';

  @override
  String ui93faae63(String p0) {
    return 'Cancelado por $p0.';
  }

  @override
  String get ui7cbb7401 => 'Transferência cancelada.';

  @override
  String get ui9b839d1 =>
      'Permissão negada ao verificar o status da solicitação.';

  @override
  String get ui1bae747e =>
      'A solicitação de transferência não está mais disponível';

  @override
  String get ui61753079 => 'O destinatário não aceitou a transferência.';

  @override
  String get ui3434c2ff => 'O amigo não aceitou a transferência.';

  @override
  String get ui3e21cc4b => 'O amigo não aceitou a transferência';

  @override
  String get uia9b0c64 => 'Cancelado por você.';

  @override
  String get uidc1b10a2 => 'Cancelado por você';

  @override
  String get ui35eb80b5 => 'Transferência cancelada';

  @override
  String get uif93b3e8e => 'A conexão expirou. Tente novamente.';

  @override
  String get uidf515d7 => 'Cancelar transferência?';

  @override
  String uib454ab75(String p0) {
    return 'Isso vai interromper $p0 e encerrar a sessão atual.';
  }

  @override
  String get ui8228f82b => 'Manter transferência';

  @override
  String get ui5f355512 => 'Cancelar transferência';

  @override
  String get ui6d23bbbc => 'Interrompendo a transferência…';

  @override
  String get uib6e11c0e => 'Arquivo recebido';

  @override
  String get ui538b10e9 => 'Abrir';

  @override
  String get ui63890d31 => 'Mostrar na pasta';

  @override
  String get uia130993f => 'Outra transferência está em andamento';

  @override
  String get ui17da6d71 => 'Termine a transferência atual e tente novamente.';

  @override
  String ui10380094(String p0) {
    return 'Sessão atual: $p0';
  }

  @override
  String get ui3f5decad => 'Arquivo e histórico excluídos';

  @override
  String get uifd4a0565 => 'Removido do histórico';

  @override
  String get uia8594442 => 'O arquivo não está mais disponível';

  @override
  String get uibd78d3a1 => 'Abrir não está disponível nesta plataforma';

  @override
  String get ui7607c754 => 'Mostrar não está disponível nesta plataforma';

  @override
  String uie369b5f1(String p0) {
    return 'O dispositivo \"$p0\" reconectou. Retomando a transferência que falhou…';
  }

  @override
  String ui9dd9e17a(String p0) {
    return 'O amigo \"$p0\" está online. Retomando a transferência que falhou…';
  }

  @override
  String get ui9ed8952 => 'Os arquivos selecionados não estão mais disponíveis';

  @override
  String uic2540667(String p0) {
    return '$p0 arquivos preparados para reenvio';
  }

  @override
  String get uifed724f6 => 'Arquivo pronto. Escolha um destino para enviar.';

  @override
  String get uiba26331a => 'O lote não está mais disponível';

  @override
  String get uic658d87d => 'Os arquivos não estão mais disponíveis';

  @override
  String ui56056156(String p0) {
    return 'Enviando para $p0 novamente…';
  }

  @override
  String ui9a89f696(String p0) {
    return '$p0 arquivos';
  }

  @override
  String get uia2a24532 => 'Detalhes do arquivo e da transferência';

  @override
  String get uic6ad2d39 => 'Informações do arquivo';

  @override
  String get ui84aecf35 => 'Status no disco';

  @override
  String get ui789c166c => 'Disponível localmente';

  @override
  String get ui21b18e23 => 'Não está no dispositivo';

  @override
  String get uifd6a4df1 => 'Caminho de armazenamento';

  @override
  String get ui8f1204 => 'Informações da transferência';

  @override
  String get ui61fefc0a => 'Direção';

  @override
  String get ui1e9b3a8b => 'Arquivo enviado';

  @override
  String get uifb1b510 => 'Arquivo recebido';

  @override
  String get ui3d8e8284 => 'Outra parte';

  @override
  String get ui282db3b3 => 'Concluído em';

  @override
  String get ui6ed44af3 => 'Rota da transferência';

  @override
  String get uic2fe21db => 'Segurança';

  @override
  String get ui5a874e8 => 'Criptografia de ponta a ponta';

  @override
  String get uic01ba290 => 'Conexão padrão';

  @override
  String get uibd385078 => 'Copiado para a área de transferência';

  @override
  String get uiaf6bd13a => 'Retomar automaticamente ao reconectar';

  @override
  String get ui53557dd =>
      'Inicia a transferência automaticamente quando o outro dispositivo estiver online';

  @override
  String get ui210d68ec => 'Compartilhar comprovante';

  @override
  String get ui2514b55c => 'Reenviar arquivo';

  @override
  String get ui74b93237 => 'Comprovante exportado com sucesso';

  @override
  String get ui2094b3ad => 'Não foi possível exportar o comprovante';

  @override
  String get ui500bcacd => 'O caminho do arquivo é inválido';

  @override
  String get ui1acb7a85 => 'Não foi possível abrir o arquivo';

  @override
  String get ui8d6d2c2f => 'Falha ao abrir o arquivo';

  @override
  String get ui59caa9be => 'Não foi possível compartilhar o arquivo';

  @override
  String get ui3e890e04 => 'Abrir em…';

  @override
  String get ui4f856dd8 => 'Compartilhar';

  @override
  String get uiec24245 => 'Detalhes';

  @override
  String get uie3e47f => 'O arquivo não existe mais no disco';

  @override
  String get uiff50eb3 =>
      'Pré-visualização não suportada para este tipo de arquivo';

  @override
  String get ui7beee351 => 'Excluir arquivos';

  @override
  String ui91b42fd0(String p0) {
    return '$p0 transferências selecionadas serão excluídas permanentemente deste dispositivo e removidas do histórico.';
  }

  @override
  String get ui5797ea6a => 'Excluir';

  @override
  String get uie7409664 => 'Nenhuma transferência ainda';

  @override
  String get uie7ed6381 =>
      'Transferências concluídas, com falha, expiradas e canceladas aparecerão aqui para você abrir, reenviar e recuperar rapidamente.';

  @override
  String get ui3f5279c5 => 'Dados';

  @override
  String get ui9c85df05 => 'Abrir arquivo';

  @override
  String get ui136a35ae => 'Ver detalhes';

  @override
  String get uib26d54ce => 'Selecionar / Ação em massa';

  @override
  String get ui5f9ef9c3 => 'Remover do histórico';

  @override
  String get uicc200e59 => 'Desconhecido';

  @override
  String get uif333e253 => 'Criptografado';

  @override
  String get ui7d96597f => 'Histórico';

  @override
  String uic25fc0d8(String p0, String p1, String p2) {
    return '$p0 transferências  •  $p1 enviadas  •  $p2 de volume';
  }

  @override
  String get ui3813826e => 'Limpar histórico';

  @override
  String get uic8612678 => 'Excluir arquivo';

  @override
  String uiea033631(String p0) {
    return '\"$p0\" será excluído permanentemente deste dispositivo e removido do histórico.';
  }

  @override
  String get uid485938d => 'Abrir com…';

  @override
  String get ui1236df3e => 'Compartilhar arquivo';

  @override
  String get ui38781f66 => 'Reenviar lote';

  @override
  String get ui121c8c1e => 'Reenviar';

  @override
  String get ui5d8d5261 => 'Aceito automaticamente por dispositivo confiável';

  @override
  String uid2ed9494(String p0) {
    return 'Salvando em $p0';
  }

  @override
  String uiddec938b(String p0) {
    return 'Baixando $p0…';
  }

  @override
  String get ui7348bc60 =>
      'Preparando o dispositivo selecionado para receber automaticamente.';

  @override
  String get ui1c278f46 =>
      'O dispositivo destinatário confirmou que o arquivo foi salvo.';

  @override
  String get uibf2605b5 =>
      'O dispositivo destinatário não se conectou a tempo.';

  @override
  String get ui7ecf7d6a => 'A conexão expirou';

  @override
  String get ui9d6aad16 => 'Verifique sua rede e tente novamente.';

  @override
  String get ui57610f00 => 'Falha ao cancelar a transferência';

  @override
  String get ui7a27ff7d => 'Escanear código';

  @override
  String get ui912a6556 => 'Digitar código';

  @override
  String get ui5d7875 => 'Código ou link de conexão';

  @override
  String get uidb89a899 => 'Conectar';

  @override
  String ui69e2109a(String p0) {
    return 'Enviando para $p0';
  }

  @override
  String get ui213e90fa => 'Tentar novamente';

  @override
  String get ui14f08730 => 'Código manual';

  @override
  String get ui87f62cb7 => 'Verificando…';

  @override
  String get uicc19f4c0 => 'Meu código';

  @override
  String get ui9662f8e6 => 'Link copiado para a área de transferência';

  @override
  String get uia15f37e4 => 'Copiar link de conexão';

  @override
  String get ui8aa23e3f => 'Ocultar detalhes';

  @override
  String get uidc152062 => 'Mostrar detalhes';

  @override
  String get ui81adfaaa => 'Código de conexão copiado';

  @override
  String get ui26237259 =>
      'O código de conexão precisa começar com \"Zap://connect\"';

  @override
  String get uia726bd10 => 'Formato de código de conexão inválido';

  @override
  String get uid1dcc966 =>
      'Faltam informações obrigatórias no código de conexão';

  @override
  String get ui1db070cf =>
      'Faltam informações do usuário no código de conexão. Cole o link completo.';

  @override
  String uifeb00abc(String p0) {
    return 'Conectando a $p0…';
  }

  @override
  String get uidfbac333 =>
      'O dispositivo ainda não está registrado. Tente novamente em instantes.';

  @override
  String get ui91379574 => 'Você precisa entrar para conectar';

  @override
  String get ui70048249 => 'Falha ao processar o código de conexão';

  @override
  String get uic5358468 => 'Escanear QR code';

  @override
  String get uida059c79 => 'Aponte a câmera para um QR code do Zap';

  @override
  String ui330fe8a5(String p0) {
    return 'Enviar para $p0?';
  }

  @override
  String get ui86b3c8a8 =>
      'Confira o nome no outro dispositivo antes de enviar.';

  @override
  String get ui65293d55 => 'Conexão manual';

  @override
  String get uia16fe8e4 =>
      'A leitura de QR não está disponível nesta plataforma. Digite o código de conexão manualmente:';

  @override
  String get uicbc2fe2 => 'Código de conexão';

  @override
  String get uief97074d => 'Zap://connect?id=...';

  @override
  String get ui659f8cca => 'Permissão da câmera necessária';

  @override
  String get uid014e1bd =>
      'O acesso à câmera está bloqueado nas configurações do sistema. Abra as Configurações para ativá-lo ou digite o código de conexão manualmente.';

  @override
  String get uic55522fc =>
      'O acesso à câmera é necessário para escanear QR codes. Abra as Configurações para ativá-lo ou digite o código de conexão manualmente.';

  @override
  String get ui1336b4d6 => 'Abrir configurações';

  @override
  String get ui34462 => 'Digitar manualmente';

  @override
  String get uif96641ba => 'Selecione primeiro os arquivos para compartilhar';

  @override
  String get ui79b86482 => 'Selecionar dispositivo próximo';

  @override
  String get ui14c7dcec => 'Conectado com sua conta';

  @override
  String ui5f6451c1(String p0) {
    return 'Dispositivo $p0';
  }

  @override
  String get uiad97af38 => 'Aguardando a conexão ativa.';

  @override
  String get uidb6dc985 => 'Lote cancelado pelo usuário.';

  @override
  String ui24e3c7be(String p0) {
    return 'Arquivo ilegível ignorado: $p0';
  }

  @override
  String get uif5dcb0bb => 'Selecionar amigo';

  @override
  String get ui6d441aba => 'Conexão local indisponível';

  @override
  String get ui9620257b =>
      'Selecione um dispositivo próximo no mesmo Wi-Fi ou hotspot, ou escolha Internet.';

  @override
  String ui6e664a47(String p0) {
    return 'Usuário com o e-mail $p0 não encontrado';
  }

  @override
  String get ui567eaecc => 'Transferência recusada pelo destinatário.';

  @override
  String get ui5717ee8e =>
      'A solicitação aceita não tem dispositivo de destino.';

  @override
  String get ui28765aea => 'Sem resposta do destinatário.';

  @override
  String get uie1be7ddb => 'Pastas não são suportadas aqui';

  @override
  String get uia55cd584 =>
      'A seleção de pastas está disponível nas versões para celular e computador.';

  @override
  String get ui52b8bfaa => 'A pasta está vazia';

  @override
  String get uiaa3f8ce0 =>
      'Escolha uma pasta que contenha arquivos para compartilhar.';

  @override
  String get ui58742b43 => 'Pasta adicionada';

  @override
  String uiec8c7db2(String p0, String p1) {
    return '$p0 arquivos adicionados de $p1.';
  }

  @override
  String uicc0eb1a(String p0) {
    return '$p0 arquivos duplicados ignorados';
  }

  @override
  String get ui835808fb => 'Transferência iniciada';

  @override
  String ui856d5122(String p0, String p1) {
    return '$p0 arquivos na fila para $p1.';
  }

  @override
  String get ui300cf4c9 =>
      'Conecte os dois dispositivos ao mesmo Wi-Fi ou hotspot, ou escolha Internet.';

  @override
  String get uibdb86db1 => 'Escolha os arquivos primeiro';

  @override
  String get ui1d90bf8e =>
      'Escolha um ou mais arquivos antes de selecionar um destino.';

  @override
  String get ui894da8a3 => 'Você precisa entrar para enviar arquivos';

  @override
  String get uiee3b7825 => 'O reenvio recente não está disponível aqui';

  @override
  String get ui7898aac4 =>
      'Use o seletor normal para escolher arquivos no navegador.';

  @override
  String get uie6036a04 => 'O último arquivo não está mais disponível';

  @override
  String ui4757389d(String p0) {
    return 'Escolha outro arquivo para enviar para $p0.';
  }

  @override
  String get uie70470ef =>
      'Escolha um dispositivo no mesmo Wi-Fi ou hotspot, ou use Internet.';

  @override
  String get ui8aca607b => 'Aceito neste dispositivo.';

  @override
  String get uid365c52f => 'Aguardando conexão…';

  @override
  String get uia83cf3e4 => 'Login necessário';

  @override
  String get uifc27d663 => 'Entre antes de enviar arquivos.';

  @override
  String get ui141b4d41 => 'Verifique seu e-mail primeiro';

  @override
  String get ui82ed0536 =>
      'Confira sua caixa de entrada, verifique sua conta e tente novamente.';

  @override
  String get uic66ecba3 =>
      'Removida: limite máximo de transferências remotas ativas atingido.';

  @override
  String get ui9710b1e6 => 'Transferência removida';

  @override
  String ui222d636a(String p0) {
    return 'Limite de $p0 transferências remotas ativas atingido. A transferência mais antiga foi cancelada.';
  }

  @override
  String get uia20e7220 => 'Solicitação de arquivo recebida';

  @override
  String get ui9396bdf6 => 'Salvando na pasta selecionada.';

  @override
  String uif03a7352(String p0) {
    return 'Isso vai interromper $p0 e remover a conexão atual.';
  }

  @override
  String get ui7a1a59cc => 'Enviar para';

  @override
  String get ui792e2160 =>
      'Escolha um destinatário e depois selecione os arquivos.';

  @override
  String ui31d6d95d(String p0) {
    return 'Escolha um destinatário para $p0.';
  }

  @override
  String get uic627bfbe => 'Trocar arquivos';

  @override
  String get ui95bc003f => 'Pesquisar destinatários';

  @override
  String get ui301a1bca => 'Por perto';

  @override
  String get ui17b9f9c => 'Meus dispositivos';

  @override
  String get ui2db80312 => 'Recebimento direto por Wi-Fi indisponível';

  @override
  String get uif71092f2 =>
      'Este dispositivo não conseguiu iniciar o servidor de transferência local, então outros dispositivos não podem enviar para ele direto pelo Wi-Fi. Transferências pela internet continuam funcionando.';

  @override
  String get uid740be84 => 'Rota: socket LAN';

  @override
  String get ui44cad7a6 => 'Salvo neste dispositivo via LAN.';

  @override
  String get uif9663874 => 'Ignorado porque o arquivo já existe.';

  @override
  String get ui2b5d3fd5 => 'Salvo no dispositivo destinatário via LAN.';

  @override
  String ui32ab404a(String p0) {
    return 'Falha na transferência LAN: $p0';
  }

  @override
  String ui927195cc(String p0) {
    return 'Rota: socket LAN | $p0';
  }

  @override
  String uif0a4409(String p0, String p1) {
    return 'Rota: socket LAN | $p0 | $p1';
  }

  @override
  String get ui9dadb872 => 'Rota: Por perto nativo';

  @override
  String get ui5e6f1bf1 => 'Salvo neste dispositivo via Por perto nativo.';

  @override
  String get ui2a951d42 => 'Arquivo por perto recebido';

  @override
  String get ui48eddaf4 =>
      'O destinatário recusou a transferência Por perto nativa.';

  @override
  String get ui69cd4420 => 'Entre novamente para usar o Por perto.';

  @override
  String get ui54878ff8 =>
      'O Por perto precisa que este dispositivo termine o registro.';

  @override
  String get uif36a7f67 =>
      'O Por perto não pôde ser iniciado. Tente novamente.';

  @override
  String uic06fb671(String p0) {
    return 'Visível por perto por $p0';
  }

  @override
  String uib026ff84(String p0) {
    return 'O Por perto não pôde ser iniciado. $p0';
  }

  @override
  String get uif0447a17 =>
      'Conecte-se ao mesmo Wi-Fi ou hotspot para usar o Compartilhamento local.';

  @override
  String get uic52d5021 => 'O Por perto está pronto.';

  @override
  String get ui3b79aa8 => 'Cancelado pelo destinatário.';

  @override
  String get ui1a22b397 =>
      'Toque em Tentar novamente para continuar na mesma rede local.';

  @override
  String get ui584b2813 => 'Verificar dispositivo próximo';

  @override
  String get uie526e4a9 => 'O código confere';

  @override
  String get uiaef49b77 => 'A sessão Por perto expirou';

  @override
  String get ui1172895a =>
      'Abra o compartilhamento Por perto e tente novamente.';

  @override
  String get uibff05de0 => 'Por perto indisponível';

  @override
  String get ui7dd1497a => 'A transferência Por perto foi recusada';

  @override
  String get uic48aaa77 => 'Cancelar transferência?';

  @override
  String get ui76e862a => 'Continuar';

  @override
  String get ui8f6e8163 => 'Falha na transferência';

  @override
  String get ui8e848f3 =>
      'Não foi possível ler o arquivo selecionado nesta sessão.';

  @override
  String get ui993a9730 => 'LAN';

  @override
  String get ui7bfbbbbc => 'Direta';

  @override
  String get uibeea5c62 => 'Relé';

  @override
  String get uic0cc603d => 'Equilibrado';

  @override
  String get uie7f50dc1 => 'Otimizado para LAN';

  @override
  String get ui55e92233 => 'Otimizado para relé';

  @override
  String get uibecb56cc =>
      'Revise a transferência neste dispositivo para continuar.';

  @override
  String get ui8061cac0 => 'Transferência recebida';

  @override
  String ui66888157(String p0) {
    return '$p0 está pronto para revisão.';
  }

  @override
  String get uieaf9dad1 => 'Somente conexões diretas';

  @override
  String get uia966d0f0 =>
      'Os servidores de relé estão inacessíveis agora. As transferências usarão conexões diretas e podem falhar em redes restritas.';

  @override
  String uid66e00f2(String p0) {
    return 'Ação necessária: revise $p0';
  }

  @override
  String ui75655f13(String p0) {
    return '$p0 quer enviar um arquivo para você';
  }

  @override
  String get ui7f9bd4c => 'Não foi possível receber este arquivo';

  @override
  String get uia62c1875 => 'Não foi possível enviar este arquivo';

  @override
  String get uia4392345 => 'Recebendo';

  @override
  String get ui83fd00e9 => 'Enviando';

  @override
  String get uie84a8faf => 'Entregue';

  @override
  String get uiffb5b7dd => 'Aguardando o destinatário salvar';

  @override
  String get ui4d2c3701 => 'Avisa quando alguém quer enviar arquivos para você';

  @override
  String get ui5be345b4 =>
      'Mostra os arquivos enquanto são enviados ou recebidos';

  @override
  String get ui1d2c3b8b => 'Transferências finalizadas';

  @override
  String get uif92c11a3 => 'Avisa quando uma transferência termina ou falha';

  @override
  String get uiae17e2d0 => 'Atualizações de transferência ao vivo';

  @override
  String get ui9d70a4 =>
      'Mostra as transferências ativas como atualização ao vivo na barra de status';

  @override
  String get ui4f5a851d => 'Transferências em segundo plano';

  @override
  String get ui8cc7feb0 =>
      'Mantém as transferências em andamento enquanto o Zap está em segundo plano';

  @override
  String get ui682e977 => 'Outras atualizações';

  @override
  String get uid5e1cfac => 'Outras notificações do Zap';

  @override
  String get ui3ecdc898 => 'Transferência em andamento';

  @override
  String get uid63ab2d5 =>
      'Mantendo sua transferência em andamento em segundo plano';

  @override
  String get ui9ddc09b => 'Salvo neste dispositivo';

  @override
  String get uib3eed218 => 'Salvo no dispositivo destinatário';

  @override
  String get ui7d00138b => 'Transferência ativa neste dispositivo';

  @override
  String get uie51a102 => 'Transferência ativa para o destinatário';

  @override
  String get ui8877d311 => 'Abra o Zap para ver esta atualização';

  @override
  String ui76965f17(String p0, String p1) {
    return '$p0 quer enviar \"$p1\" para você';
  }

  @override
  String get ui2ac7a3f9 => 'Preparando para receber';

  @override
  String get uif74cf0e => 'Preparando a transferência';

  @override
  String get uic9854ac => 'Transferência recusada';

  @override
  String get uidb2a1cea => 'Falha ao aceitar a transferência';

  @override
  String get uif7b0257e => 'Falha ao recusar a transferência';

  @override
  String get ui4f748fdf => 'Solicitação de transferência';

  @override
  String get ui183bdd3 =>
      'Abra o Zap para concluir a aceitação desta transferência.';

  @override
  String get ui85d95242 =>
      'Abra o Zap para concluir a recusa desta solicitação.';

  @override
  String get uicc29904e =>
      'Não foi possível abrir o app a tempo. Tente compartilhar novamente.';

  @override
  String get uic5e1f8b =>
      'Wi-Fi direto indisponível: usando rota pela internet';

  @override
  String get ui126befb6 => 'Auto';

  @override
  String get ui8570d5 => 'Forçar direta';

  @override
  String get uid8ab261d => 'Forçar relé';

  @override
  String get ui7a9b0017 => 'Manter ambos';

  @override
  String get ui60d134c0 => 'Substituir existente';

  @override
  String get ui75072687 => 'Ignorar duplicado';

  @override
  String get ui3d54363b => 'Conexão autenticada pronta.';

  @override
  String get uie030dc74 => 'O teste expirou.';

  @override
  String get ui9dd9ee2a =>
      'O envio por LAN falhou depois que a transferência começou';

  @override
  String get ui28b223a8 => 'Local';

  @override
  String get uida0f373 => 'Remoto';

  @override
  String get ui96668938 =>
      'Prefere uma conexão local; caso contrário, usa a internet.';

  @override
  String get ui328845a1 =>
      'Use o mesmo Wi-Fi ou hotspot. Sem recorrer à internet.';

  @override
  String get ui2ea7ce3d =>
      'Use uma conexão com a internet para alcançar outro dispositivo.';

  @override
  String ui9cbdb4d(String p0, String p1) {
    return 'Falha ao enviar \"$p0\" para $p1';
  }

  @override
  String ui77b9c131(String p0, String p1) {
    return 'Falha ao receber \"$p0\" de $p1';
  }

  @override
  String get ui3352afdc => 'Pendente';

  @override
  String get ui383a8dc6 => 'Aguardando aceitação';

  @override
  String get ui41d09a60 => 'Aceita';

  @override
  String get ui30e84ec7 => 'Conectando';

  @override
  String get uiabc58ffc => 'Transferindo';

  @override
  String get uif47b555d => 'Recuperando';

  @override
  String get uiec88aab2 => 'Concluída';

  @override
  String get ui5579c3d4 => 'Falhou';

  @override
  String get uia62b09bc => 'Cancelada';

  @override
  String get ui478d190e => 'Não verificado';

  @override
  String get uic89721e5 => 'Verificado';

  @override
  String get uicfc2598b => 'Falha na verificação';

  @override
  String get uife5bd142 => 'Verificação ignorada';

  @override
  String get uif7f62b49 => 'Depois';

  @override
  String get ui8614a9ee => 'Ativar';

  @override
  String get ui2e823442 => 'Receber';

  @override
  String get uic4e23f84 => 'Mostrar QR code';

  @override
  String get ui3bc0e3b7 => 'Escaneie para conectar';

  @override
  String get ui3dd0a1d9 =>
      'Escolha um arquivo e envie para outro dispositivo da sua conta.';

  @override
  String get uie13c6bd0 =>
      'Escaneie primeiro e escolha os arquivos só depois que um dispositivo for encontrado.';

  @override
  String get uic0a8e29e =>
      'Escolha um arquivo e envie para um dos seus contatos.';

  @override
  String get ui2fce5efe =>
      'Deixe seus próprios dispositivos escanearem e se conectarem rapidamente.';

  @override
  String get ui90344cd2 => 'Recebimento por perto interrompido';

  @override
  String get uib3e104e6 =>
      'Este dispositivo não está mais visível na rede local.';

  @override
  String get uid9b1545a => 'Recebimento por perto ativado';

  @override
  String get uidb25d2e4 =>
      'Este dispositivo fica visível na mesma rede local por 15 minutos.';

  @override
  String get ui37c9f0fa => 'Usar a internet';

  @override
  String get ui6a7bbb34 => 'Adicionar amigo';

  @override
  String get uiaff0c27f => 'Opções de conexão';

  @override
  String get uiafa6c0a3 => 'Pesquisar novamente';

  @override
  String get uib46dd872 => 'Não foi possível pré-visualizar este conteúdo.';

  @override
  String get ui658f3664 => 'Copiar';

  @override
  String get ui173a8def => 'Abrir link';

  @override
  String get ui1ecc4ef9 => 'Não foi possível abrir este link.';

  @override
  String get ui6d2a6275 =>
      'Seu rascunho atual será substituído por este texto ou link.';

  @override
  String get uiff76963e =>
      'Não foi possível preparar este conteúdo. Tente novamente.';

  @override
  String get ui8cffd9d1 => 'Texto ou link HTTP/HTTPS';

  @override
  String get uif2d8afbf => 'Escolher destinatário';

  @override
  String get ui98bfff6f => 'Preparando';

  @override
  String get uic9450e48 => 'Aguardando';

  @override
  String get ui299ee3d4 => 'Verificando';

  @override
  String get uied8ccc73 => 'Preparando canal seguro';

  @override
  String get ui4a737cc6 => 'Aguardando confirmação do outro dispositivo';

  @override
  String get uib0a79728 => 'Movendo os arquivos';

  @override
  String get uic9bf778 => 'Verificando a integridade';

  @override
  String get ui6dc68a8b => 'Comprovante disponível no Histórico';

  @override
  String get ui675d458e => 'Tente novamente pelos botões de ação';

  @override
  String get ui5207cfce => 'Retome ou reenvie pelo Histórico';

  @override
  String get ui59ec076 => 'É necessária uma atualização para continuar.';

  @override
  String get ui5edca568 => 'O app está atualizado.';

  @override
  String get ui40c424d6 =>
      'O estado de atualização do app ainda não foi carregado.';

  @override
  String get ui27b05f68 => 'Verificando atualizações';

  @override
  String get ui825b7695 => 'Atualização obrigatória';

  @override
  String get uibbbbda26 => 'Reiniciar para atualizar';

  @override
  String get ui676409df => 'Atualização disponível';

  @override
  String get ui889579c => 'Não foi possível iniciar a atualização';

  @override
  String uib883fc60(String p0) {
    return 'Falha na função da nuvem (HTTP $p0)';
  }

  @override
  String get ui4941342a =>
      'A operação expirou. Verifique a conexão e tente novamente.';

  @override
  String get uia7c8539 => 'Rede indisponível. Reconecte e tente novamente.';

  @override
  String get ui20fb27c9 =>
      'Falha no acesso ao armazenamento. Verifique a disponibilidade do arquivo e as permissões.';

  @override
  String get ui79280c61 =>
      'É necessária uma permissão para continuar. Atualize as configurações de acesso.';

  @override
  String get ui7fc42596 =>
      'O serviço está temporariamente indisponível. Tente novamente em breve.';

  @override
  String get ui73a78f5c =>
      'Acesso negado. Verifique as permissões da conta e tente novamente.';

  @override
  String get ui4877bc61 =>
      'A autenticação expirou. Entre novamente e tente de novo.';

  @override
  String get uib61a81f9 =>
      'Não foi possível acessar o serviço. Verifique a conexão e tente novamente.';

  @override
  String get uibaf32f26 =>
      'O serviço está indisponível no momento. Tente novamente em instantes.';

  @override
  String get uib3e407d5 =>
      'Problema de rede detectado. Verifique a conexão e tente novamente.';

  @override
  String get ui6a8b7280 =>
      'O serviço está indisponível agora. Tente novamente em breve.';

  @override
  String get ui4670fe76 =>
      'Entrada inválida ou dados não suportados. Verifique e tente novamente.';

  @override
  String get uif7eb6dc4 => 'Tempo esgotado';

  @override
  String get uiddf203fe =>
      'As atualizações não estão disponíveis nesta versão.';

  @override
  String get ui23ca2c1c =>
      'Use uma versão de lançamento do Shorebird para testar atualizações no app.';

  @override
  String get uia96577a4 => 'O app já está atualizado.';

  @override
  String get uib37ba663 => 'Atualização disponível.';

  @override
  String get ui2ea337a6 =>
      'O Shorebird ainda não informa o tamanho do patch nem o progresso do download.';

  @override
  String get ui429ca228 => 'Atualização baixada com sucesso.';

  @override
  String ui4f0090fc(String p0) {
    return 'O patch $p0 está pronto e será aplicado após reiniciar.';
  }

  @override
  String get uia7fb6121 => 'Reinicie o app para aplicar o patch baixado.';

  @override
  String get uibe6379ec =>
      'Uma atualização baixada está aguardando para ser aplicada.';

  @override
  String uidd414563(String p0) {
    return 'O patch $p0 está pronto. Reinicie o app para concluir a atualização.';
  }

  @override
  String get ui2aebbf4 => 'Reinicie o app para concluir a atualização.';

  @override
  String get ui910d6c54 => 'Rastreamento de pilha:';

  @override
  String get uicb4844e6 => 'Recusar';

  @override
  String get ui744f18ca => 'Aceitar selecionados';

  @override
  String uia8ce5bdf(String p0) {
    return 'Espaço livre: $p0';
  }

  @override
  String get ui539307de => 'Downloads';

  @override
  String get uif8f3c436 => 'Outros arquivos';

  @override
  String get ui6749c5ea => 'Digite algum texto ou um link.';

  @override
  String get ui403528f5 => 'O texto deve ter 64 KiB ou menos.';

  @override
  String get uibafcdd26 => 'Digite um link HTTP ou HTTPS válido.';

  @override
  String get ui93a27e55 => 'Falha na redefinição';

  @override
  String get ui743c7de0 => 'Tente novamente.';

  @override
  String get uib62966b7 => 'Falha no login';

  @override
  String get uibb5088ab => 'Falha no reenvio';

  @override
  String get ui5a5fd5d => 'Tente novamente em breve.';

  @override
  String get ui6dc44571 => 'Falha ao atualizar';

  @override
  String get uicd97d886 => 'Falha no cadastro';

  @override
  String get uia57007d7 => 'Não foi possível atualizar o nome';

  @override
  String get uia636709e => 'Não foi possível enviar os logs';

  @override
  String get uiddf4f36b =>
      'Verifique o acesso ao armazenamento e tente novamente.';

  @override
  String get ui68939bad => 'Não foi possível limpar os logs';

  @override
  String get ui96b112a1 => 'Não foi possível atualizar as configurações';

  @override
  String get uif74b459a => 'Não foi possível desbloquear o usuário';

  @override
  String get ui433d7a46 =>
      'Não foi possível aceitar a solicitação de transferência.';

  @override
  String get uidab04c8e => 'Tente cancelar novamente.';

  @override
  String get ui111d6118 => 'Falha ao limpar o histórico';

  @override
  String get uid85891e0 => 'Não foi possível remover o item';

  @override
  String get ui37b532df => 'Não foi possível preparar o reenvio';

  @override
  String get ui659e4021 =>
      'Verifique a disponibilidade dos arquivos e tente novamente.';

  @override
  String get ui9a1e579f => 'Falha na transferência remota';

  @override
  String get ui43abdc9 =>
      'Verifique a conexão e a disponibilidade do destino e tente novamente.';

  @override
  String get ui4593fae8 => 'Falha ao localizar o usuário';

  @override
  String get ui6631dde3 => 'Verifique o e-mail e a conexão e tente novamente.';

  @override
  String get ui91d68789 => 'Falha ao escolher arquivos';

  @override
  String get ui2194336e =>
      'Verifique o acesso ao armazenamento e tente novamente.';

  @override
  String get ui939972b6 => 'Falha ao escolher a pasta';

  @override
  String get uif99572e0 =>
      'Verifique as permissões de acesso à pasta e tente novamente.';

  @override
  String get ui6e13cbcb => 'Verifique a conexão e tente enviar novamente.';

  @override
  String get uiff9fd14e =>
      'Verifique a disponibilidade do destinatário e tente novamente.';

  @override
  String get ui5f8d9a4a =>
      'A transferência Por perto não pôde ser iniciada. Tente novamente.';

  @override
  String get uia79b77ff =>
      'Não foi possível alcançar o dispositivo de destino. Tente novamente em instantes.';

  @override
  String get ui55c5943a => 'Falha na transferência Por perto';

  @override
  String get uiebb598e8 =>
      'Verifique se os dois dispositivos estão na mesma rede e tente novamente.';

  @override
  String get ui5dd76094 =>
      'Ocorreu um erro inesperado. A equipe foi notificada.';

  @override
  String get ui14515e31 => 'Dispositivo desconhecido';

  @override
  String get uicc810ae4 => 'Compartilhar link copiado';

  @override
  String get ui27e1123 => 'Compartilhar texto copiado';

  @override
  String get ui4b0fd830 => 'Toque em × para dispensar';

  @override
  String get uibbd12f21 => 'Compartilhamento direto entre dispositivos';

  @override
  String get uib71d4612 =>
      'Selecione fotos, vídeos ou pastas para enviar diretamente a dispositivos próximos ou amigos.';

  @override
  String get uicb7a044f => 'Visível para amigos';

  @override
  String get uidbaec539 => 'Oculto: toque para ficar visível';

  @override
  String get uia9789e95 => 'Atualização do Zap';

  @override
  String get ui642d8934 => 'Verificar atualizações';

  @override
  String get uiedd06259 => 'Versão indisponível';

  @override
  String ui1609c444(String p0) {
    return 'Versão atual: $p0';
  }

  @override
  String get ui6f2c7466 => 'Ao continuar, você concorda e aceita nossa';

  @override
  String get ui2526541f => 'Política de Privacidade';

  @override
  String get uid63843d4 => 'Transfira na velocidade da luz';

  @override
  String get uic47c37c8 => 'Offline';

  @override
  String get uid0efcbee => 'Aceitar todas';

  @override
  String get ui60937e5e => 'Recusar todas';

  @override
  String get uiccc53ed6 => 'Desfavoritar';

  @override
  String get ui7c6c19ed => 'Favoritar';

  @override
  String ui75995d2b(String p0) {
    return '$p0 · Pendente';
  }

  @override
  String get uic197c7e2 => 'Pular';

  @override
  String get ui1742fd3e => 'MacBook Pro';

  @override
  String get ui8d5a8c84 => 'Pronto para receber';

  @override
  String get uif3e05a2c => 'Pixel 9 do Alex';

  @override
  String get ui5f1c1daf => 'Mesma rede Wi-Fi';

  @override
  String get uib8b931bf => 'Vacation_RAW';

  @override
  String get uiaed3c5d8 => '48 arquivos · 4,8 GB';

  @override
  String get uia36eb1db => 'Project_Film_4K.mov';

  @override
  String get uifb771552 => 'ProRes · 8,2 GB';

  @override
  String get uie427b7c => 'Verificado de ponta a ponta';

  @override
  String get ui959e38be => 'Código de segurança:';

  @override
  String get uic02ae80 => 'As transferências nunca saem da sua rede local';

  @override
  String get ui694c5671 => '58 MB/s';

  @override
  String get uibdaa9426 => '3,2 GB de 4,5 GB';

  @override
  String get uife5eef91 => '18 s restantes';

  @override
  String get uia143683f =>
      'Isso exclui permanentemente sua conta, seu perfil e os metadados de transferências. Digite DELETE para liberar a ação final.';

  @override
  String get ui819f3fe => 'Seus dados';

  @override
  String get uib307f160 =>
      'Gere um pacote com as configurações da sua conta e as estatísticas de metadados de transferências.';

  @override
  String uic748bef3(String p0) {
    return 'Última solicitação: $p0';
  }

  @override
  String get uib10d4f4e =>
      'Depois de excluir sua conta, não há como voltar atrás.';

  @override
  String get uia620b366 => 'Dúvidas ou solicitações de dados?';

  @override
  String get ui3d2097b4 => 'Primeira configuração';

  @override
  String get ui32e60e16 => 'Termino depois';

  @override
  String get uib281961f => 'Mais coisas para experimentar';

  @override
  String get ui603ef3f7 => 'Atividade e armazenamento';

  @override
  String get ui6a180d15 => 'Gerenciar arquivos';

  @override
  String uif8c2e14f(String p0, String p1) {
    return 'O Zap moveu $p0 em $p1 transferências.';
  }

  @override
  String get ui7ca39490 => 'Todos os sistemas ativos';

  @override
  String get ui77006e3e => 'Configuração do sistema';

  @override
  String get ui884edc85 => 'Você já pode enviar e receber arquivos na hora.';

  @override
  String get ui72bb6e29 =>
      'Conceda as permissões necessárias abaixo para ativar o compartilhamento por perto.';

  @override
  String ui917dae9(String p0, String p1) {
    return '$p0 de $p1 configurados';
  }

  @override
  String get ui7da450dc =>
      'Escolha como o Zap roteia sua conexão e configure servidores STUN/TURN personalizados.';

  @override
  String get uie352a53a => 'Minimizar para a bandeja';

  @override
  String get uief198661 => 'Sair do app';

  @override
  String get uib4bb78d9 => 'Escolher avatar';

  @override
  String get ui6e3c0713 => 'Escolher cor de fundo';

  @override
  String get uif9528907 =>
      'Controle a permissão do sistema separadamente das três categorias de alerta abaixo.';

  @override
  String get ui97c1cc57 =>
      'As notificações do sistema estão bloqueadas, então estas preferências serão aplicadas quando a permissão for restaurada.';

  @override
  String get ui83fd046f => 'Visibilidade na pesquisa por e-mail';

  @override
  String get ui1fc1a882 => 'Pessoas bloqueadas';

  @override
  String get ui4a4ae4ba => 'Ninguém está bloqueado no momento.';

  @override
  String get uic2c76cb1 => 'Editar';

  @override
  String get ui138f40b0 => 'Procurar arquivos';

  @override
  String get ui43efba47 =>
      'Escolha fotos, vídeos, documentos ou arquivos compactados';

  @override
  String get uif4acc73a => 'Pronto para escolher o destino';

  @override
  String get ui74a0ae7 => 'Monte sua fila de envio';

  @override
  String uid7a29917(String p0) {
    return '$p0 arquivos estão sem caminho. Remova ou substitua antes de enviar.';
  }

  @override
  String get ui13d0aec => '0 arquivos · 0 KB';

  @override
  String uic4eeaa73(String p0, String p1) {
    return '$p0 prontos | $p1';
  }

  @override
  String get ui3bef723f => 'Nenhum detalhe disponível';

  @override
  String get ui72a02209 => 'Nenhum arquivo de mídia encontrado';

  @override
  String get ui927aaf9a => 'Falha ao reproduzir o vídeo';

  @override
  String get uibcade02b => 'Estatísticas';

  @override
  String ui3826ddde(String p0) {
    return '$p0 selecionados';
  }

  @override
  String get ui2124c3c5 => 'Volume em 7 dias';

  @override
  String uidfa4f7c7(String p0) {
    return 'Máx.: $p0';
  }

  @override
  String get uibba2a3f0 => 'Mostrar';

  @override
  String get uiade3b28d => 'Excluir arquivo e histórico';

  @override
  String uiece34790(String p0, String p1) {
    return '$p0 • $p1 arquivo';
  }

  @override
  String get ui8300979f => 'Resumo do lote';

  @override
  String get uiee83229e => 'Resumo da transferência';

  @override
  String get uic5f11e28 => 'Transferência concluída com sucesso';

  @override
  String get ui1b927d2 => 'Enviado para:';

  @override
  String get ui72ad2498 => 'Recebido de:';

  @override
  String get uib4a5eeab => 'Leitura pela câmera indisponível';

  @override
  String get ui4bc33d06 =>
      'Digite o código de conexão mostrado no outro dispositivo para parear e enviar seus arquivos.';

  @override
  String get ui21350d43 => 'Conexão estabelecida';

  @override
  String get uicba1427f => 'Escaneando o QR de conexão…';

  @override
  String get uid781bc61 => 'Ainda não é possível mostrar seu código';

  @override
  String get ui9391d555 =>
      'Finalizando a configuração deste dispositivo. Tente novamente em instantes.';

  @override
  String get ui90a7e9cd =>
      'Entre no Zap para que dispositivos próximos possam verificar que é você mesmo.';

  @override
  String ui7d564449(String p0) {
    return 'Dispositivo: $p0';
  }

  @override
  String ui58007d04(String p0) {
    return 'Usuário: $p0';
  }

  @override
  String get uifd349395 => 'Nenhum dispositivo próximo disponível no momento';

  @override
  String get ui5808e843 => 'Por perto local';

  @override
  String get ui5c29b1fb => 'Nenhum amigo encontrado';

  @override
  String ui1cae4d3b(String p0) {
    return 'Aceito automaticamente de $p0: a transferência está começando';
  }

  @override
  String ui6199fa64(String p0) {
    return 'Compare este código com $p0 antes de enviar.';
  }

  @override
  String ui5455f616(String p0) {
    return 'Peça para $p0 confirmar este código antes de receber arquivos.';
  }

  @override
  String ui4289de6b(String p0) {
    return 'Interromper $p0 agora? Os dados parciais serão removidos e a transferência não será retomada.';
  }

  @override
  String get uif174705b => 'Ativar atualizações na barra de status';

  @override
  String get ui1d350ed9 =>
      'Acompanhe o progresso das transferências em tempo real no chip da barra de status e nas notificações contínuas.';

  @override
  String get ui4da23db0 => 'Escolha um destinatário e depois os arquivos';

  @override
  String get uib7833b1d =>
      'Escolha os arquivos primeiro e depois para onde enviar.';

  @override
  String get ui5ba40b6c =>
      'Escolha como outros dispositivos devem enviar arquivos para este.';

  @override
  String get ui9a76fea7 => 'Transferências ativas';

  @override
  String get ui4e66f4c5 => 'Nenhum destinatário disponível';

  @override
  String get ui18f82bd3 =>
      'Conecte os dois dispositivos ao mesmo Wi-Fi ou hotspot e abra o Zap. O modo local não recorre à internet.';

  @override
  String get uid3ffc33f =>
      'Conecte os dois dispositivos à internet e abra o Zap. Adicione um amigo ou escaneie o QR code dele para conectar.';

  @override
  String get ui76d1b7d7 =>
      'Abra o Zap em outro dispositivo. Use o mesmo Wi-Fi para uma conexão local ou adicione um amigo para enviar pela internet.';

  @override
  String get ui8fd4cc07 => 'Atividade recente';

  @override
  String get uia475d9f3 => 'Ver tudo';

  @override
  String get ui1b4eb2a => 'Automático (recomendado)';

  @override
  String get ui3e142d5e => 'Texto';

  @override
  String get ui8e08e589 => 'Link';

  @override
  String ui7e289577(String p0, String p1) {
    return 'Arquivo $p0 de $p1';
  }

  @override
  String get uide98eb3e => 'Não foi possível mostrar esta tela:';

  @override
  String get uif1c67ab1 => 'Salvar em';

  @override
  String get uief87c8fb => 'Se o arquivo já existir';

  @override
  String get uic6e4fcbf =>
      'As próximas solicitações usarão sua pasta salva e sua regra para duplicados.';

  @override
  String ui3f51462b(String p0) {
    return 'Tamanho selecionado: $p0';
  }

  @override
  String get ui823681e8 => 'Arquivos para receber';

  @override
  String uie7855fa0(String p0, String p1) {
    return '$p0/$p1 selecionados';
  }

  @override
  String uic75b62f6(String p0, String p1) {
    return '$p0 arquivos · $p1';
  }

  @override
  String get ui52f50eae => 'Início';

  @override
  String get ui6de87ae9 => 'Fraca';

  @override
  String get ui82fa0d53 => 'Razoável';

  @override
  String get ui7a8c7df8 => 'Boa';

  @override
  String get uidad409a => 'Forte';

  @override
  String get ui1b9ae0bb => 'English';

  @override
  String get ui6afed25 => 'Tema claro pergaminho quente';

  @override
  String get ui55e3ba2f => 'Tema escuro carvão profundo';

  @override
  String get uif6fe6860 => 'Preto OLED puro';

  @override
  String get ui6a4179d8 => 'Nenhuma permissão extra necessária';

  @override
  String get ui3966b4e5 =>
      'Este dispositivo pode mostrar alertas do Zap sem uma solicitação de notificação separada.';

  @override
  String get ui59a6ebea => 'Notificações ativadas';

  @override
  String get uiab0ffc47 =>
      'Os alertas de transferência estão ativados neste dispositivo.';

  @override
  String get uibdb15edc => 'Notificações desativadas';

  @override
  String get ui81aead6b =>
      'Ative-as para receber solicitações de transferência e alertas de progresso.';

  @override
  String get ui3fe0ca70 => 'Bloqueadas nas configurações do sistema';

  @override
  String get uiea76c8ab =>
      'Abra as configurações do sistema para ativar as notificações novamente.';

  @override
  String get ui79d04770 => 'Ver histórico';

  @override
  String get ui4e4885ac => 'Ver comprovante';

  @override
  String get ui5353e207 => 'Transferência do Zap';

  @override
  String get uid48ce16f => 'Preparando para receber…';

  @override
  String get uid6a53243 => 'Ação necessária neste dispositivo';

  @override
  String get ui67dde974 => 'Solicitação recebida';

  @override
  String get ui444dd63a => 'Preparando o envio';

  @override
  String get ui349f4172 => 'Transferência de saída';

  @override
  String get uie6cbf045 => 'Conectando ao remetente';

  @override
  String get ui980aa8d3 => 'Conectando ao destinatário';

  @override
  String get ui1c282c33 => 'Aceita. Aguardando o remetente';

  @override
  String get ui92a54e06 => 'Aguardando aprovação';

  @override
  String get ui38be57e4 => 'Recebendo neste dispositivo';

  @override
  String get ui5d93a339 => 'Enviando ao destinatário';

  @override
  String get ui6e0a640c => 'Retomando o recebimento';

  @override
  String get uif4f6d601 => 'Retomando o envio';

  @override
  String get uid285f18e => 'Salvando neste dispositivo';

  @override
  String get uia613a292 => 'Aguardando o destinatário confirmar que salvou';

  @override
  String get ui652ef2f5 => 'Finalizando o recebimento';

  @override
  String get ui4a9494b6 => 'Finalizando o envio';

  @override
  String get ui699ef19 => 'Transferência concluída';

  @override
  String get ui36df4431 => 'Arquivo existente mantido neste dispositivo';

  @override
  String get ui3bd2fc46 => 'O destinatário manteve o arquivo existente';

  @override
  String get uia5d944ca => 'Transferência ignorada';

  @override
  String get uia16b60bf => 'Não foi possível salvar neste dispositivo';

  @override
  String get ui1cd10190 => 'O destinatário não conseguiu salvar o arquivo';

  @override
  String get ui5290260f => 'Transferência interrompida';

  @override
  String get uid95075eb => 'Atualização da transferência';

  @override
  String get ui9e437c74 => 'Na fila';

  @override
  String get ui86e0e3ee => 'Finalizando';

  @override
  String get uiSidebarExpand => 'Expandir barra lateral';

  @override
  String get uiSidebarCollapse => 'Recolher barra lateral';

  @override
  String get uiManageSavedDevice => 'Gerenciar dispositivo salvo';

  @override
  String get uiRemoveSavedDevice => 'Remover dispositivo salvo';

  @override
  String uiQueuePosition(String p0) {
    return 'Fila nº $p0';
  }

  @override
  String get uiaf34335c => 'Internet';

  @override
  String get ui62fda38d => 'Como se conecta';

  @override
  String get ui4b91d34b => 'Usar a internet';

  @override
  String get uic5f1f3fb =>
      'Por perto quando possível; caso contrário, pela internet.';

  @override
  String get ui982b5338 =>
      'Somente o mesmo Wi-Fi ou hotspot. Não precisa de internet.';

  @override
  String get ui1b5b590f =>
      'Funciona em qualquer lugar onde os dois dispositivos estejam online.';

  @override
  String get uie99bd022 => 'Procurando dispositivos…';

  @override
  String get uie3f24339 =>
      'Abra o Zap no seu outro dispositivo ou adicione um amigo.';

  @override
  String get uife31b3f8 =>
      'Abra o Zap em um dispositivo no mesmo Wi-Fi ou hotspot.';

  @override
  String get ui13820c38 =>
      'Adicione um amigo ou escaneie o QR code dele para conectar.';

  @override
  String get uifd8a0849 => 'Tudo o que você enviar ou receber aparece aqui.';

  @override
  String uif61870e7(String p0) {
    return '$p0 transferências em andamento';
  }

  @override
  String get ui502b7d7a => 'Mantenha o Zap aberto até terminar';

  @override
  String get ui1aed6aaa =>
      'O iOS pausa as transferências cerca de 30 segundos depois que você sai do app.';

  @override
  String get ui5d0f1e01 => 'Solte os arquivos para enviar';

  @override
  String get ui32d7a557 => 'Ignorada';

  @override
  String get uif050c067 => 'Recusada';

  @override
  String get uid29421ef => 'Nenhum resultado';

  @override
  String get uic7dd223e => 'Nada corresponde à sua pesquisa ou aos filtros.';

  @override
  String get ui240d53c9 => 'Limpar filtros';

  @override
  String get ui4c107cc7 => 'Pesquisando transferências antigas…';

  @override
  String get uie7c0775e => 'Hoje';

  @override
  String get ui93ae68c7 => 'Ontem';

  @override
  String get uif0a1b2c3 => 'Selecionar pasta para compartilhar';

  @override
  String ui3c9d5e71(String p0) {
    return '$p0 item(ns) ilegível(is) ignorado(s)';
  }

  @override
  String ui7a2e4b90(String p0) {
    return 'Analisando pasta… $p0 arquivos';
  }

  @override
  String get uid4e6f803 =>
      'Compartilhe com seus dispositivos e amigos pela internet.';

  @override
  String get uiSenderCancelled => 'O remetente cancelou';

  @override
  String get uiChooseReceiveFolder =>
      'Escolha onde salvar os arquivos recebidos';

  @override
  String get uiVerifyEmailPending =>
      'Ainda não verificado. Abra o link do e-mail que enviamos e verifique de novo. Pode levar um minuto, então confira também a pasta de spam.';

  @override
  String get uiVerifyEmailWrongAddress => 'Endereço errado?';

  @override
  String get uiVerifyEmailUseDifferent => 'Usar outro e-mail';

  @override
  String get uiTransferSendingNow => 'Enviando…';

  @override
  String get uiTransferReceivingNow => 'Recebendo…';

  @override
  String get uiTransferSending => 'Enviando';

  @override
  String get uiTransferReceiving => 'Recebendo';

  @override
  String uiTransferTimeLeft(String p0) {
    return 'Faltam cerca de $p0';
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
  String get uiTransferWaitingForSender => 'Aguardando o remetente';

  @override
  String uiTransferWaitingForNamed(String p0) {
    return 'Aguardando $p0 enviar';
  }

  @override
  String get uiTransferFailedSendHint =>
      'A conexão caiu antes de concluir este arquivo. Você pode enviá-lo novamente pelo Histórico.';

  @override
  String get uiTransferFailedReceiveHint =>
      'A conexão caiu antes de concluir este arquivo. Peça ao remetente para enviá-lo novamente.';

  @override
  String get uiTargetNearbyDevice => 'Dispositivo próximo';

  @override
  String get uiTargetOnYourNetwork => 'Na sua rede';

  @override
  String get uiTargetCloseBy => 'Por perto';

  @override
  String get uiTargetOpenZapOnDevice => 'Abra o Zap neste dispositivo';

  @override
  String get uiTargetOnYourWifi => 'No seu Wi-Fi';

  @override
  String get uiTargetNotFoundNearby => 'Ainda não encontrado por perto';

  @override
  String get uiTargetOverInternet => 'Pela internet';

  @override
  String get uiTargetOfflineRequest => 'Offline · receberá uma solicitação';

  @override
  String get uiTargetFriendFallback => 'Amigo';

  @override
  String get uiTargetRoleMyDevice => 'Meu dispositivo';

  @override
  String get uiTargetAvailable => 'Disponível';

  @override
  String get uiModeAutoSummary =>
      'Conecta automaticamente: por perto quando possível; caso contrário, pela internet.';

  @override
  String get uiHotspotHelpLink => 'Sem Wi-Fi? Use um hotspot';

  @override
  String get uiHotspotHelpTitle => 'Compartilhe sem Wi-Fi';

  @override
  String get uiHotspotHelpIntro =>
      'O hotspot de um celular pode ser a rede. O Zap envia direto entre os dois dispositivos.';

  @override
  String get uiHotspotStepTurnOn =>
      'Em um celular, ative o hotspot nas Configurações.';

  @override
  String get uiHotspotStepJoin =>
      'No outro dispositivo, conecte-se à rede Wi-Fi desse hotspot.';

  @override
  String get uiHotspotStepOpen =>
      'Abra o Zap nos dois. O outro dispositivo aparece em Por perto.';

  @override
  String get uiHotspotHelpNoData =>
      'Os arquivos enviados assim não usam dados móveis.';

  @override
  String get uiHotspotHelpDone => 'Entendi';

  @override
  String uiPickerNoMatches(String p0) {
    return 'Ninguém corresponde a \"$p0\"';
  }

  @override
  String get uiFileCountOne => '1 arquivo';

  @override
  String uiFileCountMany(String p0) {
    return '$p0 arquivos';
  }

  @override
  String uiFilesQueuedOne(String p0) {
    return '1 arquivo na fila para $p0.';
  }

  @override
  String uiFilesAddedOne(String p0) {
    return '1 arquivo adicionado de $p0.';
  }

  @override
  String get uiDuplicatesSkippedOne => '1 arquivo duplicado ignorado';

  @override
  String get uiMissingPathOne =>
      '1 arquivo está sem caminho. Remova ou substitua antes de enviar.';

  @override
  String get uiPickerNoOneYet => 'Ainda não há para quem enviar';

  @override
  String get uiSelectionDirectPicks => 'Arquivos escolhidos';

  @override
  String get uiSelectionRootFolder => 'Pasta principal';

  @override
  String get uiCancelAll => 'Cancelar tudo';

  @override
  String get uiCancelAllTitle => 'Cancelar todas as transferências?';

  @override
  String uiCancelAllBody(String p0) {
    return '$p0 transferências em andamento serão interrompidas.';
  }

  @override
  String uiTransferBytesOf(String p0, String p1) {
    return '$p0 de $p1';
  }

  @override
  String uiFriendInternetLimitNote(String p0) {
    return 'Amigos podem receber até $p0 por envio pela internet. Seus próprios dispositivos aceitam mais.';
  }

  @override
  String get uiDropToAddFiles => 'Solte para adicionar arquivos';

  @override
  String get uiBrowseOrDropFiles =>
      'Solte arquivos aqui ou escolha fotos, vídeos, documentos ou arquivos compactados';

  @override
  String get uiUndo => 'Desfazer';

  @override
  String get uiSelectionClearedOne => '1 arquivo removido da sua seleção';

  @override
  String uiSelectionClearedMany(String p0) {
    return '$p0 arquivos removidos da sua seleção';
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
    return '$p0, $p1 novos';
  }

  @override
  String get uiSignOut => 'Sair';

  @override
  String get uiHandleRules =>
      'Nomes de usuário só podem ter letras, números e sublinhados (3-20 caracteres)';

  @override
  String get uiHandleAvailable => 'Disponível';

  @override
  String get uiHandleTaken => 'Esse nome de usuário já está em uso';

  @override
  String get uiHandleCheckFailed =>
      'Não foi possível verificar a disponibilidade. Tente novamente.';

  @override
  String get uiRestartApp => 'Reiniciar o app';

  @override
  String get uiZapUser => 'Usuário do Zap';

  @override
  String get uiSetupFilesReady => 'O seletor de arquivos está pronto.';

  @override
  String get uiSetupNoSetupNeeded => 'Nenhuma configuração necessária';

  @override
  String get uiSetupCameraWeb =>
      'Seu navegador pede acesso à câmera quando você escaneia.';

  @override
  String get uiSetupCameraReady => 'Já está com cara de oficial!';

  @override
  String get uiSetupNearbyTitle => 'Compartilhar por perto';

  @override
  String get uiSetupNearbyReady => 'O Zap pode encontrar celulares por perto.';

  @override
  String get uiSetupNotificationsReady => 'Alertas de transferência ativados!';

  @override
  String uiSetupTimeSeconds(String p0) {
    return '~ $p0 s';
  }

  @override
  String get uiChecklistAllActive => 'Tudo ativo!';

  @override
  String get uiChecklistHalfway => 'Mais da metade concluída!';

  @override
  String get uiChecklistGreatStart => 'Ótimo começo! Continue.';

  @override
  String get uiChecklistAlreadyDone => 'Já feito';

  @override
  String get uiSaveFolderIos =>
      'Salvando na pasta de documentos do app (gerenciada pelo iOS)';

  @override
  String get uiSaveFolderAndroid =>
      'Salvando em Downloads/Zap (gerenciada pelo Android)';

  @override
  String get uiChooseDefaultReceiveFolder =>
      'Escolher a pasta padrão de recebimento';

  @override
  String get uiSaveFolderWeb => 'Os downloads são salvos pelo seu navegador.';

  @override
  String get uiAnalyticsTitle => 'Ajude-nos a melhorar o produto';

  @override
  String get uiAnalyticsSubtitle =>
      'Compartilhar dados anônimos de conexão e desempenho';

  @override
  String get uiUpdatePreferenceSaveFailed =>
      'Não foi possível salvar a preferência de atualização. Tente novamente.';

  @override
  String get uiDiscoveryOn =>
      'Agora as pessoas podem encontrar você pelo nome de usuário';

  @override
  String get uiDiscoveryOff => 'Busca por nome de usuário desativada';

  @override
  String get uiVisibilityUpdated => 'Visibilidade atualizada';

  @override
  String get uiFriendRequestsOn => 'Pedidos de amizade ativados';

  @override
  String get uiFriendRequestsOff => 'Pedidos de amizade desativados';

  @override
  String get uiPresenceOnline => 'Você aparece online para os amigos';

  @override
  String get uiPresenceOffline => 'Agora você aparece offline';

  @override
  String get uiTurnOnNotifications => 'Ativar notificações';

  @override
  String get uiOpenSystemSettings => 'Abrir configurações do sistema';

  @override
  String get uiNoDevicesFound => 'Nenhum dispositivo encontrado';

  @override
  String get uiFriendRequestSent => 'Pedido enviado';

  @override
  String get uiFriendRequestReceived => 'Pedido recebido';

  @override
  String get uiNoPendingRequests => 'Nenhum pedido pendente';

  @override
  String get uiNoPendingRequestsBody => 'Novos pedidos aparecerão aqui.';

  @override
  String get uiAddFirstFriend => 'Adicione seu primeiro amigo';

  @override
  String get uiAddFirstFriendBody =>
      'Compartilhe arquivos pela internet com quem você confia.';

  @override
  String uiIncomingRequestFrom(String p0) {
    return 'Pedido recebido • $p0';
  }

  @override
  String get uiRemoveSavedDeviceTitle => 'Remover dispositivo salvo?';

  @override
  String uiRemoveSavedDeviceBody(String p0, String p1) {
    return 'Remover “$p0” da sua lista de dispositivos? Ele aparecerá de novo se você abrir o Zap nesse dispositivo.\n\nÚltima atividade: $p1';
  }

  @override
  String get uiSavedDeviceRemoved => 'Dispositivo salvo removido';

  @override
  String get uiRemoveDeviceFailed =>
      'Não foi possível remover o dispositivo. Tente novamente.';

  @override
  String uiSentToPeer(String p0) {
    return 'Enviado para $p0';
  }

  @override
  String uiReceivedFromPeer(String p0) {
    return 'Recebido de $p0';
  }

  @override
  String get uiDismissPreview => 'Fechar prévia';

  @override
  String get uiCategoryMusicAudio => 'Música e áudio';

  @override
  String get uiCategoryDocuments => 'Documentos';

  @override
  String get uiCategoryArchives => 'Arquivos compactados';

  @override
  String get uiTransferWasCancelled => 'A transferência foi cancelada.';

  @override
  String get uiTransferFailedToComplete =>
      'Não foi possível concluir a transferência.';

  @override
  String get uiInvalidQrCode => 'Código QR inválido';

  @override
  String get uiFileSendFailed => 'Falha ao enviar o arquivo';

  @override
  String get uiNoNotificationsYet => 'Nenhuma notificação ainda';

  @override
  String get uiNoNotificationsBody =>
      'Atualizações de transferências e pedidos de amizade aparecerão aqui.';

  @override
  String uiAlertSettingOn(String p0) {
    return '$p0: ativado';
  }

  @override
  String uiAlertSettingOff(String p0) {
    return '$p0: desativado';
  }

  @override
  String get uiGreetingAnonymous => 'Olá';

  @override
  String uiGreetingNamed(String p0) {
    return 'Olá, $p0';
  }

  @override
  String get uiKeychainError =>
      'O Zap não conseguiu acessar o Keychain seguro. Instale a versão mais recente para Mac e permita o acesso ao Keychain do macOS se solicitado.';

  @override
  String get uiDesktopUpdateTitle => 'Atualizações do app';

  @override
  String get uiDesktopUpdatePreference => 'Preferência de atualização';

  @override
  String get uiDesktopUpdateManual => 'Apenas verificações manuais';

  @override
  String get uiDesktopUpdateNotify => 'Avisar ao iniciar';

  @override
  String get uiDesktopUpdateAutomatic => 'Instalar automaticamente ao iniciar';

  @override
  String get uiDesktopUpdateCheck => 'Verificar atualizações';

  @override
  String get uiDesktopUpdateInstall => 'Instalar e reiniciar';

  @override
  String get uiDesktopUpdateCancel => 'Cancelar atualização pendente';

  @override
  String get uiDesktopUpdateDescription =>
      'A verificação se repete a cada 6 horas enquanto o Zap está aberto. As atualizações esperam as transferências ativas terminarem.';

  @override
  String get uiDesktopUpdateManualDescription =>
      'O Zap só verifica quando você escolhe Verificar atualizações. A instalação espera as transferências ativas terminarem.';

  @override
  String get uiDesktopUpdateUnconfigured =>
      'Atualizações não estão disponíveis nesta versão. Instale uma versão oficial.';

  @override
  String get uiDesktopUpdateAvailableTitle => 'Há uma atualização do Zap';

  @override
  String uiDesktopUpdateAvailableBody(String p0) {
    return 'O Zap $p0 está pronto. Abra Configurações → Atualizações do app para instalar.';
  }

  @override
  String get uiDesktopUpdateIdle => 'Verifique quando quiser.';

  @override
  String get uiDesktopUpdateChecking => 'Verificando atualizações…';

  @override
  String get uiDesktopUpdateCurrent => 'Você tem a versão mais recente.';

  @override
  String uiDesktopUpdateVersionAvailable(String p0) {
    return 'A versão $p0 está disponível.';
  }

  @override
  String uiDesktopUpdateDownloading(String p0) {
    return 'Baixando atualização… $p0%';
  }

  @override
  String get uiDesktopUpdateWaiting =>
      'Atualização baixada. Aguardando as transferências terminarem para reiniciar.';

  @override
  String get uiDesktopUpdateInstalling =>
      'Instalando atualização. O Zap será reaberto…';

  @override
  String get uiDesktopUpdateReadOnly =>
      'Mova o Zap para uma pasta Aplicativos com permissão de escrita e tente atualizar de novo.';

  @override
  String get uiDesktopUpdateFailed =>
      'Não foi possível concluir a atualização. Verifique sua conexão e tente novamente.';

  @override
  String get uiChecklistGetStarted => 'Vamos configurar tudo!';

  @override
  String get uiThemeMatchDevice => 'Igual ao dispositivo';

  @override
  String get uiThemeMatchDeviceHint =>
      'Claro ou escuro, conforme seu dispositivo';

  @override
  String get uiLanguageMatchDevice => 'Idioma do dispositivo';

  @override
  String get uiRiskyFilesWarning =>
      'Alguns arquivos podem executar código no seu dispositivo (por exemplo, .apk ou .exe). Aceite apenas se confiar no remetente.';

  @override
  String uiTransferFromSender(String p0) {
    return 'De $p0';
  }

  @override
  String uiAlwaysAcceptFrom(String p0) {
    return 'Sempre aceitar de $p0';
  }

  @override
  String get uiSomeone => 'Alguém';

  @override
  String get uiThisFriend => 'este amigo';

  @override
  String get uiDeclineFailed => 'Não foi possível recusar a solicitação';

  @override
  String get uiShareUsageDataTitle => 'Compartilhar dados de uso?';

  @override
  String get uiShareUsageDataBody =>
      'Relatórios de falhas anônimos e estatísticas de uso nos ajudam a corrigir bugs. Seus arquivos nunca são incluídos. Você pode mudar isso a qualquer momento em Configurações.';

  @override
  String get uiNotNow => 'Agora não';

  @override
  String get uiAllow => 'Permitir';

  @override
  String get uiOpenWithDefaultApp => 'Abrir com o app padrão';

  @override
  String get uiSendWithAnotherApp => 'Enviar com outro app';

  @override
  String get uiSendRequest => 'Enviar solicitação';

  @override
  String get uiResendMessageCopied =>
      'Mensagem copiada. Cole e envie ao remetente.';

  @override
  String get uiCopyResendRequest => 'Copiar pedido de reenvio';

  @override
  String uiResendRequestNamed(String p0, String p1) {
    return '$p0, \"$p1\" não terminou de chegar ao meu lado. Você pode enviar de novo? O Zap continua de onde parou.';
  }

  @override
  String uiResendRequestUnnamed(String p0) {
    return '\"$p0\" não terminou de chegar ao meu lado. Você pode enviar de novo? O Zap continua de onde parou.';
  }

  @override
  String uiAskNameToSendAgain(String p0) {
    return 'Peça a $p0 para enviar de novo.';
  }

  @override
  String get uiConnectionDroppedBeforeFinish =>
      'A conexão caiu antes de este arquivo terminar.';

  @override
  String get uiStalled => 'Parado';

  @override
  String get uiCalculating => 'Calculando…';

  @override
  String get uiBulkRemovedOne => '1 removido do histórico';

  @override
  String uiBulkRemovedOther(String p0) {
    return '$p0 removidos do histórico';
  }

  @override
  String uiBulkRemovedFailed(String p0, String p1) {
    return '$p0 removidos, $p1 falharam';
  }

  @override
  String get uiBulkSkippedOne =>
      '1 ignorado: o arquivo não está mais neste dispositivo';

  @override
  String uiBulkSkippedOther(String p0) {
    return '$p0 ignorados: os arquivos não estão mais neste dispositivo';
  }

  @override
  String get uiSearchHistory => 'Pesquisar no histórico';

  @override
  String get uiSharedStat => 'Compartilhado';

  @override
  String get uiFileKindImage => 'Imagem';

  @override
  String get uiFileKindVideo => 'Vídeo';

  @override
  String get uiFileKindDocument => 'Documento';

  @override
  String get uiFileKindArchive => 'Arquivo compactado';

  @override
  String get uiFileKindFile => 'Arquivo';

  @override
  String get uiSelect => 'Selecionar';

  @override
  String get uiReview => 'Revisar';

  @override
  String get uiWaitingForYourDecision => 'Aguardando sua decisão';

  @override
  String get uiLocalConnectionUnavailableDetail =>
      'Conexão local indisponível. Escolha um dispositivo próximo na mesma rede Wi-Fi ou use a Internet.';

  @override
  String get uiCouldNotSignOut => 'Não foi possível sair. Tente novamente.';

  @override
  String get uiAddFriendCodeOnlyId =>
      'Este código tem apenas um ID. Peça o @handle da pessoa e pesquise aqui.';

  @override
  String get uiAddFriendScanMismatch =>
      'Esta pessoa não corresponde ao código escaneado. Nenhuma solicitação foi enviada.';

  @override
  String uiAddPersonTitle(String p0) {
    return 'Adicionar $p0?';
  }

  @override
  String get uiAddPersonBody =>
      'O Zap enviará um pedido de amizade. Confira se é a pessoa certa.';

  @override
  String get uiFriendCodeScanHint =>
      'Este é um código de amigo. Use Encontrar pessoas para adicionar amigos.';

  @override
  String get uiTorchOff => 'Desligar a lanterna';

  @override
  String get uiTorchOn => 'Ligar a lanterna';

  @override
  String get uiShareConnectionLink => 'Compartilhar link de conexão';

  @override
  String get uiQrConnectLabel => 'Código QR para conectar a este dispositivo';

  @override
  String uiInternetLimitBanner(String p0) {
    return 'Mais de $p0: envie por Wi-Fi ou a um dispositivo próximo, ou falhará pela internet.';
  }

  @override
  String uiStorageNoSpace(String p0) {
    return 'Não há espaço suficiente em $p0: escolha outra pasta.';
  }

  @override
  String uiStorageCannotSave(String p0) {
    return 'Não é possível salvar em $p0: escolha outra pasta.';
  }

  @override
  String get uiYou => 'Você';

  @override
  String get uiAdd => 'Adicionar';

  @override
  String get uiYourEmail => 'seu e-mail';

  @override
  String get uiAboutLegalese => '© 2026 Autores do Zap';

  @override
  String get uiDeleteConfirmPhrase => 'EXCLUIR';

  @override
  String uiTypePhrase(String p0) {
    return 'Digite $p0';
  }

  @override
  String uiDeleteAccountConfirmBody(String p0) {
    return 'Isso exclui permanentemente sua conta, seu perfil e os metadados de transferências. Digite $p0 para liberar a ação final.';
  }
}
