// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'HouseMira';

  @override
  String get navHome => 'Início';

  @override
  String get navPeople => 'Pessoas';

  @override
  String get navReminders => 'Lembretes';

  @override
  String get navAccount => 'Conta';

  @override
  String get onboardingSkip => 'Pular';

  @override
  String get onboardingNextStep => 'Próximo Passo';

  @override
  String get onboardingGetStarted => 'Começar';

  @override
  String get onboardingTitle1 => 'Sua Família,\nEm Um Só Lugar';

  @override
  String get onboardingSubtitle1 =>
      'Reúna todos em um círculo privado e seguro. Fique conectado com status em tempo real e atualizações instantâneas.';

  @override
  String get onboardingTitle2 => 'Lembretes\nInteligentes';

  @override
  String get onboardingSubtitle2 =>
      'Crie tarefas e compromissos para qualquer pessoa. Sejam notificados juntos e nunca percam um momento da família.';

  @override
  String get onboardingTitle3 => 'Seguro & Privado\nPor Design';

  @override
  String get onboardingSubtitle3 =>
      'Somente o seu círculo familiar pode ver seus dados. Gerencie funções de administrador e mantenha sua casa segura e organizada.';

  @override
  String get onboardingAtHome => 'Em Casa';

  @override
  String get onboardingAtWork => 'No Trabalho';

  @override
  String get onboardingEndToEndEncryption => 'Criptografia de Ponta a Ponta';

  @override
  String get onboardingReminderMedicineTitle => 'Remédio da Lily';

  @override
  String get onboardingReminderMedicineTime => 'Hoje · 08:30';

  @override
  String get onboardingReminderGroceryTitle => 'Compras';

  @override
  String get onboardingReminderGroceryTime => 'Hoje · 17:00';

  @override
  String get onboardingCompleteFailed =>
      'Não foi possível concluir a apresentação. Tente novamente.';

  @override
  String get homeError => 'Algo deu errado.';

  @override
  String get homeToday => 'Hoje';

  @override
  String get homeTasks => 'Tarefas';

  @override
  String get homeCompleted => 'Concluídas';

  @override
  String get homePending => 'Pendentes';

  @override
  String get homeEmptyHeaderTitle => 'Bem-vindo ao FamilyAdmin';

  @override
  String get homeEmptyHeaderSubtitle => 'Vamos começar';

  @override
  String get homeEmptyHeaderDescription =>
      'Seu hub familiar está pronto. Configure-o em alguns passos simples.';

  @override
  String get homeEmptyAddPeopleTitle => 'Adicione pessoas ao seu Círculo';

  @override
  String get homeEmptyAddPeopleSubtitle =>
      'Convide pais, filhos ou cuidadores para sua família.';

  @override
  String get homeEmptyAddPeopleButton => 'Adicionar';

  @override
  String get homeEmptyReminderTitle => 'Crie um Lembrete';

  @override
  String get homeEmptyReminderSubtitle =>
      'Agende tarefas, eventos e não perca nada.';

  @override
  String get homeEmptyReminderButton => 'Configurar';

  @override
  String get homeEmptyAccountTitle => 'Complete sua Conta';

  @override
  String get homeEmptyAccountSubtitle =>
      'Adicione seu nome, foto e dados de contato.';

  @override
  String get homeEmptyAccountButton => 'Ir';

  @override
  String get homeEmptyFooterCircleTitle => 'O Círculo';

  @override
  String get homeEmptyFooterAddPeopleLink => 'Adicionar pessoas';

  @override
  String get homeEmptyFooterNoMembersTitle => 'Nenhum membro ainda';

  @override
  String get homeEmptyFooterNoMembersDescription =>
      'Adicione familiares para começar a colaborar e acompanhar juntos.';

  @override
  String get homeEmptyFooterAddMemberButton => 'Adicionar Membro';

  @override
  String get homeEmptyInviteInviteParentTitle => 'Convide';

  @override
  String get homeEmptyInviteInviteParentSubtitle =>
      'Colabore no seu hub familiar';

  @override
  String get homeEmptyInviteShareButton => 'Compartilhar';

  @override
  String get homeEmptyInviteShareMessage =>
      'Junte-se ao meu círculo familiar no HouseMira.';

  @override
  String get homeEmptyRemindersSectionTitle => 'Próximos Lembretes';

  @override
  String get homeEmptyRemindersEmptyTitle => 'Nenhum lembrete ainda';

  @override
  String get homeEmptyRemindersEmptyDescription =>
      'Crie seu primeiro lembrete para manter a família organizada.';

  @override
  String get homeEmptyRemindersCreateButton => 'Criar Lembrete';

  @override
  String get homeSuccessGreetingMorning => 'Bom dia,';

  @override
  String get homeSuccessGreetingAfternoon => 'Boa tarde,';

  @override
  String get homeSuccessGreetingEvening => 'Boa noite,';

  @override
  String homeSuccessActiveMembers(int members, int pending) {
    return '$members membros ativos hoje · $pending lembretes pendentes';
  }

  @override
  String get homeSuccessAddTaskTitle => 'Adicionar Tarefa';

  @override
  String get homeSuccessAddTaskSubtitle =>
      'Agende rapidamente uma tarefa ou evento';

  @override
  String get homeSuccessAddTaskButton => 'Adicionar';

  @override
  String get homeSuccessManageActivityTitle => 'Gerenciar Atividade';

  @override
  String get homeSuccessManageActivitySubtitle =>
      'Revise tudo o que está agendado';

  @override
  String get homeSuccessManageActivityButton => 'Abrir';

  @override
  String get homeSuccessRemindersAdd => 'Adicionar';

  @override
  String get homeSuccessRemindersToday => 'Hoje';

  @override
  String get homeSuccessRemindersTomorrow => 'Amanhã';

  @override
  String get homeSuccessRemindersNoDate => 'Sem data';

  @override
  String get homeSuccessCircleManage => 'Gerenciar';

  @override
  String get peopleViewTryAgain => 'Tentar novamente';

  @override
  String get cancel => 'Cancelar';

  @override
  String get ok => 'OK';

  @override
  String get peopleViewCreateFamily => 'Criar Família';

  @override
  String get peopleViewFamilyNameHint => 'Digite o nome da família';

  @override
  String get peopleEmptyTitle => 'Nenhum familiar ainda';

  @override
  String get peopleEmptyDescription =>
      'Adicione seu primeiro familiar para começar.';

  @override
  String get peopleLoadedTheCircle => 'O Círculo';

  @override
  String peopleLoadedMembersCount(int count, Object family) {
    return '$count membros · $family';
  }

  @override
  String get peopleLoadedInviteCodeCopied => 'Código de convite copiado';

  @override
  String get peopleLoadedInviteLinkCopied => 'Link de convite copiado';

  @override
  String get peopleLoadedInviteCodeRefreshed => 'Código de convite atualizado';

  @override
  String get peopleLoadedPendingInviteSent => 'há 2 dias';

  @override
  String get peopleLoadedInvitationSentAgain => 'Convite enviado novamente';

  @override
  String get peopleLoadedMembersTitle => 'Membros';

  @override
  String get peopleLoadedAddMemberButton => 'Adicionar Membro';

  @override
  String get peopleLoadedNotificationMessage => 'Nenhuma notificação nova';

  @override
  String get peopleLoadedProfileMessage => 'Perfil selecionado';

  @override
  String get peopleLoadedAddMemberSelected => 'Adicionar membro selecionado';

  @override
  String peopleLoadedMemberSelected(String name) {
    return '$name selecionado(a)';
  }

  @override
  String get peopleLoadedAddFamilyMemberSelected =>
      'Adicionar familiar selecionado';

  @override
  String get peopleLoadedRolePermissionsSelected =>
      'Permissões de função selecionadas';

  @override
  String get peopleWidgetsFamilyHeaderNotificationsTooltip => 'Notificações';

  @override
  String get peopleWidgetsFamilyHeaderProfileSemantics => 'Abrir perfil';

  @override
  String get peopleWidgetsFamilyMemberRoleAdmin => 'Admin';

  @override
  String get peopleWidgetsFamilyMemberRoleParent => 'Responsável';

  @override
  String get peopleWidgetsFamilyMemberRoleChild => 'Criança';

  @override
  String get peopleWidgetsFamilyMemberRoleMember => 'Membro';

  @override
  String get peopleWidgetsAddFamilyMemberTitle => 'Adicionar Familiar';

  @override
  String get peopleWidgetsAddFamilyMemberSubtitle =>
      'Convide por código ou email';

  @override
  String get peopleWidgetsInviteCodeCardLabel => 'Código de Convite Familiar';

  @override
  String get peopleWidgetsInviteCodeCopyTooltip => 'Copiar código de convite';

  @override
  String get peopleWidgetsInviteCodeShareButton => 'Compartilhar Link';

  @override
  String get peopleWidgetsInviteCodeRefreshButton => 'Atualizar Código';

  @override
  String get peopleWidgetsInviteCodeExpiresPrefix => 'Código expira em ';

  @override
  String peopleWidgetsInviteCodeExpiresDays(int count) {
    return '$count dias';
  }

  @override
  String get peopleWidgetsInviteCodeExpiresSuffix =>
      'Compartilhe apenas com familiares de confiança';

  @override
  String get peopleWidgetsPendingInviteCardTitle => '1 Convite Pendente';

  @override
  String get peopleWidgetsPendingInviteResendButton => 'Reenviar';

  @override
  String get peopleWidgetsRolePermissionsTitle => 'Funções';

  @override
  String get peopleWidgetsRolePermissionsDescription =>
      'Admins podem gerenciar todos os membros. Responsáveis podem adicionar tarefas. Crianças têm acesso apenas para visualizar.';

  @override
  String get peopleWidgetsRolePermissionsLearnMore => 'Saiba mais →';

  @override
  String get accountHeaderCurrentPlan => 'Plano Atual';

  @override
  String get accountHeaderPlanName => 'Family Pro';

  @override
  String get accountHeaderPlanDescription =>
      'Até 8 membros · Lembretes ilimitados';

  @override
  String get accountHeaderStatusActive => 'Ativo';

  @override
  String get accountSettingsAccountSection => 'CONTA';

  @override
  String get accountSettingsEditProfile => 'Editar Perfil';

  @override
  String get accountSettingsEditProfileSubtitle =>
      'Nome, foto, informações de contato';

  @override
  String get accountSettingsPasswordSecurity => 'Senha e Segurança';

  @override
  String get accountSettingsPasswordSecuritySubtitle => 'Alterar senha, 2FA';

  @override
  String get accountSettingsNotifications => 'Notificações';

  @override
  String get accountSettingsNotificationsSubtitle =>
      'Preferências de push e email';

  @override
  String get accountSettingsFamilySection => 'FAMÍLIA';

  @override
  String get accountSettingsFamilySettings => 'Configurações da Família';

  @override
  String get accountSettingsFamilySettingsSubtitle =>
      'Nome da família, preferências';

  @override
  String get accountSettingsRolesPermissions => 'Funções e Permissões';

  @override
  String get accountSettingsRolesPermissionsSubtitle =>
      'Gerenciar acesso de admin';

  @override
  String get accountSettingsInviteMembers => 'Convidar Membros';

  @override
  String get accountSettingsInviteMembersSubtitle =>
      'Compartilhar código de convite';

  @override
  String accountSettingsInviteMembersSubtitleWithCode(
    String familyCode,
    String subtitle,
  ) {
    return '$familyCode - $subtitle';
  }

  @override
  String get accountSettingsSupportSection => 'SUPORTE';

  @override
  String get accountSettingsSupport => 'Suporte';

  @override
  String get accountSettingsSupportSubtitle =>
      'Central de ajuda, guias e contato';

  @override
  String get supportLoadError =>
      'Não foi possível carregar a página de suporte.';

  @override
  String get supportRetry => 'Tentar novamente';

  @override
  String get supportExternalLinkError => 'Não foi possível abrir o link.';

  @override
  String get accountSettingsPolicySection => 'OPÇÕES DE POLÍTICA';

  @override
  String get accountSettingsPrivacyPolicy => 'Política de Privacidade';

  @override
  String get accountSettingsPrivacyPolicySubtitle => 'Como tratamos seus dados';

  @override
  String get accountSettingsSignOut => 'Sair';

  @override
  String get accountSettingsSignOutSubtitle => 'Sair deste dispositivo';

  @override
  String get accountSettingsDangerSection => 'ZONA DE PERIGO';

  @override
  String get accountSettingsDeleteAccount => 'Excluir Conta';

  @override
  String get accountSettingsDeleteAccountSubtitle =>
      'Remover sua conta permanentemente';

  @override
  String get accountDeleteDialogTitle => 'Excluir conta?';

  @override
  String get accountDeleteDialogMessage =>
      'Isso não pode ser desfeito. Seu perfil, vínculos familiares e login serão removidos permanentemente. Os dados compartilhados da família permanecem com os outros membros.';

  @override
  String get accountDeleteDialogConfirm => 'Excluir';

  @override
  String get accountDeletedSuccess => 'Sua conta foi excluída.';

  @override
  String get accountDeleteFailed =>
      'Não foi possível excluir sua conta. Tente novamente.';

  @override
  String get accountDeleteSoleOwner =>
      'Você é o último responsável pelo seu círculo familiar. Transfira a responsabilidade ou exclua o círculo nas Configurações da Família primeiro.';

  @override
  String get notificationSettingsTitle => 'Configurações de Notificação';

  @override
  String get notificationSettingsSection => 'NOTIFICAÇÕES';

  @override
  String get notificationSettingsEnableNotifications => 'Ativar notificações';

  @override
  String get notificationSettingsEnableNotificationsSubtitle =>
      'Seja notificado sobre lembretes e atualizações da família';

  @override
  String get notificationSettingsEmailUpdates => 'Atualizações por email';

  @override
  String get notificationSettingsEmailUpdatesSubtitle =>
      'Receba um resumo por email';

  @override
  String get notificationSettingsPermissionDenied =>
      'A permissão de notificações foi negada. Você pode ativá-la nas configurações do sistema.';

  @override
  String get notificationSettingsPermissionPermanentlyDenied =>
      'A permissão de notificações foi negada permanentemente. Ative-a nas configurações do sistema.';

  @override
  String get notificationSettingsError =>
      'Algo deu errado ao carregar suas configurações.';

  @override
  String get notificationSettingsTestAction => 'Enviar notificação de teste';

  @override
  String get notificationSettingsTestSubtitle =>
      'Envia uma na hora, sem agendar';

  @override
  String get notificationSettingsTestNotificationTitle =>
      'Notificação de teste';

  @override
  String get notificationSettingsTestNotificationBody =>
      'Se você está vendo isto, os lembretes podem alcançar você.';

  @override
  String get notificationSettingsTestSent =>
      'Notificação de teste enviada. Verifique sua central de notificações.';

  @override
  String get notificationSettingsTestFailed =>
      'Não foi possível enviar a notificação de teste.';

  @override
  String get manageProfileTitle => 'Editar Perfil';

  @override
  String get manageProfileNameLabel => 'Nome';

  @override
  String get manageProfileSaveButton => 'Salvar';

  @override
  String get manageProfileNameRequired => 'Por favor, digite seu nome';

  @override
  String get manageProfileSuccessMessage => 'Perfil atualizado com sucesso';

  @override
  String get accountSignedOut => 'Sua sessão foi encerrada.';

  @override
  String get accountLoginFailed => 'Falha no login. Tente novamente.';

  @override
  String get accountGoogleSignInFailed =>
      'Falha no login com o Google. Verifique sua conexão e tente novamente.';

  @override
  String get accountAppleSignInFailed =>
      'Falha no login com a Apple. Verifique sua conexão e tente novamente.';

  @override
  String get accountPasswordResetSent =>
      'Enviamos um link para o seu email redefinir sua senha.';

  @override
  String get accountPasswordResetEnterEmail =>
      'Por favor, digite seu endereço de email.';

  @override
  String get accountPasswordResetFailed =>
      'Não foi possível enviar o link de redefinição. Tente novamente.';

  @override
  String get accountNoAccountContinueGoogle => 'Continuar com Google';

  @override
  String get accountNoAccountContinueApple => 'Continuar com Apple';

  @override
  String get accountNoAccountOrEmail => 'ou entre com email';

  @override
  String get accountNoAccountEmailLabel => 'Endereço de email';

  @override
  String get accountNoAccountPasswordLabel => 'Senha';

  @override
  String get accountNoAccountForgotPassword => 'Esqueceu a senha?';

  @override
  String get accountNoAccountSignIn => 'Entrar';

  @override
  String get accountNoAccountNewToApp => 'Novo no FamilyAdmin?';

  @override
  String get accountNoAccountCreateFreeAccount => 'Crie uma conta gratuita';

  @override
  String get accountNoAccountSecurePrivate => 'Seguro e privado';

  @override
  String get accountNoAccountFreeToStart => 'Grátis para começar';

  @override
  String get accountNoAccountFamilyPlan => 'Plano familiar';

  @override
  String get appBrandName => 'HouseMira';

  @override
  String get accountNoAccountTitleTop => 'Sua família,';

  @override
  String get accountNoAccountTitleBottom => 'organizada em conjunto';

  @override
  String get accountNoAccountSubtitle =>
      'Gerencie seu círculo, defina lembretes e colabore em família — tudo em um só lugar.';

  @override
  String get accountNoAccountChipChores => 'Tarefas';

  @override
  String get accountNoAccountChipAppointments => 'Compromissos';

  @override
  String get accountNoAccountChipFamilyCircle => 'Círculo da Família';

  @override
  String get accountNoAccountEmailPlaceholder => 'voce@exemplo.com';

  @override
  String get accountNoAccountPasswordPlaceholder => '••••••••';

  @override
  String get signUpTitle => 'Cadastre-se';

  @override
  String get signUpTitleTop => 'Entre para o círculo,';

  @override
  String get signUpTitleBottom => 'comece a organizar.';

  @override
  String get signUpSubtitle =>
      'Crie sua conta e convide os membros da sua família para começar a colaborar hoje.';

  @override
  String get signUpContinueGoogle => 'Cadastre-se com Google';

  @override
  String get signUpContinueApple => 'Cadastre-se com Apple';

  @override
  String get signUpOrEmail => 'ou email';

  @override
  String get signUpNameLabel => 'Nome completo';

  @override
  String get signUpNamePlaceholder => 'João Silva';

  @override
  String get signUpEmailLabel => 'Endereço de email';

  @override
  String get signUpEmailPlaceholder => 'voce@exemplo.com';

  @override
  String get signUpPasswordLabel => 'Senha';

  @override
  String get signUpPasswordPlaceholder => 'Crie uma senha forte';

  @override
  String get signUpPasswordHint =>
      'Deve ter pelo menos 8 caracteres com uma mistura de letras e números.';

  @override
  String get signUpCreateAccount => 'Criar Conta';

  @override
  String get signUpAlreadyHaveAccount => 'Já tem uma conta?';

  @override
  String get signUpSignInLink => 'Entrar';

  @override
  String get signUpAgreePrefix =>
      'Ao criar uma conta, você concorda com os nossos ';

  @override
  String get signUpTermsOfService => 'Termos de Serviço';

  @override
  String get signUpAgreeAnd => ' e ';

  @override
  String get signUpPrivacyPolicy => 'Política de Privacidade';

  @override
  String get signUpAgreeSuffix => '.';

  @override
  String get signUpSuccessMessage => 'Obrigado, você concluiu o cadastro.';

  @override
  String get signUpNameRequired => 'Por favor, digite seu nome';

  @override
  String get signUpEmailRequired => 'Por favor, digite um email';

  @override
  String get signUpEmailInvalid => 'Por favor, digite um email válido';

  @override
  String get signUpPasswordRequired => 'Por favor, digite uma senha';

  @override
  String get signUpPasswordTooShort =>
      'A senha deve ter pelo menos 8 caracteres';

  @override
  String get signUpConfirmPasswordLabel => 'Confirmar Senha';

  @override
  String get signUpConfirmPasswordPlaceholder => 'Digite a senha novamente';

  @override
  String get signUpConfirmPasswordRequired => 'Por favor, confirme sua senha';

  @override
  String get signUpPasswordMismatch => 'As senhas não coincidem';

  @override
  String get signUpUnexpectedError => 'Ocorreu um erro inesperado.';

  @override
  String get signUpGoogleSignInFailed =>
      'Falha no login com o Google. Verifique sua conexão e tente novamente.';

  @override
  String get signUpAppleSignInFailed =>
      'Falha no login com a Apple. Verifique sua conexão e tente novamente.';

  @override
  String get peopleInvalidFamilyCode =>
      'Código de família inválido. Tente novamente.';

  @override
  String get peopleJoinedFamily => 'Você entrou na família!';

  @override
  String get invitePeopleTitle => 'Convidar Pessoas';

  @override
  String get invitePeopleHeroTitle => 'Aumente seu círculo';

  @override
  String get invitePeopleHeroDescriptionPrefix =>
      'Digite o endereço de email do seu familiar abaixo para enviar um convite para participar de ';

  @override
  String get invitePeopleHeroDescriptionGeneric =>
      'Digite o endereço de email do seu familiar abaixo para enviar um convite para participar da sua família.';

  @override
  String get invitePeopleEmailAddressLabel => 'Endereço de email';

  @override
  String get invitePeopleEmailPlaceholder => 'family@example.com';

  @override
  String get invitePeopleSent => 'Convite enviado!';

  @override
  String get invitePeopleSend => 'Enviar Convite';

  @override
  String get invitePeopleEmailLabel => 'Email';

  @override
  String get invitePeopleRelationshipLabel => 'Parentesco';

  @override
  String get invitePeopleRelationshipSelf => 'Eu mesmo(a)';

  @override
  String get invitePeopleRelationshipSpouse => 'Cônjuge';

  @override
  String get invitePeopleRelationshipChild => 'Filho(a)';

  @override
  String get invitePeopleRelationshipParent => 'Pai/Mãe';

  @override
  String get invitePeopleRelationshipOther => 'Outro';

  @override
  String get invitePeopleError => 'Falha ao enviar o email de convite.';

  @override
  String invitePeopleEmailSubject(String relationship) {
    return 'Você foi convidado(a) como $relationship para o HouseMira';
  }

  @override
  String get peopleEmptyCreateFamily => '+ Criar Família';

  @override
  String get peopleEmptyEnterCode => 'Digite o Código de Convite';

  @override
  String get peopleEmptyJoinFamily => 'Entrar na Família';

  @override
  String get peopleEmptyAskAdmin =>
      'Peça o código de convite ao administrador da sua família';

  @override
  String get peopleEmptyEmailInvite => 'Convite por Email';

  @override
  String get peopleEmptyEmailInviteSubtitle =>
      'Verifique seu email para um link de convite';

  @override
  String get peopleEmptyPrivateSecure => 'Privado e Seguro';

  @override
  String get peopleEmptyPrivateSecureSubtitle =>
      'Apenas pessoas com o código ou um convite direto podem entrar.';

  @override
  String get remindersHeaderTitle => 'Lembretes';

  @override
  String get remindersHeaderAll => 'Todos';

  @override
  String get remindersErrorTitle => 'Algo deu errado';

  @override
  String get remindersErrorDescription =>
      'Não foi possível carregar os lembretes';

  @override
  String get remindersErrorRetry => 'Tentar novamente';

  @override
  String get remindersEmptyTitle => 'Nenhum lembrete ainda';

  @override
  String get remindersEmptyDescription =>
      'Mantenha sua família organizada — crie seu primeiro lembrete para tarefas, compromissos ou aniversários.';

  @override
  String get remindersEmptyCreateButton => 'Criar Primeiro Lembrete';

  @override
  String get remindersEmptySuggestionsTitle => 'O que você pode acompanhar?';

  @override
  String get remindersSuggestionsChoresTitle => 'Tarefas';

  @override
  String get remindersSuggestionsChoresSubtitle =>
      'Atribua tarefas recorrentes aos familiares';

  @override
  String get remindersSuggestionsAppointmentsTitle => 'Compromissos';

  @override
  String get remindersSuggestionsAppointmentsSubtitle =>
      'Médico, eventos escolares e planos pontuais';

  @override
  String get remindersSuggestionsBirthdaysTitle => 'Aniversários';

  @override
  String get remindersSuggestionsBirthdaysSubtitle =>
      'Nunca perca uma data especial para sua família';

  @override
  String get remindersSuggestionsAddButton => 'Adicionar';

  @override
  String get createReminderTitle => 'Novo Lembrete';

  @override
  String get createReminderTitleLabel => 'Título';

  @override
  String get createReminderTitleRequired => 'Digite um título';

  @override
  String get createReminderBodyLabel => 'Detalhes';

  @override
  String get createReminderTypeLabel => 'Tipo';

  @override
  String get createReminderDueDateLabel => 'Data de vencimento';

  @override
  String get createReminderTimeLabel => 'Hora';

  @override
  String get createReminderRepeatRuleLabel => 'Repetir';

  @override
  String get createReminderRepeatNever => 'Nunca';

  @override
  String get createReminderRepeatDaily => 'Diário';

  @override
  String get createReminderRepeatWeekly => 'Semanal';

  @override
  String get createReminderRepeatMonthly => 'Mensal';

  @override
  String get createReminderRepeatYearly => 'Anual';

  @override
  String get createReminderNotifyTitle => 'Notificações';

  @override
  String get createReminderNotifyToggle => 'Notificar neste dispositivo';

  @override
  String get createReminderNotifyNoDateHint =>
      'Defina uma data para ativar notificações';

  @override
  String get createReminderNotifyAtTime => 'Na hora';

  @override
  String get createReminderNotify15Min => '15 min antes';

  @override
  String get createReminderNotify1Hour => '1 h antes';

  @override
  String get createReminderNotify1Day => '1 dia antes';

  @override
  String get createReminderNotifyDisabledMessage =>
      'As notificações estão desativadas. Ative-as para receber lembretes.';

  @override
  String get createReminderNotifySavedWithoutPermission =>
      'Lembrete salvo, mas as notificações estão desativadas.';

  @override
  String get createReminderNotifyUpdatedWithoutPermission =>
      'Lembrete atualizado, mas as notificações estão desativadas.';

  @override
  String get createReminderNotifySavedTimePassed =>
      'Lembrete salvo, mas o horário selecionado já passou.';

  @override
  String get createReminderNotifyUpdatedTimePassed =>
      'Lembrete atualizado, mas o horário selecionado já passou.';

  @override
  String get createReminderNotifySavedInexact =>
      'Lembrete salvo, mas os alertas podem atrasar. Permita alarmes exatos para lembretes pontuais.';

  @override
  String get createReminderNotifyUpdatedInexact =>
      'Lembrete atualizado, mas os alertas podem atrasar. Permita alarmes exatos para lembretes pontuais.';

  @override
  String get createReminderNotifyOpenSettings => 'Ajustes';

  @override
  String get createReminderNotifyExactAlarmMessage =>
      'Para alertas pontuais, permita alarmes exatos nos Ajustes.';

  @override
  String get createReminderSaveButton => 'Criar Lembrete';

  @override
  String get createReminderSuccessMessage => 'Lembrete criado com sucesso';

  @override
  String get createReminderUpdatedMessage => 'Lembrete atualizado com sucesso';

  @override
  String get createReminderTypeRenewal => 'Renovação';

  @override
  String get createReminderTypeAppointment => 'Compromisso';

  @override
  String get createReminderTypeVaccine => 'Vacina';

  @override
  String get createReminderTypeReimbursement => 'Reembolso';

  @override
  String get createReminderTypeBirthday => 'Aniversário';

  @override
  String get createReminderTypeChores => 'Tarefas';

  @override
  String get createReminderTypeCustom => 'Personalizado';

  @override
  String get reminderStatusPending => 'Pendente';

  @override
  String get reminderStatusSent => 'Enviado';

  @override
  String get reminderStatusDone => 'Concluído';

  @override
  String get reminderStatusDismissed => 'Dispensado';

  @override
  String get reminderStatusCancelled => 'Cancelado';

  @override
  String get remindersLoadedSectionToday => 'Hoje';

  @override
  String get remindersLoadedSectionTomorrow => 'Amanhã';

  @override
  String get remindersLoadedSectionNoDate => 'Sem data';

  @override
  String get remindersLoadedSectionAllDay => 'Dia todo';

  @override
  String get reminderDeleteDialogTitle => 'Remover lembrete';

  @override
  String reminderDeleteDialogMessage(String title) {
    return 'Tem certeza que deseja remover \"$title\"?';
  }

  @override
  String get reminderDeleteDialogConfirm => 'Remover';

  @override
  String get remindersCalendarViewCalendar => 'Ver como calendário';

  @override
  String get remindersCalendarViewList => 'Ver como lista';

  @override
  String get remindersCalendarEmptyDay => 'Nenhum lembrete para este dia';

  @override
  String get createReminderTitleEdit => 'Editar Lembrete';

  @override
  String get createReminderSaveButtonEdit => 'Salvar Alterações';

  @override
  String get remindersFilterChores => 'Tarefas';

  @override
  String get remindersFilterAppointments => 'Compromissos';

  @override
  String get remindersFilterBirthdays => 'Aniversários';

  @override
  String get remindersFilterRenewal => 'Renovação';

  @override
  String get remindersFilterVaccine => 'Vacina';

  @override
  String get remindersFilterReimbursement => 'Reembolso';

  @override
  String get remindersFilterCustom => 'Personalizado';

  @override
  String get remindersFilterTitle => 'Filtrar Lembretes';

  @override
  String get remindersFilterApply => 'Aplicar Filtros';

  @override
  String get needToBeLoggedIn =>
      'Você precisa estar logado para realizar esta ação';

  @override
  String get familySettingsTitle => 'Configurações da Família';

  @override
  String get familyNameLabel => 'Nome da família';

  @override
  String get familyNameHint => 'Digite o nome da família';

  @override
  String get manageMembersTitle => 'Gerenciar Membros';

  @override
  String memberCount(int count) {
    return '$count Total';
  }

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleParent => 'Responsável';

  @override
  String get roleChild => 'Criança';

  @override
  String get roleMember => 'Membro';

  @override
  String get youBadge => 'VOCÊ';

  @override
  String removeMemberConfirm(String name, String familyName) {
    return 'Remover $name de $familyName?';
  }

  @override
  String get removeMemberConfirmButton => 'Remover';

  @override
  String get dangerZoneTitle => 'Zona de Perigo';

  @override
  String get deleteFamilyTitle => 'Excluir Círculo Familiar';

  @override
  String get deleteFamilyDescription =>
      'Esta ação não pode ser desfeita. Todos os dados, tarefas e membros serão removidos permanentemente.';

  @override
  String get deleteFamilyButton => 'Excluir Círculo';

  @override
  String get leaveFamilyTitle => 'Sair do Círculo Familiar';

  @override
  String get leaveFamilyDescription =>
      'Você será removido deste círculo familiar. As notas e lembretes que você criou nesta família serão excluídos permanentemente. Esta ação não pode ser desfeita.';

  @override
  String get leaveFamilyButton => 'Sair da Família';

  @override
  String get leaveFamilyConfirmTitle => 'Sair da família?';

  @override
  String leaveFamilyConfirmMessage(String familyName) {
    return 'Tem certeza que deseja sair de $familyName? Suas notas e lembretes nesta família serão excluídos.';
  }

  @override
  String get leaveSuccess => 'Você saiu do círculo familiar';

  @override
  String get saveButton => 'Salvar';

  @override
  String get savedButton => 'Salvo';

  @override
  String get saveSuccess => 'Configurações da família salvas com sucesso';

  @override
  String get deleteSuccess => 'Círculo familiar excluído';

  @override
  String get onlyAdminCanAccess =>
      'Apenas administradores da família podem acessar as configurações da família.';

  @override
  String get createReminderTitleHint => 'ex.: Compras da semana';

  @override
  String get createReminderBodyHint => 'Adicione notas sobre este lembrete...';

  @override
  String get createReminderOptional => 'Opcional';

  @override
  String get remindersAllCaughtUp => 'Você está em dia 🎉';

  @override
  String peopleWidgetsPendingInviteSent(String email, String sentAt) {
    return '$email · enviado $sentAt';
  }

  @override
  String get createReminderErrorNoFamily => 'Nenhuma família encontrada';

  @override
  String get createReminderErrorAuthRequired => 'Autenticação necessária';

  @override
  String get createReminderErrorUpdateBlocked =>
      'Não foi possível salvar o lembrete. Tente novamente';

  @override
  String get createReminderErrorGeneric => 'Algo deu errado. Tente novamente.';

  @override
  String createReminderErrorLimitReached(int count) {
    return 'Você atingiu o limite gratuito de $count lembretes. Faça upgrade para criar mais.';
  }

  @override
  String get limitReachedUpgrade => 'Fazer upgrade';

  @override
  String get familySettingsErrorNotFound => 'Família não encontrada';

  @override
  String get familySettingsErrorGeneric => 'Algo deu errado. Tente novamente.';

  @override
  String get familySettingsErrorLastAdmin =>
      'Você é o último administrador. Transfira a administração para outro membro ou exclua o círculo familiar.';

  @override
  String get familySettingsErrorSoleMember =>
      'Você é o único membro. Exclua o círculo familiar em vez de sair.';

  @override
  String get navNotes => 'Notas';

  @override
  String get notesTitle => 'Notas';

  @override
  String get notesTitleLabel => 'Título';

  @override
  String get notesTitleHint => 'Título da Nota';

  @override
  String get notesContentLabel => 'Conteúdo';

  @override
  String get notesContentHint => 'Comece a digitar aqui...';

  @override
  String get notesEmptyTitle => 'Nenhuma nota ainda';

  @override
  String get notesEmptyMessage =>
      'Pensamentos compartilhados, listas de compras ou informações importantes da família aparecerão aqui.';

  @override
  String get notesUnauthenticatedTitle => 'Notas Compartilhadas';

  @override
  String get notesUnauthenticatedMessage =>
      'Entre para criar, compartilhar e organizar notas com seu círculo familiar.';

  @override
  String get notesTitleRequired => 'Digite um título';

  @override
  String get notesTitleTooLong => 'O título deve ter no máximo 100 caracteres';

  @override
  String get notesContentRequired => 'Digite algum conteúdo';

  @override
  String get notesContentTooLong =>
      'O conteúdo deve ter no máximo 300 caracteres';

  @override
  String get notesCreateTitle => 'Nova Nota';

  @override
  String get notesEditTitle => 'Editar Nota';

  @override
  String get notesSave => 'Salvar';

  @override
  String get notesDeleteDialogTitle => 'Remover nota';

  @override
  String get notesDeleteDialogMessage =>
      'Tem certeza que deseja remover esta nota?';

  @override
  String get notesDeleteDialogConfirm => 'Remover';

  @override
  String get notesDeleteDialogCancel => 'Cancelar';

  @override
  String get notesErrorGeneric => 'Não foi possível carregar as notas';

  @override
  String get notesErrorNotFound => 'Nota não encontrada';

  @override
  String get notesErrorOffline => 'Você parece estar offline';

  @override
  String get notesEmptyCreateButton => 'Crie Sua Primeira Nota';

  @override
  String get notesSignInToStart => 'Entrar para Começar';

  @override
  String get notesJoinFamily => 'Entrar em uma Família';

  @override
  String get notesNewToApp => 'Novo no FamilyAdmin?';

  @override
  String get notesCreateAccount => 'Crie uma conta';

  @override
  String notesSharedWith(String family) {
    return 'Compartilhado com $family';
  }

  @override
  String get notesSharedWithYourFamily => 'Compartilhado com sua família';

  @override
  String get notesNoteColor => 'Cor da Nota';

  @override
  String get notesToolbarBold => 'Negrito';

  @override
  String get notesToolbarList => 'Lista';

  @override
  String get notesColorYellow => 'Amarelo';

  @override
  String get notesColorPink => 'Rosa';

  @override
  String get notesColorBlue => 'Azul';

  @override
  String get notesColorGreen => 'Verde';

  @override
  String get notesColorOrange => 'Laranja';

  @override
  String notesTimeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'há $count min',
      one: 'há 1 min',
    );
    return '$_temp0';
  }

  @override
  String notesTimeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'há $count h',
      one: 'há 1 h',
    );
    return '$_temp0';
  }

  @override
  String get notesTimeYesterday => 'Ontem';

  @override
  String get notesErrorNoFamily =>
      'Nenhuma família encontrada. Entre ou crie uma família primeiro.';

  @override
  String notesErrorLimitReached(int count) {
    return 'Você atingiu o limite gratuito de $count notas. Faça upgrade para criar mais.';
  }

  @override
  String get paywallTitle => 'HouseMira Pro';

  @override
  String get paywallLimitReached => 'LIMITE ATINGIDO';

  @override
  String get paywallHeadline => 'Desbloqueie todo o potencial\nda sua casa.';

  @override
  String get paywallSubtext =>
      'Você atingiu o limite gratuito de notas e lembretes compartilhados da família. Os limites são compartilhados por família — faça upgrade para manter sua casa organizada.';

  @override
  String get paywallFeatureUnlimitedTitle => 'Tudo Ilimitado';

  @override
  String get paywallFeatureUnlimitedDescription =>
      'Sem mais limites de notas ou círculos.';

  @override
  String get paywallFeatureSortingTitle => 'Organização Inteligente';

  @override
  String get paywallFeatureSortingDescription =>
      'A IA categoriza a atividade da sua casa.';

  @override
  String get paywallFeatureSyncTitle => 'Sincronização Prioritária';

  @override
  String get paywallFeatureSyncDescription =>
      'Atualizações mais rápidas em todos os dispositivos.';

  @override
  String get paywallAnnualTitle => 'Acesso Anual';

  @override
  String paywallSaveBadge(int percent) {
    return 'ECONOMIZE $percent%';
  }

  @override
  String paywallAnnualNote(String total) {
    return 'Cobrança anual de $total';
  }

  @override
  String get paywallMonthlyTitle => 'Acesso Mensal';

  @override
  String get paywallMonthlyNote => 'Cobrança flexível, cancele quando quiser';

  @override
  String get paywallPerMonth => '/mês';

  @override
  String get paywallCtaTrial => 'Começar 7 dias grátis';

  @override
  String get paywallTerms =>
      'Ao continuar, você concorda com os Termos de Uso e a Política de Privacidade. Seu teste será renovado automaticamente, salvo cancelamento.';

  @override
  String get paywallRestore => 'RESTAURAR COMPRAS';

  @override
  String get paywallLoadFailed =>
      'Não foi possível carregar os planos. Tente de novo.';

  @override
  String get paywallTrialStarted =>
      'Período de teste iniciado (compra simulada)';

  @override
  String get paywallRestoreStarted => 'Compras restauradas (compra simulada)';

  @override
  String get paywallRetry => 'Tentar de novo';
}
