import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('pt')
  ];

  /// Título do aplicativo
  ///
  /// In pt, this message translates to:
  /// **'Lotofácil Pro'**
  String get appTitle;

  /// Título da tela inicial
  ///
  /// In pt, this message translates to:
  /// **'Início'**
  String get home;

  /// Título da aba de jogos
  ///
  /// In pt, this message translates to:
  /// **'Jogos'**
  String get games;

  /// Título da aba de estatísticas
  ///
  /// In pt, this message translates to:
  /// **'Estatísticas'**
  String get statistics;

  /// Título da aba mais
  ///
  /// In pt, this message translates to:
  /// **'Mais'**
  String get more;

  /// Botão para gerar um jogo
  ///
  /// In pt, this message translates to:
  /// **'GERAR JOGO'**
  String get generateGame;

  /// Botão para gerar múltiplos jogos
  ///
  /// In pt, this message translates to:
  /// **'MÚLTIPLOS'**
  String get generateMultiple;

  /// Título do diálogo para gerar múltiplos jogos
  ///
  /// In pt, this message translates to:
  /// **'Gerar Múltiplos Jogos'**
  String get generateMultipleGames;

  /// Mensagem de sucesso ao gerar jogos
  ///
  /// In pt, this message translates to:
  /// **'{count} jogos gerados com sucesso!'**
  String gamesGenerated(int count);

  /// Mensagem de sucesso ao gerar um jogo
  ///
  /// In pt, this message translates to:
  /// **'Jogo gerado com sucesso!'**
  String get gameGenerated;

  /// Label para quantidade de números
  ///
  /// In pt, this message translates to:
  /// **'Quantidade'**
  String get quantity;

  /// Palavra números
  ///
  /// In pt, this message translates to:
  /// **'números'**
  String get numbers;

  /// Título dos filtros avançados
  ///
  /// In pt, this message translates to:
  /// **'Filtros Avançados'**
  String get filters;

  /// Título da seção de números fixos
  ///
  /// In pt, this message translates to:
  /// **'Números Fixos (Teimosinha)'**
  String get fixedNumbers;

  /// Descrição dos números fixos
  ///
  /// In pt, this message translates to:
  /// **'Estes números SEMPRE aparecerão nos jogos.'**
  String get fixedNumbersDescription;

  /// Título da seção de números excluídos
  ///
  /// In pt, this message translates to:
  /// **'Números Excluídos'**
  String get excludedNumbers;

  /// Descrição dos números excluídos
  ///
  /// In pt, this message translates to:
  /// **'Estes números NUNCA aparecerão nos jogos.'**
  String get excludedNumbersDescription;

  /// Botão para limpar filtros
  ///
  /// In pt, this message translates to:
  /// **'Limpar Filtros'**
  String get clearFilters;

  /// Botão de confirmar
  ///
  /// In pt, this message translates to:
  /// **'Confirmar'**
  String get confirm;

  /// Mensagem para ajustar filtros
  ///
  /// In pt, this message translates to:
  /// **'Ajuste os filtros para ter pelo menos {needed} números disponíveis'**
  String adjustFilters(int needed);

  /// Label para estratégia
  ///
  /// In pt, this message translates to:
  /// **'Estratégia'**
  String get strategy;

  /// Estratégia conservadora
  ///
  /// In pt, this message translates to:
  /// **'Conservadora'**
  String get conservative;

  /// Estratégia balanceada
  ///
  /// In pt, this message translates to:
  /// **'Balanceada'**
  String get balanced;

  /// Estratégia agressiva
  ///
  /// In pt, this message translates to:
  /// **'Agressiva'**
  String get aggressive;

  /// Estratégia de cobertura
  ///
  /// In pt, this message translates to:
  /// **'Cobertura'**
  String get coverage;

  /// Estratégia baseada em IA
  ///
  /// In pt, this message translates to:
  /// **'Baseada em IA'**
  String get mlBased;

  /// Título da lista de jogos gerados
  ///
  /// In pt, this message translates to:
  /// **'Jogos Gerados ({count})'**
  String generatedGames(int count);

  /// Mensagem quando não há jogos
  ///
  /// In pt, this message translates to:
  /// **'Nenhum jogo gerado ainda'**
  String get noGames;

  /// Tooltip para conferir jogos
  ///
  /// In pt, this message translates to:
  /// **'Conferir jogos'**
  String get checkGames;

  /// Tooltip para limpar conferência
  ///
  /// In pt, this message translates to:
  /// **'Limpar conferência'**
  String get clearChecks;

  /// Mensagem de conferência
  ///
  /// In pt, this message translates to:
  /// **'Jogos conferidos com concurso {number}'**
  String checkWithContest(int number);

  /// Mensagem para atualizar estatísticas
  ///
  /// In pt, this message translates to:
  /// **'Atualize as estatísticas para obter o último resultado'**
  String get updateStatistics;

  /// Título da tela de seleção de concurso
  ///
  /// In pt, this message translates to:
  /// **'Selecionar Concurso'**
  String get selectContest;

  /// Formato do concurso
  ///
  /// In pt, this message translates to:
  /// **'Concurso {number}'**
  String contest(int number);

  /// Mensagem quando não há concursos
  ///
  /// In pt, this message translates to:
  /// **'Nenhum concurso disponível'**
  String get noContestsAvailable;

  /// Mensagem de erro ao carregar concursos
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar os concursos'**
  String get couldNotLoadContests;

  /// Tooltip para estatísticas detalhadas
  ///
  /// In pt, this message translates to:
  /// **'Estatísticas detalhadas'**
  String get detailedStatistics;

  /// Título do diálogo sobre IA
  ///
  /// In pt, this message translates to:
  /// **'Como a IA pensa?'**
  String get howAIThinks;

  /// Descrição de como a IA funciona
  ///
  /// In pt, this message translates to:
  /// **'O modelo analisa os últimos 100 sorteios. Números que saem mais vezes recentemente ganham mais peso (Decaimento Temporal). A cada novo concurso processado, ela ajusta as probabilidades para sugerir os números mais quentes do momento.'**
  String get howAIThinksDescription;

  /// Botão entendi
  ///
  /// In pt, this message translates to:
  /// **'Entendi'**
  String get understood;

  /// Título da tela de exportar/importar
  ///
  /// In pt, this message translates to:
  /// **'Exportar/Importar'**
  String get exportImport;

  /// Botão exportar
  ///
  /// In pt, this message translates to:
  /// **'Exportar'**
  String get export;

  /// Botão importar
  ///
  /// In pt, this message translates to:
  /// **'Importar'**
  String get import;

  /// Mensagem de sucesso ao exportar
  ///
  /// In pt, this message translates to:
  /// **'Jogos exportados com sucesso!'**
  String get exportSuccess;

  /// Mensagem de sucesso ao importar
  ///
  /// In pt, this message translates to:
  /// **'Jogos importados com sucesso!'**
  String get importSuccess;

  /// Mensagem de erro ao exportar
  ///
  /// In pt, this message translates to:
  /// **'Erro ao exportar jogos'**
  String get exportError;

  /// Mensagem de erro ao importar
  ///
  /// In pt, this message translates to:
  /// **'Erro ao importar jogos'**
  String get importError;

  /// Título da tela de configurações
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get settings;

  /// Título da seção de aparência
  ///
  /// In pt, this message translates to:
  /// **'Aparência'**
  String get appearance;

  /// Modo claro
  ///
  /// In pt, this message translates to:
  /// **'Modo Claro'**
  String get lightMode;

  /// Modo escuro
  ///
  /// In pt, this message translates to:
  /// **'Modo Escuro'**
  String get darkMode;

  /// Seguir sistema
  ///
  /// In pt, this message translates to:
  /// **'Seguir Sistema'**
  String get systemMode;

  /// Título da seção de idioma
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get language;

  /// Português
  ///
  /// In pt, this message translates to:
  /// **'Português'**
  String get portuguese;

  /// Inglês
  ///
  /// In pt, this message translates to:
  /// **'Inglês'**
  String get english;

  /// Espanhol
  ///
  /// In pt, this message translates to:
  /// **'Espanhol'**
  String get spanish;

  /// Título do diálogo de rodízio
  ///
  /// In pt, this message translates to:
  /// **'Gerar Sistema de Rodízio'**
  String get wheelGenerator;

  /// Rodízio abreviado
  ///
  /// In pt, this message translates to:
  /// **'Rodízio Abreviado'**
  String get abbreviatedWheel;

  /// Rodízio completo
  ///
  /// In pt, this message translates to:
  /// **'Rodízio Completo'**
  String get fullWheel;

  /// Label para máximo de jogos
  ///
  /// In pt, this message translates to:
  /// **'Máximo de Jogos'**
  String get maxGames;

  /// Instrução para selecionar números
  ///
  /// In pt, this message translates to:
  /// **'Selecione os números para o rodízio'**
  String get selectNumbers;

  /// Título de atenção
  ///
  /// In pt, this message translates to:
  /// **'Atenção!'**
  String get attention;

  /// Mensagem sobre rodízio completo
  ///
  /// In pt, this message translates to:
  /// **'Rodízio completo gerará {count} jogos.'**
  String fullWheelWillGenerate(int count);

  /// Aviso sobre rodízio completo
  ///
  /// In pt, this message translates to:
  /// **'Isso pode ser muito! Considere usar rodízio abreviado.'**
  String get considerAbbreviated;

  /// Mensagem de sucesso ao gerar rodízio
  ///
  /// In pt, this message translates to:
  /// **'Rodízio {type} gerado com sucesso!'**
  String wheelGeneratedSuccess(String type);

  /// Abreviado
  ///
  /// In pt, this message translates to:
  /// **'abreviado'**
  String get abbreviated;

  /// Completo
  ///
  /// In pt, this message translates to:
  /// **'completo'**
  String get full;

  /// Título do diálogo sobre padrões
  ///
  /// In pt, this message translates to:
  /// **'Sobre os Padrões'**
  String get aboutPatterns;

  /// Descrição dos padrões
  ///
  /// In pt, this message translates to:
  /// **'Esta análise identifica padrões frequentes nos resultados históricos da Lotofácil, como sequências, clusters e pares de números que aparecem juntos com frequência. Use essas informações para criar jogos mais estratégicos.'**
  String get patternsDescription;

  /// Botão fechar
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get close;

  /// Tooltip de informações
  ///
  /// In pt, this message translates to:
  /// **'Informações'**
  String get information;

  /// Título de erro
  ///
  /// In pt, this message translates to:
  /// **'Erro'**
  String get error;

  /// Botão tentar novamente
  ///
  /// In pt, this message translates to:
  /// **'Tentar Novamente'**
  String get tryAgain;

  /// Mensagem de sem conexão
  ///
  /// In pt, this message translates to:
  /// **'Sem conexão com a internet'**
  String get noConnection;

  /// Mensagem de timeout
  ///
  /// In pt, this message translates to:
  /// **'Tempo de conexão esgotado'**
  String get connectionTimeout;

  /// Mensagem de erro ao buscar dados
  ///
  /// In pt, this message translates to:
  /// **'Erro ao buscar dados'**
  String get errorLoadingData;

  /// Mensagem genérica de erro
  ///
  /// In pt, this message translates to:
  /// **'Ocorreu um erro'**
  String get anErrorOccurred;

  /// Mensagem de jogo duplicado
  ///
  /// In pt, this message translates to:
  /// **'Jogo duplicado. Tente novamente.'**
  String get duplicateGame;

  /// Mensagem de jogo similar
  ///
  /// In pt, this message translates to:
  /// **'Jogo muito similar. Tente novamente.'**
  String get similarGame;

  /// Mensagem de números insuficientes
  ///
  /// In pt, this message translates to:
  /// **'Não há números suficientes disponíveis'**
  String get insufficientNumbers;

  /// Mensagem para selecionar mais números
  ///
  /// In pt, this message translates to:
  /// **'Selecione mais números'**
  String get selectMoreNumbers;

  /// Mensagem de validação de quantidade
  ///
  /// In pt, this message translates to:
  /// **'Quantidade deve estar entre 15 e 20'**
  String get quantityBetween;

  /// Mensagem de rodízio completo muito grande
  ///
  /// In pt, this message translates to:
  /// **'Rodízio completo geraria muitos jogos. Use rodízio abreviado ou selecione menos números.'**
  String get fullWheelTooMany;

  /// Mensagem de validação
  ///
  /// In pt, this message translates to:
  /// **'Números fixos e excluídos não podem ser os mesmos'**
  String get fixedExcludedSame;

  /// Mensagem de validação
  ///
  /// In pt, this message translates to:
  /// **'Quantidade de números fixos excede o tamanho do jogo'**
  String get fixedExceedsQuantity;

  /// Mensagem de nenhum número disponível
  ///
  /// In pt, this message translates to:
  /// **'Nenhum número disponível para seleção'**
  String get noNumbersAvailable;

  /// Mensagem de erro ao importar JSON
  ///
  /// In pt, this message translates to:
  /// **'Erro ao importar arquivo JSON'**
  String get errorImportingJSON;

  /// Mensagem de erro ao importar CSV
  ///
  /// In pt, this message translates to:
  /// **'Erro ao importar arquivo CSV'**
  String get errorImportingCSV;

  /// Mensagem de necessidade de resultados históricos
  ///
  /// In pt, this message translates to:
  /// **'É necessário ter resultados históricos para simulação'**
  String get needHistoricalResults;

  /// Título de números disponíveis
  ///
  /// In pt, this message translates to:
  /// **'Números Disponíveis'**
  String get availableNumbers;

  /// Aviso de números insuficientes
  ///
  /// In pt, this message translates to:
  /// **'Atenção: Números Insuficientes'**
  String get insufficientNumbersWarning;

  /// Label disponíveis
  ///
  /// In pt, this message translates to:
  /// **'Disponíveis'**
  String get available;

  /// Label necessários
  ///
  /// In pt, this message translates to:
  /// **'Necessários'**
  String get needed;

  /// Mensagem de atenção sobre filtros
  ///
  /// In pt, this message translates to:
  /// **'Atenção: Com estes filtros, apenas {available} números estarão disponíveis, mas você precisa de {needed}. Ative outros filtros ou reduza a quantidade do jogo.'**
  String attentionFilters(int available, int needed);

  /// Título da quantidade de números
  ///
  /// In pt, this message translates to:
  /// **'Quantidade de Números'**
  String get quantityOfNumbers;

  /// Título da estratégia de geração
  ///
  /// In pt, this message translates to:
  /// **'Estratégia de Geração'**
  String get generationStrategy;

  /// Descrição da escolha de estratégia
  ///
  /// In pt, this message translates to:
  /// **'Escolha como os números serão selecionados'**
  String get chooseStrategy;

  /// Título de jogos recentes
  ///
  /// In pt, this message translates to:
  /// **'Jogos Recentes'**
  String get recentGames;

  /// Label total de jogos
  ///
  /// In pt, this message translates to:
  /// **'Total de Jogos'**
  String get totalGames;

  /// Label vitórias
  ///
  /// In pt, this message translates to:
  /// **'Vitórias'**
  String get wins;

  /// Label melhor pontuação
  ///
  /// In pt, this message translates to:
  /// **'Melhor Pontuação'**
  String get bestScore;

  /// Título da aba meus jogos
  ///
  /// In pt, this message translates to:
  /// **'Meus Jogos'**
  String get myGames;

  /// Subtítulo do estado vazio quando não há jogos
  ///
  /// In pt, this message translates to:
  /// **'Use os botões acima para gerar seus jogos'**
  String get emptyStateNoGamesSubtitle;

  /// Título quando não há resultados de busca
  ///
  /// In pt, this message translates to:
  /// **'Nenhum jogo encontrado'**
  String get emptyStateNoSearchResults;

  /// Subtítulo quando não há resultados de busca
  ///
  /// In pt, this message translates to:
  /// **'Tente ajustar os filtros ou busca'**
  String get emptyStateNoSearchResultsSubtitle;

  /// Botão para limpar filtros no estado vazio
  ///
  /// In pt, this message translates to:
  /// **'Limpar Filtros'**
  String get emptyStateClearFilters;

  /// Título quando não há dados
  ///
  /// In pt, this message translates to:
  /// **'Nenhum dado disponível'**
  String get emptyStateNoData;

  /// Subtítulo quando não há dados
  ///
  /// In pt, this message translates to:
  /// **'Atualize para carregar os dados mais recentes'**
  String get emptyStateNoDataSubtitle;

  /// Título da seção de notificações
  ///
  /// In pt, this message translates to:
  /// **'Notificações'**
  String get notifications;

  /// Descrição das notificações
  ///
  /// In pt, this message translates to:
  /// **'Ativar todas as notificações'**
  String get notificationsDescription;

  /// Título dos lembretes de sorteios
  ///
  /// In pt, this message translates to:
  /// **'Lembretes de Sorteios'**
  String get contestReminders;

  /// Descrição dos lembretes de sorteios
  ///
  /// In pt, this message translates to:
  /// **'Notificar antes dos sorteios'**
  String get contestRemindersDescription;

  /// Label do horário do lembrete
  ///
  /// In pt, this message translates to:
  /// **'Horário do Lembrete'**
  String get reminderTime;

  /// Título de novos resultados
  ///
  /// In pt, this message translates to:
  /// **'Novos Resultados'**
  String get newResults;

  /// Descrição de novos resultados
  ///
  /// In pt, this message translates to:
  /// **'Notificar quando houver novos resultados'**
  String get newResultsDescription;

  /// Título de jogos premiados
  ///
  /// In pt, this message translates to:
  /// **'Jogos Premiados'**
  String get prizeNotifications;

  /// Descrição de jogos premiados
  ///
  /// In pt, this message translates to:
  /// **'Notificar quando seus jogos ganharem'**
  String get prizeNotificationsDescription;

  /// Título da notificação de lembrete
  ///
  /// In pt, this message translates to:
  /// **'Lembrete de Sorteio'**
  String get contestReminderTitle;

  /// Corpo da notificação de lembrete
  ///
  /// In pt, this message translates to:
  /// **'Hoje tem sorteio da Lotofácil! Não esqueça de apostar.'**
  String get contestReminderBody;

  /// Título da notificação de novo resultado
  ///
  /// In pt, this message translates to:
  /// **'Novo Resultado - Concurso {number}'**
  String newResultTitle(int number);

  /// Corpo da notificação de novo resultado
  ///
  /// In pt, this message translates to:
  /// **'Confira os números sorteados'**
  String get newResultBody;

  /// Título da notificação de prêmio
  ///
  /// In pt, this message translates to:
  /// **'Parabéns! Você ganhou!'**
  String get prizeTitle;

  /// Corpo da notificação de prêmio (um jogo)
  ///
  /// In pt, this message translates to:
  /// **'Um de seus jogos teve {matches} acertos no concurso {contest}!'**
  String prizeBodySingle(int matches, int contest);

  /// Corpo da notificação de prêmio (múltiplos jogos)
  ///
  /// In pt, this message translates to:
  /// **'{count} de seus jogos tiveram acertos no concurso {contest}! Melhor: {best} acertos.'**
  String prizeBodyMultiple(int count, int contest, int best);

  /// Título do tema
  ///
  /// In pt, this message translates to:
  /// **'Tema'**
  String get theme;

  /// Título do diálogo de seleção de tema
  ///
  /// In pt, this message translates to:
  /// **'Selecionar Tema'**
  String get selectTheme;

  /// Título do feedback háptico
  ///
  /// In pt, this message translates to:
  /// **'Feedback Háptico'**
  String get hapticFeedback;

  /// Descrição do feedback háptico
  ///
  /// In pt, this message translates to:
  /// **'Vibração ao tocar elementos'**
  String get hapticFeedbackDescription;

  /// Título da seção sobre
  ///
  /// In pt, this message translates to:
  /// **'Sobre'**
  String get about;

  /// Descrição do aplicativo
  ///
  /// In pt, this message translates to:
  /// **'Gerador de jogos baseado em estatísticas'**
  String get appDescription;

  /// Label de versão
  ///
  /// In pt, this message translates to:
  /// **'Versão'**
  String get version;

  /// Texto de carregamento
  ///
  /// In pt, this message translates to:
  /// **'Carregando...'**
  String get loading;

  /// Título da seção de ações
  ///
  /// In pt, this message translates to:
  /// **'Ações'**
  String get actions;

  /// Descrição de configurações
  ///
  /// In pt, this message translates to:
  /// **'Ajustes e preferências'**
  String get settingsAndPreferences;

  /// Descrição de exportar/importar
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar e importar jogos'**
  String get shareAndImportGames;

  /// Descrição de selecionar concurso
  ///
  /// In pt, this message translates to:
  /// **'Escolher concurso para conferir jogos'**
  String get chooseContestToCheck;

  /// Título da seção ML & Analytics
  ///
  /// In pt, this message translates to:
  /// **'Machine Learning & Analytics'**
  String get mlAnalytics;

  /// Título de performance do ML
  ///
  /// In pt, this message translates to:
  /// **'Performance do ML'**
  String get mlPerformance;

  /// Descrição de performance do ML
  ///
  /// In pt, this message translates to:
  /// **'Histórico e métricas de previsões'**
  String get mlPerformanceDescription;

  /// Título de comparação de estratégias
  ///
  /// In pt, this message translates to:
  /// **'Comparação de Estratégias'**
  String get strategyComparison;

  /// Descrição de comparação de estratégias
  ///
  /// In pt, this message translates to:
  /// **'Análise de performance por estratégia'**
  String get strategyComparisonDescription;

  /// Título de análise de correlação
  ///
  /// In pt, this message translates to:
  /// **'Análise de Correlação'**
  String get correlationAnalysis;

  /// Descrição de análise de correlação
  ///
  /// In pt, this message translates to:
  /// **'Correlações entre números'**
  String get correlationAnalysisDescription;

  /// Título de predições de padrões
  ///
  /// In pt, this message translates to:
  /// **'Predições de Padrões'**
  String get patternPredictions;

  /// Descrição de predições de padrões
  ///
  /// In pt, this message translates to:
  /// **'Padrões previstos para próximos sorteios'**
  String get patternPredictionsDescription;

  /// Label de números quentes
  ///
  /// In pt, this message translates to:
  /// **'Quentes'**
  String get hot;

  /// Label de números frios
  ///
  /// In pt, this message translates to:
  /// **'Frios'**
  String get cold;

  /// Título do termômetro de números
  ///
  /// In pt, this message translates to:
  /// **'Termômetro de Números'**
  String get numberThermometer;

  /// Título da tela de raio-x
  ///
  /// In pt, this message translates to:
  /// **'Raio-X da Inteligência'**
  String get intelligenceXRay;

  /// Texto de treinamento do modelo
  ///
  /// In pt, this message translates to:
  /// **'TREINANDO MODELO...'**
  String get trainingModel;

  /// Texto de modelo atualizado
  ///
  /// In pt, this message translates to:
  /// **'MODELO ATUALIZADO'**
  String get modelUpdated;

  /// Label de concurso
  ///
  /// In pt, this message translates to:
  /// **'Concurso:'**
  String get contestLabel;

  /// Label de confiança
  ///
  /// In pt, this message translates to:
  /// **'CONFIANÇA'**
  String get confidence;

  /// Label de número
  ///
  /// In pt, this message translates to:
  /// **'Número'**
  String get numberLabel;

  /// Label de probabilidade
  ///
  /// In pt, this message translates to:
  /// **'Prob:'**
  String get probability;

  /// Texto de processamento
  ///
  /// In pt, this message translates to:
  /// **'PROCESSANDO...'**
  String get processing;

  /// Botão de reproduzir aprendizado
  ///
  /// In pt, this message translates to:
  /// **'REPRODUZIR APRENDIZADO'**
  String get replayLearning;

  /// Label de ordenar por
  ///
  /// In pt, this message translates to:
  /// **'Ordenar por:'**
  String get sortBy;

  /// Label de data
  ///
  /// In pt, this message translates to:
  /// **'Data'**
  String get date;

  /// Label de pontos
  ///
  /// In pt, this message translates to:
  /// **'Pontos'**
  String get points;

  /// Label de números
  ///
  /// In pt, this message translates to:
  /// **'Números'**
  String get numbersLabel;

  /// Label de qualidade
  ///
  /// In pt, this message translates to:
  /// **'Qualidade'**
  String get quality;

  /// Texto de mostrar apenas alta qualidade
  ///
  /// In pt, this message translates to:
  /// **'Mostrar apenas jogos de alta qualidade (≥65)'**
  String get showHighQualityOnly;

  /// Texto de mostrar análise de cobertura
  ///
  /// In pt, this message translates to:
  /// **'Mostrar análise de cobertura'**
  String get showCoverageAnalysis;

  /// Placeholder de busca
  ///
  /// In pt, this message translates to:
  /// **'Buscar por números...'**
  String get searchByNumbers;

  /// Tooltip de compartilhar
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar'**
  String get share;

  /// Label de limpar
  ///
  /// In pt, this message translates to:
  /// **'Limpar'**
  String get clear;

  /// Texto de último resultado
  ///
  /// In pt, this message translates to:
  /// **'Último resultado'**
  String get lastResult;

  /// Texto de selecionar concurso
  ///
  /// In pt, this message translates to:
  /// **'Selecionar concurso'**
  String get selectContestLabel;

  /// Label de jogo singular
  ///
  /// In pt, this message translates to:
  /// **'jogo'**
  String get gamesLabel;

  /// Label de jogos plural
  ///
  /// In pt, this message translates to:
  /// **'jogos'**
  String get gamesLabelPlural;

  /// Cabeçalho do CSV
  ///
  /// In pt, this message translates to:
  /// **'Jogo,Números,Data de Criação,Pontos,Concurso'**
  String get csvHeader;

  /// Título do PDF
  ///
  /// In pt, this message translates to:
  /// **'Meus Jogos da Lotofácil'**
  String get pdfTitle;

  /// Label de total de jogos no PDF
  ///
  /// In pt, this message translates to:
  /// **'Total de jogos:'**
  String get pdfTotalGames;

  /// Texto de gerado por no PDF
  ///
  /// In pt, this message translates to:
  /// **'Gerado pelo LotoGenius'**
  String get pdfGeneratedBy;

  /// Label de números no PDF
  ///
  /// In pt, this message translates to:
  /// **'Números'**
  String get pdfNumbers;

  /// Label de concurso no PDF
  ///
  /// In pt, this message translates to:
  /// **'Concurso'**
  String get pdfContest;

  /// Subtítulo do aplicativo na splash screen
  ///
  /// In pt, this message translates to:
  /// **'Gerador Inteligente de Jogos'**
  String get appSubtitle;

  /// Mensagem de carregamento de dados locais
  ///
  /// In pt, this message translates to:
  /// **'Carregando dados locais...'**
  String get loadingLocalData;

  /// Mensagem de carregamento de estatísticas
  ///
  /// In pt, this message translates to:
  /// **'Carregando estatísticas...'**
  String get loadingStatistics;

  /// Mensagem de finalização do carregamento
  ///
  /// In pt, this message translates to:
  /// **'Finalizando...'**
  String get finalizing;

  /// Mensagem de erro durante o carregamento
  ///
  /// In pt, this message translates to:
  /// **'Erro ao carregar. Continuando...'**
  String get loadingError;

  /// Tooltip para alternar tema
  ///
  /// In pt, this message translates to:
  /// **'Alternar tema'**
  String get toggleTheme;

  /// Tooltip para atualizar estatísticas da API
  ///
  /// In pt, this message translates to:
  /// **'Atualizar estatísticas da API'**
  String get updateStatisticsAPI;

  /// Formato do botão de filtros avançados
  ///
  /// In pt, this message translates to:
  /// **'Filtros Avançados ({fixed} Fixos, {excluded} Excluídos)'**
  String filtersAdvancedFormat(int fixed, int excluded);

  /// Contagem de jogos
  ///
  /// In pt, this message translates to:
  /// **'{count} jogos'**
  String gameCount(int count);

  /// Título para compartilhar jogos
  ///
  /// In pt, this message translates to:
  /// **'Meus Jogos da Lotofácil:\n\n'**
  String get shareGamesTitle;

  /// No description provided for @moreHello.
  ///
  /// In pt, this message translates to:
  /// **'Olá!'**
  String get moreHello;

  /// No description provided for @moreStartFirstGame.
  ///
  /// In pt, this message translates to:
  /// **'COMECE GERANDO SEU PRIMEIRO JOGO'**
  String get moreStartFirstGame;

  /// No description provided for @moreStatsLine.
  ///
  /// In pt, this message translates to:
  /// **'{games} JOGOS · {wins} VITÓRIAS'**
  String moreStatsLine(int games, int wins);

  /// No description provided for @morePillWins.
  ///
  /// In pt, this message translates to:
  /// **'Vitórias'**
  String get morePillWins;

  /// No description provided for @morePillGames.
  ///
  /// In pt, this message translates to:
  /// **'Jogos'**
  String get morePillGames;

  /// No description provided for @morePillBest.
  ///
  /// In pt, this message translates to:
  /// **'Melhor'**
  String get morePillBest;

  /// No description provided for @morePreferences.
  ///
  /// In pt, this message translates to:
  /// **'Preferências'**
  String get morePreferences;

  /// No description provided for @moreVibration.
  ///
  /// In pt, this message translates to:
  /// **'Vibração'**
  String get moreVibration;

  /// No description provided for @moreGameSection.
  ///
  /// In pt, this message translates to:
  /// **'Jogo'**
  String get moreGameSection;

  /// No description provided for @moreDefaultStrategy.
  ///
  /// In pt, this message translates to:
  /// **'Estratégia padrão'**
  String get moreDefaultStrategy;

  /// No description provided for @moreDefaultFilters.
  ///
  /// In pt, this message translates to:
  /// **'Filtros padrão'**
  String get moreDefaultFilters;

  /// No description provided for @moreActiveCount.
  ///
  /// In pt, this message translates to:
  /// **'{count} ativos'**
  String moreActiveCount(int count);

  /// No description provided for @moreSmartBalance.
  ///
  /// In pt, this message translates to:
  /// **'Equilíbrio automático'**
  String get moreSmartBalance;

  /// No description provided for @moreAnalysisSection.
  ///
  /// In pt, this message translates to:
  /// **'Análises'**
  String get moreAnalysisSection;

  /// No description provided for @morePatternPredictions.
  ///
  /// In pt, this message translates to:
  /// **'Previsões de padrões'**
  String get morePatternPredictions;

  /// No description provided for @moreDataSection.
  ///
  /// In pt, this message translates to:
  /// **'Dados'**
  String get moreDataSection;

  /// No description provided for @moreExportImport.
  ///
  /// In pt, this message translates to:
  /// **'Exportar / Importar jogos'**
  String get moreExportImport;

  /// No description provided for @moreSelectContest.
  ///
  /// In pt, this message translates to:
  /// **'Selecionar concurso'**
  String get moreSelectContest;

  /// No description provided for @moreAboutApp.
  ///
  /// In pt, this message translates to:
  /// **'Sobre o app'**
  String get moreAboutApp;

  /// No description provided for @moreRateApp.
  ///
  /// In pt, this message translates to:
  /// **'Avalie o app'**
  String get moreRateApp;

  /// No description provided for @aboutVersion.
  ///
  /// In pt, this message translates to:
  /// **'Versão'**
  String get aboutVersion;

  /// No description provided for @aboutDisclaimerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Aviso legal'**
  String get aboutDisclaimerTitle;

  /// No description provided for @aboutDisclaimerBody.
  ///
  /// In pt, this message translates to:
  /// **'O LotoGenius é um aplicativo independente, sem qualquer vínculo com a Caixa Econômica Federal ou com a Lotofácil. Os jogos gerados têm caráter exclusivamente recreativo e estatístico — não há garantia de prêmios. Jogue com responsabilidade.'**
  String get aboutDisclaimerBody;

  /// No description provided for @aboutPrivacyPolicy.
  ///
  /// In pt, this message translates to:
  /// **'Política de Privacidade'**
  String get aboutPrivacyPolicy;

  /// No description provided for @aboutOpenSourceLicenses.
  ///
  /// In pt, this message translates to:
  /// **'Licenças de software'**
  String get aboutOpenSourceLicenses;

  /// No description provided for @shareAppMessage.
  ///
  /// In pt, this message translates to:
  /// **'Confira o LotoGenius — gerador inteligente de jogos da Lotofácil!'**
  String get shareAppMessage;

  /// general
  ///
  /// In pt, this message translates to:
  /// **'Geral'**
  String get general;

  /// strategyEyebrow
  ///
  /// In pt, this message translates to:
  /// **'ESTRATÉGIA PADRÃO'**
  String get strategyEyebrow;

  /// filtersEyebrow
  ///
  /// In pt, this message translates to:
  /// **'FILTROS PADRÃO'**
  String get filtersEyebrow;

  /// languageEyebrow
  ///
  /// In pt, this message translates to:
  /// **'IDIOMA'**
  String get languageEyebrow;

  /// moreFiltersSummary
  ///
  /// In pt, this message translates to:
  /// **'Fixos: {fixed} · Excluídos: {excluded}'**
  String moreFiltersSummary(int fixed, int excluded);

  /// moreConfigureIndividualNumbers
  ///
  /// In pt, this message translates to:
  /// **'Configure números individuais na tela Gerar.'**
  String get moreConfigureIndividualNumbers;

  /// filterExcludeLow
  ///
  /// In pt, this message translates to:
  /// **'Excluir números baixos (1–12)'**
  String get filterExcludeLow;

  /// filterExcludeHigh
  ///
  /// In pt, this message translates to:
  /// **'Excluir números altos (13–25)'**
  String get filterExcludeHigh;

  /// filterExcludeDecade1
  ///
  /// In pt, this message translates to:
  /// **'Excluir 1ª dezena (1–9)'**
  String get filterExcludeDecade1;

  /// filterExcludeDecade2
  ///
  /// In pt, this message translates to:
  /// **'Excluir 2ª dezena (10–19)'**
  String get filterExcludeDecade2;

  /// filterExcludeDecade3
  ///
  /// In pt, this message translates to:
  /// **'Excluir 3ª dezena (20–25)'**
  String get filterExcludeDecade3;

  /// filterMaxGap
  ///
  /// In pt, this message translates to:
  /// **'Distância máxima: {gap}'**
  String filterMaxGap(int gap);

  /// clearAllFilters
  ///
  /// In pt, this message translates to:
  /// **'Limpar todos os filtros'**
  String get clearAllFilters;

  /// correlationAnalysisTitle
  ///
  /// In pt, this message translates to:
  /// **'Análise de Correlação'**
  String get correlationAnalysisTitle;

  /// mlPerformanceTitle
  ///
  /// In pt, this message translates to:
  /// **'Performance do ML'**
  String get mlPerformanceTitle;

  /// patternPredictionsTitle
  ///
  /// In pt, this message translates to:
  /// **'Predições de Padrões'**
  String get patternPredictionsTitle;

  /// exportImportTitle
  ///
  /// In pt, this message translates to:
  /// **'Exportar/Importar Jogos'**
  String get exportImportTitle;

  /// strategyComparisonTitle
  ///
  /// In pt, this message translates to:
  /// **'Comparação de Estratégias'**
  String get strategyComparisonTitle;

  /// cancel
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// noDataAvailable
  ///
  /// In pt, this message translates to:
  /// **'Nenhum dado disponível'**
  String get noDataAvailable;

  /// selectNumber
  ///
  /// In pt, this message translates to:
  /// **'Selecione um número'**
  String get selectNumber;

  /// pairs
  ///
  /// In pt, this message translates to:
  /// **'Pares'**
  String get pairs;

  /// triplets
  ///
  /// In pt, this message translates to:
  /// **'Triplas'**
  String get triplets;

  /// correlationNoSignificant
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma correlação significativa encontrada'**
  String get correlationNoSignificant;

  /// correlationSignificantTitle
  ///
  /// In pt, this message translates to:
  /// **'Correlações Significativas'**
  String get correlationSignificantTitle;

  /// correlationCorrelatedNumbers
  ///
  /// In pt, this message translates to:
  /// **'Números Correlacionados'**
  String get correlationCorrelatedNumbers;

  /// correlationNoTriplets
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma tripla correlacionada encontrada'**
  String get correlationNoTriplets;

  /// correlationTopTriplets
  ///
  /// In pt, this message translates to:
  /// **'Top Triplas Correlacionadas'**
  String get correlationTopTriplets;

  /// correlationLabel
  ///
  /// In pt, this message translates to:
  /// **'Correlação'**
  String get correlationLabel;

  /// expectedLabel
  ///
  /// In pt, this message translates to:
  /// **'Esperado'**
  String get expectedLabel;

  /// correlationAppearTogether
  ///
  /// In pt, this message translates to:
  /// **'Estes números tendem a aparecer juntos'**
  String get correlationAppearTogether;

  /// correlationRarelyTogether
  ///
  /// In pt, this message translates to:
  /// **'Estes números raramente aparecem juntos'**
  String get correlationRarelyTogether;

  /// mlNoData
  ///
  /// In pt, this message translates to:
  /// **'Nenhum dado de performance'**
  String get mlNoData;

  /// mlNoDataSubtitle
  ///
  /// In pt, this message translates to:
  /// **'O histórico será preenchido conforme\nas previsões forem avaliadas'**
  String get mlNoDataSubtitle;

  /// mlEvaluations
  ///
  /// In pt, this message translates to:
  /// **'Avaliações'**
  String get mlEvaluations;

  /// mlAvgPrecision
  ///
  /// In pt, this message translates to:
  /// **'Precisão Média'**
  String get mlAvgPrecision;

  /// mlAvgRecall
  ///
  /// In pt, this message translates to:
  /// **'Recall Média'**
  String get mlAvgRecall;

  /// mlBest
  ///
  /// In pt, this message translates to:
  /// **'Melhor'**
  String get mlBest;

  /// mlWorst
  ///
  /// In pt, this message translates to:
  /// **'Pior'**
  String get mlWorst;

  /// mlEvaluationsHistory
  ///
  /// In pt, this message translates to:
  /// **'Histórico de Avaliações'**
  String get mlEvaluationsHistory;

  /// mlPrecision
  ///
  /// In pt, this message translates to:
  /// **'Precisão'**
  String get mlPrecision;

  /// mlRecall
  ///
  /// In pt, this message translates to:
  /// **'Recall'**
  String get mlRecall;

  /// mlDate
  ///
  /// In pt, this message translates to:
  /// **'Data'**
  String get mlDate;

  /// mlHits
  ///
  /// In pt, this message translates to:
  /// **'Acertos'**
  String get mlHits;

  /// mlDrawnNumbers
  ///
  /// In pt, this message translates to:
  /// **'Números Sorteados'**
  String get mlDrawnNumbers;

  /// mlClearHistory
  ///
  /// In pt, this message translates to:
  /// **'Limpar Histórico'**
  String get mlClearHistory;

  /// mlHistoryCleared
  ///
  /// In pt, this message translates to:
  /// **'Histórico limpo com sucesso'**
  String get mlHistoryCleared;

  /// patternsInsufficientData
  ///
  /// In pt, this message translates to:
  /// **'Dados insuficientes'**
  String get patternsInsufficientData;

  /// patternsInsufficientDataSubtitle
  ///
  /// In pt, this message translates to:
  /// **'São necessários pelo menos 10 resultados\nhistóricos para gerar predições'**
  String get patternsInsufficientDataSubtitle;

  /// patternsNoPredictions
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma predição disponível'**
  String get patternsNoPredictions;

  /// patternsDescriptionShort
  ///
  /// In pt, this message translates to:
  /// **'Padrões previstos para o próximo sorteio baseados em análise histórica e tendências'**
  String get patternsDescriptionShort;

  /// patternTypeSequence
  ///
  /// In pt, this message translates to:
  /// **'Sequência'**
  String get patternTypeSequence;

  /// patternTypeCluster
  ///
  /// In pt, this message translates to:
  /// **'Cluster'**
  String get patternTypeCluster;

  /// patternTypePair
  ///
  /// In pt, this message translates to:
  /// **'Par'**
  String get patternTypePair;

  /// confidence2
  ///
  /// In pt, this message translates to:
  /// **'Confiança'**
  String get confidence2;

  /// typeLabel
  ///
  /// In pt, this message translates to:
  /// **'Tipo'**
  String get typeLabel;

  /// strategyNoData
  ///
  /// In pt, this message translates to:
  /// **'Nenhum dado disponível'**
  String get strategyNoData;

  /// strategyNoDataSubtitle
  ///
  /// In pt, this message translates to:
  /// **'Gere jogos com diferentes estratégias\npara ver comparações'**
  String get strategyNoDataSubtitle;

  /// strategyRanking
  ///
  /// In pt, this message translates to:
  /// **'Ranking de Estratégias'**
  String get strategyRanking;

  /// strategyTotalGames
  ///
  /// In pt, this message translates to:
  /// **'Total de Jogos'**
  String get strategyTotalGames;

  /// strategyChecked
  ///
  /// In pt, this message translates to:
  /// **'Conferidos'**
  String get strategyChecked;

  /// strategyWinRate
  ///
  /// In pt, this message translates to:
  /// **'Taxa de Vitórias'**
  String get strategyWinRate;

  /// strategyAvgPoints
  ///
  /// In pt, this message translates to:
  /// **'Média de Pontos'**
  String get strategyAvgPoints;

  /// strategyPointDistribution
  ///
  /// In pt, this message translates to:
  /// **'Distribuição de Pontos'**
  String get strategyPointDistribution;

  /// exportGames
  ///
  /// In pt, this message translates to:
  /// **'Exportar Jogos'**
  String get exportGames;

  /// exportNoGames
  ///
  /// In pt, this message translates to:
  /// **'Nenhum jogo para exportar'**
  String get exportNoGames;

  /// exportAsJson
  ///
  /// In pt, this message translates to:
  /// **'Exportar como JSON'**
  String get exportAsJson;

  /// exportAsCsv
  ///
  /// In pt, this message translates to:
  /// **'Exportar como CSV'**
  String get exportAsCsv;

  /// exportAsPdf
  ///
  /// In pt, this message translates to:
  /// **'Exportar como PDF'**
  String get exportAsPdf;

  /// shareAsText
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar como Texto'**
  String get shareAsText;

  /// qrCodes
  ///
  /// In pt, this message translates to:
  /// **'QR Codes'**
  String get qrCodes;

  /// qrCodesDescription
  ///
  /// In pt, this message translates to:
  /// **'Visualize ou compartilhe QR codes dos seus jogos'**
  String get qrCodesDescription;

  /// viewQrCodes
  ///
  /// In pt, this message translates to:
  /// **'Ver QR Codes'**
  String get viewQrCodes;

  /// importGames
  ///
  /// In pt, this message translates to:
  /// **'Importar Jogos'**
  String get importGames;

  /// importDescription
  ///
  /// In pt, this message translates to:
  /// **'Importe jogos de um arquivo JSON ou CSV'**
  String get importDescription;

  /// selectFile
  ///
  /// In pt, this message translates to:
  /// **'Selecionar Arquivo'**
  String get selectFile;

  /// csvExportedSuccess
  ///
  /// In pt, this message translates to:
  /// **'Jogos exportados como CSV!'**
  String get csvExportedSuccess;

  /// pdfExportedSuccess
  ///
  /// In pt, this message translates to:
  /// **'PDF exportado com sucesso!'**
  String get pdfExportedSuccess;

  /// exportErrorPrefix
  ///
  /// In pt, this message translates to:
  /// **'Erro ao exportar: {error}'**
  String exportErrorPrefix(String error);

  /// exportPdfErrorPrefix
  ///
  /// In pt, this message translates to:
  /// **'Erro ao exportar PDF: {error}'**
  String exportPdfErrorPrefix(String error);

  /// shareErrorPrefix
  ///
  /// In pt, this message translates to:
  /// **'Erro ao compartilhar: {error}'**
  String shareErrorPrefix(String error);

  /// importErrorPrefix
  ///
  /// In pt, this message translates to:
  /// **'Erro ao importar: {error}'**
  String importErrorPrefix(String error);

  /// qrCodesScreenTitle
  ///
  /// In pt, this message translates to:
  /// **'QR Codes dos Jogos'**
  String get qrCodesScreenTitle;

  /// gameNumberLabel
  ///
  /// In pt, this message translates to:
  /// **'Jogo {index}'**
  String gameNumberLabel(int index);

  /// viewFullscreen
  ///
  /// In pt, this message translates to:
  /// **'Ver em tela cheia'**
  String get viewFullscreen;

  /// noValidGamesInFile
  ///
  /// In pt, this message translates to:
  /// **'Nenhum jogo válido encontrado no arquivo'**
  String get noValidGamesInFile;

  /// confirmImport
  ///
  /// In pt, this message translates to:
  /// **'Confirmar Importação'**
  String get confirmImport;

  /// importHowMany
  ///
  /// In pt, this message translates to:
  /// **'Importar {count} jogos?'**
  String importHowMany(int count);

  /// genFiltersTooRestrictive
  ///
  /// In pt, this message translates to:
  /// **'Filtros muito restritivos: jogo gerado sem atender todos os critérios de balanceamento.'**
  String get genFiltersTooRestrictive;

  /// genCheaper
  ///
  /// In pt, this message translates to:
  /// **'Mais econômico'**
  String get genCheaper;

  /// genFixedTitle
  ///
  /// In pt, this message translates to:
  /// **'FIXOS · Sempre saem'**
  String get genFixedTitle;

  /// genFixedSubtitle
  ///
  /// In pt, this message translates to:
  /// **'Toque para incluir'**
  String get genFixedSubtitle;

  /// genExcludedTitle
  ///
  /// In pt, this message translates to:
  /// **'EXCLUÍDOS · Nunca saem'**
  String get genExcludedTitle;

  /// genExcludedSubtitleMax
  ///
  /// In pt, this message translates to:
  /// **'Máx {max}'**
  String genExcludedSubtitleMax(int max);

  /// genSpin
  ///
  /// In pt, this message translates to:
  /// **'Girar!'**
  String get genSpin;

  /// revealCalculating
  ///
  /// In pt, this message translates to:
  /// **'Calculando…'**
  String get revealCalculating;

  /// revealNumbersCount
  ///
  /// In pt, this message translates to:
  /// **'{count} números'**
  String revealNumbersCount(int count);

  /// revealQuality
  ///
  /// In pt, this message translates to:
  /// **'QUALIDADE {score}/100'**
  String revealQuality(int score);

  /// revealEvens
  ///
  /// In pt, this message translates to:
  /// **'Pares: {count}'**
  String revealEvens(int count);

  /// revealOdds
  ///
  /// In pt, this message translates to:
  /// **'Ímpares: {count}'**
  String revealOdds(int count);

  /// revealSum
  ///
  /// In pt, this message translates to:
  /// **'Soma: {sum}'**
  String revealSum(int sum);

  /// revealAgain
  ///
  /// In pt, this message translates to:
  /// **'De novo'**
  String get revealAgain;

  /// revealViewGames
  ///
  /// In pt, this message translates to:
  /// **'Ver jogos'**
  String get revealViewGames;

  /// intelligent
  ///
  /// In pt, this message translates to:
  /// **'Inteligente'**
  String get intelligent;

  /// gameDetailNotPrized
  ///
  /// In pt, this message translates to:
  /// **'Não premiado\ndesta vez'**
  String get gameDetailNotPrized;

  /// compare
  ///
  /// In pt, this message translates to:
  /// **'Comparar'**
  String get compare;

  /// delete
  ///
  /// In pt, this message translates to:
  /// **'Excluir'**
  String get delete;

  /// previousDraws
  ///
  /// In pt, this message translates to:
  /// **'Sorteios anteriores'**
  String get previousDraws;

  /// gamesUnchecked
  ///
  /// In pt, this message translates to:
  /// **'NÃO CONFERIDO'**
  String get gamesUnchecked;

  /// statsAnalysisEyebrow
  ///
  /// In pt, this message translates to:
  /// **'ANÁLISE'**
  String get statsAnalysisEyebrow;

  /// statsTabTitle
  ///
  /// In pt, this message translates to:
  /// **'Estatísticas'**
  String get statsTabTitle;

  /// statsAll25
  ///
  /// In pt, this message translates to:
  /// **'Todos os 25 números'**
  String get statsAll25;

  /// statsTop3
  ///
  /// In pt, this message translates to:
  /// **'Top 3 números'**
  String get statsTop3;

  /// statsHottest
  ///
  /// In pt, this message translates to:
  /// **'NÚMERO MAIS QUENTE'**
  String get statsHottest;

  /// No description provided for @deleteGameTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir jogo?'**
  String get deleteGameTitle;

  /// No description provided for @deleteGameMessage.
  ///
  /// In pt, this message translates to:
  /// **'Esta ação não pode ser desfeita após sair da tela.'**
  String get deleteGameMessage;

  /// No description provided for @deleteGameUndoLabel.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer'**
  String get deleteGameUndoLabel;

  /// No description provided for @deleteGameRemoved.
  ///
  /// In pt, this message translates to:
  /// **'Jogo removido'**
  String get deleteGameRemoved;

  /// No description provided for @shareGamesHeader.
  ///
  /// In pt, this message translates to:
  /// **'Meus Jogos da Lotofácil:'**
  String get shareGamesHeader;

  /// No description provided for @shareGameLinePrefix.
  ///
  /// In pt, this message translates to:
  /// **'Jogo:'**
  String get shareGameLinePrefix;

  /// genPartialBatch
  ///
  /// In pt, this message translates to:
  /// **'Só foi possível gerar {count} de {requested} jogos diferentes com estes filtros.'**
  String genPartialBatch(int count, int requested);

  /// genErrorTooSimilar
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível gerar um jogo diferente dos já salvos. Ajuste os filtros ou exclua jogos antigos.'**
  String get genErrorTooSimilar;

  /// genErrorFilters
  ///
  /// In pt, this message translates to:
  /// **'Os filtros escolhidos não permitem montar um jogo. Revise fixos, excluídos e faixas.'**
  String get genErrorFilters;

  /// genQuantityBelowFixed
  ///
  /// In pt, this message translates to:
  /// **'Você tem {count} números fixos. Remova alguns para jogar com {quantity}.'**
  String genQuantityBelowFixed(int count, int quantity);

  /// genFixedLimit
  ///
  /// In pt, this message translates to:
  /// **'Limite de fixos atingido: no máximo {max} para este jogo.'**
  String genFixedLimit(int max);

  /// genExcludedLimit
  ///
  /// In pt, this message translates to:
  /// **'Você pode excluir no máximo {max} números neste jogo.'**
  String genExcludedLimit(int max);

  /// revealSpinning
  ///
  /// In pt, this message translates to:
  /// **'· · · GIRANDO · · ·'**
  String get revealSpinning;

  /// revealYourGame
  ///
  /// In pt, this message translates to:
  /// **'SEU JOGO DA SORTE'**
  String get revealYourGame;

  /// revealGameOf
  ///
  /// In pt, this message translates to:
  /// **'JOGO {index} DE {total}'**
  String revealGameOf(int index, int total);

  /// importNothingNew
  ///
  /// In pt, this message translates to:
  /// **'Todos os jogos do arquivo já estão salvos.'**
  String get importNothingNew;

  /// importSkippedDuplicates
  ///
  /// In pt, this message translates to:
  /// **'{added} jogos importados · {skipped} já existiam.'**
  String importSkippedDuplicates(int added, int skipped);

  /// qrCodeHint
  ///
  /// In pt, this message translates to:
  /// **'Mostre ou compartilhe este QR code: ele contém os números do jogo.'**
  String get qrCodeHint;

  /// notificationsPermissionDenied
  ///
  /// In pt, this message translates to:
  /// **'Notificações bloqueadas. Permita nas configurações do Android para ativar.'**
  String get notificationsPermissionDenied;

  /// retry
  ///
  /// In pt, this message translates to:
  /// **'Tentar novamente'**
  String get retry;

  /// statsInfoTitle
  ///
  /// In pt, this message translates to:
  /// **'Como ler a análise'**
  String get statsInfoTitle;

  /// statsInfoBody
  ///
  /// In pt, this message translates to:
  /// **'Os números são calculados a partir dos últimos concursos escolhidos no seletor.\n\n• Quentes: dezenas que mais saíram no período.\n• Frios: dezenas que menos saíram.\n• Mapa de calor: frequência de cada dezena, do azul (menos) ao vermelho (mais).\n• Tendência: compara a frequência entre períodos.\n\nA estatística descreve o passado. Cada sorteio é independente e todas as combinações têm a mesma chance.'**
  String get statsInfoBody;

  /// genInfoTitle
  ///
  /// In pt, this message translates to:
  /// **'Como funciona o gerador'**
  String get genInfoTitle;

  /// genInfoBody
  ///
  /// In pt, this message translates to:
  /// **'• Quantidade: jogar com mais números (até 20) aumenta a chance e também o preço da aposta.\n• Estratégia: define como as dezenas são escolhidas (quentes, frias, equilíbrio, ML, cobertura ou genético).\n• Fixos entram sempre no jogo; excluídos nunca entram.\n• O equilíbrio inteligente (em Mais) mantém soma, pares/ímpares e repetições dentro do padrão dos sorteios reais.\n\nNenhuma estratégia aumenta a probabilidade real de acerto: elas apenas organizam suas escolhas.'**
  String get genInfoBody;

  /// gamesDeleteAll
  ///
  /// In pt, this message translates to:
  /// **'Excluir todos os jogos'**
  String get gamesDeleteAll;

  /// gamesDeleteAllTitle
  ///
  /// In pt, this message translates to:
  /// **'Excluir todos os jogos?'**
  String get gamesDeleteAllTitle;

  /// gamesDeleteAllMessage
  ///
  /// In pt, this message translates to:
  /// **'{count} jogos serão removidos. Esta ação não pode ser desfeita.'**
  String gamesDeleteAllMessage(int count);

  /// mlAvgHits
  ///
  /// In pt, this message translates to:
  /// **'Acertos médios'**
  String get mlAvgHits;

  /// mlVsChance
  ///
  /// In pt, this message translates to:
  /// **'vs. acaso (9/15)'**
  String get mlVsChance;

  /// statsLoading
  ///
  /// In pt, this message translates to:
  /// **'Carregando sorteios…'**
  String get statsLoading;

  /// statsNoData
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar os sorteios. Verifique sua conexão.'**
  String get statsNoData;

  /// gamesResultUnavailable
  ///
  /// In pt, this message translates to:
  /// **'Último resultado indisponível para conferir.'**
  String get gamesResultUnavailable;

  /// navHome
  ///
  /// In pt, this message translates to:
  /// **'INÍCIO'**
  String get navHome;

  /// navGames
  ///
  /// In pt, this message translates to:
  /// **'JOGOS'**
  String get navGames;

  /// navAnalysis
  ///
  /// In pt, this message translates to:
  /// **'ANÁLISE'**
  String get navAnalysis;

  /// navMore
  ///
  /// In pt, this message translates to:
  /// **'MAIS'**
  String get navMore;

  /// strategyMlLabel
  ///
  /// In pt, this message translates to:
  /// **'ML (IA)'**
  String get strategyMlLabel;

  /// strategyGeneticLabel
  ///
  /// In pt, this message translates to:
  /// **'Genético'**
  String get strategyGeneticLabel;

  /// strategyConservativeDesc
  ///
  /// In pt, this message translates to:
  /// **'Prioriza números mais sorteados (quentes)'**
  String get strategyConservativeDesc;

  /// strategyBalancedDesc
  ///
  /// In pt, this message translates to:
  /// **'Mistura números quentes e frios'**
  String get strategyBalancedDesc;

  /// strategyAggressiveDesc
  ///
  /// In pt, this message translates to:
  /// **'Foca em números menos sorteados (frios)'**
  String get strategyAggressiveDesc;

  /// strategyCoverageDesc
  ///
  /// In pt, this message translates to:
  /// **'Maximiza diversidade entre jogos'**
  String get strategyCoverageDesc;

  /// strategyMlDesc
  ///
  /// In pt, this message translates to:
  /// **'Usa Machine Learning para prever números'**
  String get strategyMlDesc;

  /// strategyGeneticDesc
  ///
  /// In pt, this message translates to:
  /// **'Evolui uma população de jogos para maximizar qualidade'**
  String get strategyGeneticDesc;

  /// homeLastResultEyebrow
  ///
  /// In pt, this message translates to:
  /// **'CONCURSO {number} · {date}'**
  String homeLastResultEyebrow(int number, String date);

  /// homeSeeMore
  ///
  /// In pt, this message translates to:
  /// **'Ver mais'**
  String get homeSeeMore;

  /// homeHotColdEyebrow
  ///
  /// In pt, this message translates to:
  /// **'ANÁLISE · ÚLTIMOS 25 SORTEIOS'**
  String get homeHotColdEyebrow;

  /// homeHotColdTitle
  ///
  /// In pt, this message translates to:
  /// **'Quentes & frios'**
  String get homeHotColdTitle;

  /// homeYourGamesEyebrow
  ///
  /// In pt, this message translates to:
  /// **'{count} JOGOS · DESLIZE'**
  String homeYourGamesEyebrow(int count);

  /// homeYourGamesTitle
  ///
  /// In pt, this message translates to:
  /// **'Seus jogos'**
  String get homeYourGamesTitle;

  /// homeSeeAll
  ///
  /// In pt, this message translates to:
  /// **'Ver todos'**
  String get homeSeeAll;

  /// homeStrategiesEyebrow
  ///
  /// In pt, this message translates to:
  /// **'ESTRATÉGIAS'**
  String get homeStrategiesEyebrow;

  /// homeStrategiesTitle
  ///
  /// In pt, this message translates to:
  /// **'Padrões'**
  String get homeStrategiesTitle;

  /// homeNextDrawEyebrow
  ///
  /// In pt, this message translates to:
  /// **'PRÓXIMO SORTEIO · {weekday} {date}'**
  String homeNextDrawEyebrow(String weekday, String date);

  /// homeContestTitle
  ///
  /// In pt, this message translates to:
  /// **'Concurso'**
  String get homeContestTitle;

  /// homeContestNumber
  ///
  /// In pt, this message translates to:
  /// **'nº {number}'**
  String homeContestNumber(int number);

  /// homeEstimate
  ///
  /// In pt, this message translates to:
  /// **'ESTIMATIVA'**
  String get homeEstimate;

  /// homeCountdownIn
  ///
  /// In pt, this message translates to:
  /// **'EM'**
  String get homeCountdownIn;

  /// homeStatGames
  ///
  /// In pt, this message translates to:
  /// **'JOGOS'**
  String get homeStatGames;

  /// homeStatHits
  ///
  /// In pt, this message translates to:
  /// **'ACERTOS'**
  String get homeStatHits;

  /// homeStatBest
  ///
  /// In pt, this message translates to:
  /// **'MELHOR'**
  String get homeStatBest;

  /// homeCtaEyebrow
  ///
  /// In pt, this message translates to:
  /// **'SLOT MACHINE'**
  String get homeCtaEyebrow;

  /// homeCtaLine1
  ///
  /// In pt, this message translates to:
  /// **'Gerar'**
  String get homeCtaLine1;

  /// homeCtaLine2
  ///
  /// In pt, this message translates to:
  /// **'jogo'**
  String get homeCtaLine2;

  /// home15Hits
  ///
  /// In pt, this message translates to:
  /// **'15 ACERTOS'**
  String get home15Hits;

  /// homePrize15
  ///
  /// In pt, this message translates to:
  /// **'PRÊMIO 15 PTS'**
  String get homePrize15;

  /// homeWinnersUnknown
  ///
  /// In pt, this message translates to:
  /// **'— ganhadores'**
  String get homeWinnersUnknown;

  /// homeAccumulated
  ///
  /// In pt, this message translates to:
  /// **'Acumulou'**
  String get homeAccumulated;

  /// homeWinners
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 ganhador} other{{count} ganhadores}}'**
  String homeWinners(int count);

  /// hotEyebrow
  ///
  /// In pt, this message translates to:
  /// **'QUENTES'**
  String get hotEyebrow;

  /// coldEyebrow
  ///
  /// In pt, this message translates to:
  /// **'FRIOS'**
  String get coldEyebrow;

  /// gameNumberEyebrow
  ///
  /// In pt, this message translates to:
  /// **'JOGO #{number}'**
  String gameNumberEyebrow(String number);

  /// pointsUpper
  ///
  /// In pt, this message translates to:
  /// **'{count} PTS'**
  String pointsUpper(int count);

  /// pointsLower
  ///
  /// In pt, this message translates to:
  /// **'{count} pts'**
  String pointsLower(int count);

  /// homeTileConservative
  ///
  /// In pt, this message translates to:
  /// **'Conservador'**
  String get homeTileConservative;

  /// homeTileMl
  ///
  /// In pt, this message translates to:
  /// **'ML Local'**
  String get homeTileMl;

  /// homeTileBalancedSub
  ///
  /// In pt, this message translates to:
  /// **'Equilibra ímpares/pares + soma'**
  String get homeTileBalancedSub;

  /// homeTileConservativeSub
  ///
  /// In pt, this message translates to:
  /// **'Números mais sorteados'**
  String get homeTileConservativeSub;

  /// homeTileMlSub
  ///
  /// In pt, this message translates to:
  /// **'Rede neural treinada'**
  String get homeTileMlSub;

  /// homeTileCoverageSub
  ///
  /// In pt, this message translates to:
  /// **'Diversidade máxima'**
  String get homeTileCoverageSub;

  /// gamesFilterAll
  ///
  /// In pt, this message translates to:
  /// **'Todos'**
  String get gamesFilterAll;

  /// gamesFilterUnchecked
  ///
  /// In pt, this message translates to:
  /// **'Não conferidos'**
  String get gamesFilterUnchecked;

  /// gamesFilterChecked
  ///
  /// In pt, this message translates to:
  /// **'Conferidos'**
  String get gamesFilterChecked;

  /// gamesTabTitle
  ///
  /// In pt, this message translates to:
  /// **'Meus jogos'**
  String get gamesTabTitle;

  /// gamesCheckedCount
  ///
  /// In pt, this message translates to:
  /// **'{count} jogos conferidos'**
  String gamesCheckedCount(int count);

  /// gamesCheckAll
  ///
  /// In pt, this message translates to:
  /// **'Conferir tudo'**
  String get gamesCheckAll;

  /// gamesCheck
  ///
  /// In pt, this message translates to:
  /// **'Conferir'**
  String get gamesCheck;

  /// gamesRowEyebrow
  ///
  /// In pt, this message translates to:
  /// **'JOGO #{number} · {strategy}'**
  String gamesRowEyebrow(String number, String strategy);

  /// gamesEstimatedPrize
  ///
  /// In pt, this message translates to:
  /// **'Prêmio estimado · {amount}'**
  String gamesEstimatedPrize(String amount);

  /// gamesEmptyTitle
  ///
  /// In pt, this message translates to:
  /// **'Sem jogos ainda'**
  String get gamesEmptyTitle;

  /// gamesEmptySubtitle
  ///
  /// In pt, this message translates to:
  /// **'Toque em Gerar para começar'**
  String get gamesEmptySubtitle;

  /// statsPeriodAll
  ///
  /// In pt, this message translates to:
  /// **'Tudo'**
  String get statsPeriodAll;

  /// statsPeriodCaption
  ///
  /// In pt, this message translates to:
  /// **'Últimos {count} concursos · até #{last}'**
  String statsPeriodCaption(int count, int last);

  /// statsNoDataLoaded
  ///
  /// In pt, this message translates to:
  /// **'Sem dados carregados'**
  String get statsNoDataLoaded;

  /// statsViewHeatmap
  ///
  /// In pt, this message translates to:
  /// **'Mapa de calor'**
  String get statsViewHeatmap;

  /// statsViewTrend
  ///
  /// In pt, this message translates to:
  /// **'Tendência'**
  String get statsViewTrend;

  /// statsViewFrequency
  ///
  /// In pt, this message translates to:
  /// **'Frequência'**
  String get statsViewFrequency;

  /// statsExtremesEyebrow
  ///
  /// In pt, this message translates to:
  /// **'EXTREMOS'**
  String get statsExtremesEyebrow;

  /// statsTop5
  ///
  /// In pt, this message translates to:
  /// **'Top 5'**
  String get statsTop5;

  /// statsTrendStable
  ///
  /// In pt, this message translates to:
  /// **'estável'**
  String get statsTrendStable;

  /// statsHeroPrefix
  ///
  /// In pt, this message translates to:
  /// **'Saiu '**
  String get statsHeroPrefix;

  /// statsHeroCount
  ///
  /// In pt, this message translates to:
  /// **'{count} de {total}'**
  String statsHeroCount(int count, String total);

  /// statsHeroSuffix
  ///
  /// In pt, this message translates to:
  /// **' vezes'**
  String get statsHeroSuffix;

  /// statsFrequencyEyebrow
  ///
  /// In pt, this message translates to:
  /// **'FREQUÊNCIA'**
  String get statsFrequencyEyebrow;

  /// statsEvolutionEyebrow
  ///
  /// In pt, this message translates to:
  /// **'EVOLUÇÃO'**
  String get statsEvolutionEyebrow;

  /// statsRankingEyebrow
  ///
  /// In pt, this message translates to:
  /// **'RANKING'**
  String get statsRankingEyebrow;

  /// genEyebrow
  ///
  /// In pt, this message translates to:
  /// **'GERADOR'**
  String get genEyebrow;

  /// genTitle
  ///
  /// In pt, this message translates to:
  /// **'Novo jogo'**
  String get genTitle;

  /// genHowManyNumbers
  ///
  /// In pt, this message translates to:
  /// **'QUANTOS NÚMEROS'**
  String get genHowManyNumbers;

  /// genPricier
  ///
  /// In pt, this message translates to:
  /// **'+ chance · + caro'**
  String get genPricier;

  /// genStrategyEyebrow
  ///
  /// In pt, this message translates to:
  /// **'ESTRATÉGIA'**
  String get genStrategyEyebrow;

  /// genSpinEyebrow
  ///
  /// In pt, this message translates to:
  /// **'{count} NÚMEROS · {strategy}'**
  String genSpinEyebrow(int count, String strategy);

  /// genFiltersEyebrow
  ///
  /// In pt, this message translates to:
  /// **'FILTROS'**
  String get genFiltersEyebrow;

  /// genFiltersSummary
  ///
  /// In pt, this message translates to:
  /// **'{fixed} fixos · {excluded} excluídos'**
  String genFiltersSummary(int fixed, int excluded);

  /// detailTicketEyebrow
  ///
  /// In pt, this message translates to:
  /// **'LOTOFÁCIL · TICKET'**
  String get detailTicketEyebrow;

  /// detailOdds
  ///
  /// In pt, this message translates to:
  /// **'ÍMPARES'**
  String get detailOdds;

  /// detailEvens
  ///
  /// In pt, this message translates to:
  /// **'PARES'**
  String get detailEvens;

  /// detailSum
  ///
  /// In pt, this message translates to:
  /// **'SOMA'**
  String get detailSum;

  /// detailContestEyebrow
  ///
  /// In pt, this message translates to:
  /// **'CONCURSO {number}'**
  String detailContestEyebrow(int number);

  /// detailPoints
  ///
  /// In pt, this message translates to:
  /// **'{count} pontos'**
  String detailPoints(int count);

  /// detailYouWon
  ///
  /// In pt, this message translates to:
  /// **'VOCÊ GANHOU'**
  String get detailYouWon;

  /// detailQualityEyebrow
  ///
  /// In pt, this message translates to:
  /// **'QUALIDADE DO JOGO'**
  String get detailQualityEyebrow;

  /// detailOddEvenDistribution
  ///
  /// In pt, this message translates to:
  /// **'Distribuição ímpares/pares'**
  String get detailOddEvenDistribution;

  /// detailSumInRange
  ///
  /// In pt, this message translates to:
  /// **'Soma na faixa ideal'**
  String get detailSumInRange;

  /// detailStatisticalAlignment
  ///
  /// In pt, this message translates to:
  /// **'Alinhamento estatístico'**
  String get detailStatisticalAlignment;

  /// detailPatternConformity
  ///
  /// In pt, this message translates to:
  /// **'Conformidade de padrões'**
  String get detailPatternConformity;

  /// detailBalancedAll
  ///
  /// In pt, this message translates to:
  /// **'Equilibrado em todos os critérios.'**
  String get detailBalancedAll;

  /// detailWeakest
  ///
  /// In pt, this message translates to:
  /// **'Ponto mais fraco: {criterion}.'**
  String detailWeakest(String criterion);

  /// qualityExcellent
  ///
  /// In pt, this message translates to:
  /// **'Excelente'**
  String get qualityExcellent;

  /// qualityVeryGood
  ///
  /// In pt, this message translates to:
  /// **'Muito Bom'**
  String get qualityVeryGood;

  /// qualityGood
  ///
  /// In pt, this message translates to:
  /// **'Bom'**
  String get qualityGood;

  /// qualityFair
  ///
  /// In pt, this message translates to:
  /// **'Regular'**
  String get qualityFair;

  /// qualityLow
  ///
  /// In pt, this message translates to:
  /// **'Baixo'**
  String get qualityLow;

  /// cmpHeaderEyebrow
  ///
  /// In pt, this message translates to:
  /// **'COMPARAÇÃO · JOGO #{number}'**
  String cmpHeaderEyebrow(String number);

  /// cmpYourNumbers
  ///
  /// In pt, this message translates to:
  /// **'SEUS NÚMEROS'**
  String get cmpYourNumbers;

  /// cmpNoDraws
  ///
  /// In pt, this message translates to:
  /// **'Nenhum sorteio carregado'**
  String get cmpNoDraws;

  /// cmpCheckConnection
  ///
  /// In pt, this message translates to:
  /// **'Verifique sua conexão e tente novamente.'**
  String get cmpCheckConnection;

  /// cmpDrawsEyebrow
  ///
  /// In pt, this message translates to:
  /// **'SORTEIOS'**
  String get cmpDrawsEyebrow;

  /// cmpSortMostPoints
  ///
  /// In pt, this message translates to:
  /// **'Mais pontos'**
  String get cmpSortMostPoints;

  /// cmpSortRecent
  ///
  /// In pt, this message translates to:
  /// **'Recentes'**
  String get cmpSortRecent;

  /// cmpHistoricalPerformance
  ///
  /// In pt, this message translates to:
  /// **'DESEMPENHO HISTÓRICO'**
  String get cmpHistoricalPerformance;

  /// cmpAverage
  ///
  /// In pt, this message translates to:
  /// **'MÉDIA'**
  String get cmpAverage;

  /// cmpWorst
  ///
  /// In pt, this message translates to:
  /// **'PIOR'**
  String get cmpWorst;

  /// cmpBestContest
  ///
  /// In pt, this message translates to:
  /// **'Melhor: concurso #{number} ({points} pontos)'**
  String cmpBestContest(int number, int points);

  /// cmpPrizeTiers
  ///
  /// In pt, this message translates to:
  /// **'FAIXAS PREMIADAS'**
  String get cmpPrizeTiers;

  /// cmpWinningContests
  ///
  /// In pt, this message translates to:
  /// **'CONCURSOS PREMIADOS'**
  String get cmpWinningContests;

  /// cmpCountOf
  ///
  /// In pt, this message translates to:
  /// **'{count} de {total}'**
  String cmpCountOf(int count, int total);

  /// cmpTotalPrize
  ///
  /// In pt, this message translates to:
  /// **'PRÊMIO TOTAL'**
  String get cmpTotalPrize;

  /// cmpPtsUnit
  ///
  /// In pt, this message translates to:
  /// **'pts'**
  String get cmpPtsUnit;

  /// cmpNoPrize
  ///
  /// In pt, this message translates to:
  /// **'Sem prêmio'**
  String get cmpNoPrize;

  /// splashTagline
  ///
  /// In pt, this message translates to:
  /// **'SUA SORTE, CALCULADA'**
  String get splashTagline;

  /// mlLoadError
  ///
  /// In pt, this message translates to:
  /// **'Erro ao carregar dados: {error}'**
  String mlLoadError(String error);

  /// mlBestWorstPrecision
  ///
  /// In pt, this message translates to:
  /// **'Melhor/Pior Precisão'**
  String get mlBestWorstPrecision;

  /// mlMoreEvaluations
  ///
  /// In pt, this message translates to:
  /// **'... e mais {count} avaliações'**
  String mlMoreEvaluations(int count);

  /// mlHitsOf15
  ///
  /// In pt, this message translates to:
  /// **'{count}/15 acertos'**
  String mlHitsOf15(int count);

  /// mlTop15Predicted
  ///
  /// In pt, this message translates to:
  /// **'Top 15 Previstos'**
  String get mlTop15Predicted;

  /// mlClearHistoryConfirm
  ///
  /// In pt, this message translates to:
  /// **'Tem certeza que deseja limpar todo o histórico de performance?'**
  String get mlClearHistoryConfirm;

  /// patternsTopN
  ///
  /// In pt, this message translates to:
  /// **'Top {count} Predições'**
  String patternsTopN(int count);

  /// patternsPredictedNumbers
  ///
  /// In pt, this message translates to:
  /// **'Números Previstos'**
  String get patternsPredictedNumbers;

  /// patternsReason
  ///
  /// In pt, this message translates to:
  /// **'Razão'**
  String get patternsReason;

  /// patternReasonSequence
  ///
  /// In pt, this message translates to:
  /// **'Sequência frequente ({count}x) com números em alta'**
  String patternReasonSequence(int count);

  /// patternReasonCluster
  ///
  /// In pt, this message translates to:
  /// **'Cluster frequente ({count}x) com números em alta'**
  String patternReasonCluster(int count);

  /// patternReasonPair
  ///
  /// In pt, this message translates to:
  /// **'Par frequente ({count}x) com números em alta'**
  String patternReasonPair(int count);

  /// corrLoadStatsHint
  ///
  /// In pt, this message translates to:
  /// **'Carregue estatísticas para ver\nanálises de correlação'**
  String get corrLoadStatsHint;

  /// corrAntiCorrelated
  ///
  /// In pt, this message translates to:
  /// **'Números Anti-Correlacionados'**
  String get corrAntiCorrelated;

  /// corrNoneForNumber
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma correlação significativa encontrada\npara o número {number}'**
  String corrNoneForNumber(int number);

  /// corrCorrelationValue
  ///
  /// In pt, this message translates to:
  /// **'Correlação: {value}%'**
  String corrCorrelationValue(String value);

  /// corrCoOccurrencesValue
  ///
  /// In pt, this message translates to:
  /// **'Co-ocorrências: {count}x'**
  String corrCoOccurrencesValue(int count);

  /// corrCorrelationLower
  ///
  /// In pt, this message translates to:
  /// **'correlação'**
  String get corrCorrelationLower;

  /// corrCoOccurrences
  ///
  /// In pt, this message translates to:
  /// **'Co-ocorrências'**
  String get corrCoOccurrences;

  /// scWinsPercent
  ///
  /// In pt, this message translates to:
  /// **'{rate}% vitórias'**
  String scWinsPercent(String rate);

  /// ptsValue
  ///
  /// In pt, this message translates to:
  /// **'{value} pts'**
  String ptsValue(String value);

  /// scWinningGamesCount
  ///
  /// In pt, this message translates to:
  /// **'{count} jogos premiados (11+ pontos)'**
  String scWinningGamesCount(int count);

  /// scCheckedGames
  ///
  /// In pt, this message translates to:
  /// **'Jogos Conferidos'**
  String get scCheckedGames;

  /// scWinningGames
  ///
  /// In pt, this message translates to:
  /// **'Jogos Premiados'**
  String get scWinningGames;

  /// scPointsDistEntry
  ///
  /// In pt, this message translates to:
  /// **'{points} pts: {count}x'**
  String scPointsDistEntry(int points, int count);

  /// exportAvailableCount
  ///
  /// In pt, this message translates to:
  /// **'{count} jogos disponíveis para exportação'**
  String exportAvailableCount(int count);

  /// exportShareText
  ///
  /// In pt, this message translates to:
  /// **'Meus jogos da Lotofácil'**
  String get exportShareText;

  /// qrShareText
  ///
  /// In pt, this message translates to:
  /// **'QR Code do meu jogo da Lotofácil'**
  String get qrShareText;

  /// qrShareError
  ///
  /// In pt, this message translates to:
  /// **'Erro ao compartilhar QR code: {error}'**
  String qrShareError(String error);

  /// qrDialogTitle
  ///
  /// In pt, this message translates to:
  /// **'QR Code do Jogo'**
  String get qrDialogTitle;

  /// qrGameWithNumbers
  ///
  /// In pt, this message translates to:
  /// **'Jogo com {count} números'**
  String qrGameWithNumbers(int count);

  /// gamesCountLabel
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 JOGO} other{{count} JOGOS}}'**
  String gamesCountLabel(int count);

  /// gamesSortDate
  ///
  /// In pt, this message translates to:
  /// **'Data'**
  String get gamesSortDate;

  /// gamesSortPoints
  ///
  /// In pt, this message translates to:
  /// **'Pontos'**
  String get gamesSortPoints;

  /// statsPatternsEyebrow
  ///
  /// In pt, this message translates to:
  /// **'PADRÕES OBSERVADOS'**
  String get statsPatternsEyebrow;

  /// statsDistributionTitle
  ///
  /// In pt, this message translates to:
  /// **'Distribuição'**
  String get statsDistributionTitle;

  /// statsOddEvenTitle
  ///
  /// In pt, this message translates to:
  /// **'Ímpares vs pares'**
  String get statsOddEvenTitle;

  /// statsOdds
  ///
  /// In pt, this message translates to:
  /// **'Ímpares'**
  String get statsOdds;

  /// statsEvens
  ///
  /// In pt, this message translates to:
  /// **'Pares'**
  String get statsEvens;

  /// statsPerDrawAverage
  ///
  /// In pt, this message translates to:
  /// **'Média por sorteio'**
  String get statsPerDrawAverage;

  /// statsSumTitle
  ///
  /// In pt, this message translates to:
  /// **'Soma dos 15 números'**
  String get statsSumTitle;

  /// statsMin
  ///
  /// In pt, this message translates to:
  /// **'Mínima'**
  String get statsMin;

  /// statsAverage
  ///
  /// In pt, this message translates to:
  /// **'Média'**
  String get statsAverage;

  /// statsMax
  ///
  /// In pt, this message translates to:
  /// **'Máxima'**
  String get statsMax;

  /// statsIdealRange
  ///
  /// In pt, this message translates to:
  /// **'Faixa ideal: {min}–{max}'**
  String statsIdealRange(int min, int max);

  /// statsDecadesTitle
  ///
  /// In pt, this message translates to:
  /// **'Décadas'**
  String get statsDecadesTitle;

  /// statsPerRangeAverage
  ///
  /// In pt, this message translates to:
  /// **'Média de números por faixa'**
  String get statsPerRangeAverage;

  /// detailQrCode
  ///
  /// In pt, this message translates to:
  /// **'QR Code'**
  String get detailQrCode;

  /// homeSeeEverything
  ///
  /// In pt, this message translates to:
  /// **'Ver tudo'**
  String get homeSeeEverything;

  /// moreSyncResults
  ///
  /// In pt, this message translates to:
  /// **'Sincronizar resultados'**
  String get moreSyncResults;

  /// moreSyncDone
  ///
  /// In pt, this message translates to:
  /// **'Resultados atualizados até o concurso {contest}.'**
  String moreSyncDone(int contest);

  /// moreDeleteAll
  ///
  /// In pt, this message translates to:
  /// **'Apagar tudo'**
  String get moreDeleteAll;

  /// moreScanTicket
  ///
  /// In pt, this message translates to:
  /// **'Ler recibo da lotérica'**
  String get moreScanTicket;

  /// ticketEyebrow
  ///
  /// In pt, this message translates to:
  /// **'LOTÉRICA'**
  String get ticketEyebrow;

  /// ticketTitle
  ///
  /// In pt, this message translates to:
  /// **'Ler recibo'**
  String get ticketTitle;

  /// ticketIntroTitle
  ///
  /// In pt, this message translates to:
  /// **'Importe seu jogo da lotérica'**
  String get ticketIntroTitle;

  /// ticketIntroBody
  ///
  /// In pt, this message translates to:
  /// **'Fotografe o recibo inteiro, com boa luz e sem dobras. O app lê o QR code e as dezenas impressas no próprio aparelho — nada é enviado para a internet. Depois é só conferir e salvar.'**
  String get ticketIntroBody;

  /// ticketTakePhoto
  ///
  /// In pt, this message translates to:
  /// **'Fotografar recibo'**
  String get ticketTakePhoto;

  /// ticketFromGallery
  ///
  /// In pt, this message translates to:
  /// **'Escolher da galeria'**
  String get ticketFromGallery;

  /// ticketReading
  ///
  /// In pt, this message translates to:
  /// **'Lendo recibo…'**
  String get ticketReading;

  /// ticketNotLotofacil
  ///
  /// In pt, this message translates to:
  /// **'Este recibo não é da Lotofácil.'**
  String get ticketNotLotofacil;

  /// ticketReadAnother
  ///
  /// In pt, this message translates to:
  /// **'Ler outro recibo'**
  String get ticketReadAnother;

  /// ticketNoQr
  ///
  /// In pt, this message translates to:
  /// **'QR CODE NÃO LIDO · CONCURSO NÃO IDENTIFICADO'**
  String get ticketNoQr;

  /// ticketContest
  ///
  /// In pt, this message translates to:
  /// **'CONCURSO {contest}'**
  String ticketContest(int contest);

  /// ticketContestRange
  ///
  /// In pt, this message translates to:
  /// **'CONCURSOS {first}–{last}'**
  String ticketContestRange(int first, int last);

  /// ticketReviewHint
  ///
  /// In pt, this message translates to:
  /// **'Confira as dezenas com o recibo antes de salvar. Toque em um número para corrigir.'**
  String get ticketReviewHint;

  /// ticketNoNumbers
  ///
  /// In pt, this message translates to:
  /// **'Não consegui ler as dezenas. Marque-as na grade abaixo ou tente outra foto.'**
  String get ticketNoNumbers;

  /// ticketGameLabel
  ///
  /// In pt, this message translates to:
  /// **'JOGO {label}'**
  String ticketGameLabel(String label);

  /// ticketAddGame
  ///
  /// In pt, this message translates to:
  /// **'Adicionar jogo'**
  String get ticketAddGame;

  /// ticketInvalidCount
  ///
  /// In pt, this message translates to:
  /// **'Cada jogo precisa ter de 15 a 20 números.'**
  String get ticketInvalidCount;

  /// ticketSave
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Salvar jogo} other{Salvar {count} jogos}}'**
  String ticketSave(int count);

  /// ticketSaved
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 jogo importado} other{{count} jogos importados}}'**
  String ticketSaved(int count);

  /// ticketSavedChecked
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 jogo importado} other{{count} jogos importados}} e conferido(s) no concurso {contest}'**
  String ticketSavedChecked(int count, int contest);

  /// ticketNothingNew
  ///
  /// In pt, this message translates to:
  /// **'Esses jogos já estão salvos.'**
  String get ticketNothingNew;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
