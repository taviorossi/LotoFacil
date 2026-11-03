// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Lotofácil Pro';

  @override
  String get home => 'Início';

  @override
  String get games => 'Jogos';

  @override
  String get statistics => 'Estatísticas';

  @override
  String get more => 'Mais';

  @override
  String get generateGame => 'GERAR JOGO';

  @override
  String get generateMultiple => 'MÚLTIPLOS';

  @override
  String get generateMultipleGames => 'Gerar Múltiplos Jogos';

  @override
  String gamesGenerated(int count) {
    return '$count jogos gerados com sucesso!';
  }

  @override
  String get gameGenerated => 'Jogo gerado com sucesso!';

  @override
  String get quantity => 'Quantidade';

  @override
  String get numbers => 'números';

  @override
  String get filters => 'Filtros Avançados';

  @override
  String get fixedNumbers => 'Números Fixos (Teimosinha)';

  @override
  String get fixedNumbersDescription =>
      'Estes números SEMPRE aparecerão nos jogos.';

  @override
  String get excludedNumbers => 'Números Excluídos';

  @override
  String get excludedNumbersDescription =>
      'Estes números NUNCA aparecerão nos jogos.';

  @override
  String get clearFilters => 'Limpar Filtros';

  @override
  String get confirm => 'Confirmar';

  @override
  String adjustFilters(int needed) {
    return 'Ajuste os filtros para ter pelo menos $needed números disponíveis';
  }

  @override
  String get strategy => 'Estratégia';

  @override
  String get conservative => 'Conservadora';

  @override
  String get balanced => 'Balanceada';

  @override
  String get aggressive => 'Agressiva';

  @override
  String get coverage => 'Cobertura';

  @override
  String generatedGames(int count) {
    return 'Jogos Gerados ($count)';
  }

  @override
  String get noGames => 'Nenhum jogo gerado ainda';

  @override
  String get checkGames => 'Conferir jogos';

  @override
  String get clearChecks => 'Limpar conferência';

  @override
  String checkWithContest(int number) {
    return 'Jogos conferidos com concurso $number';
  }

  @override
  String get updateStatistics =>
      'Atualize as estatísticas para obter o último resultado';

  @override
  String get selectContest => 'Selecionar Concurso';

  @override
  String contest(int number) {
    return 'Concurso $number';
  }

  @override
  String get noContestsAvailable => 'Nenhum concurso disponível';

  @override
  String get couldNotLoadContests => 'Não foi possível carregar os concursos';

  @override
  String get detailedStatistics => 'Estatísticas detalhadas';

  @override
  String get understood => 'Entendi';

  @override
  String get exportImport => 'Exportar/Importar';

  @override
  String get export => 'Exportar';

  @override
  String get import => 'Importar';

  @override
  String get exportSuccess => 'Jogos exportados com sucesso!';

  @override
  String get importSuccess => 'Jogos importados com sucesso!';

  @override
  String get exportError => 'Erro ao exportar jogos';

  @override
  String get importError => 'Erro ao importar jogos';

  @override
  String get settings => 'Configurações';

  @override
  String get appearance => 'Aparência';

  @override
  String get lightMode => 'Modo Claro';

  @override
  String get darkMode => 'Modo Escuro';

  @override
  String get systemMode => 'Seguir Sistema';

  @override
  String get language => 'Idioma';

  @override
  String get portuguese => 'Português';

  @override
  String get english => 'Inglês';

  @override
  String get spanish => 'Espanhol';

  @override
  String get wheelGenerator => 'Gerar Sistema de Rodízio';

  @override
  String get abbreviatedWheel => 'Rodízio Abreviado';

  @override
  String get fullWheel => 'Rodízio Completo';

  @override
  String get maxGames => 'Máximo de Jogos';

  @override
  String get selectNumbers => 'Selecione os números para o rodízio';

  @override
  String get attention => 'Atenção!';

  @override
  String fullWheelWillGenerate(int count) {
    return 'Rodízio completo gerará $count jogos.';
  }

  @override
  String get considerAbbreviated =>
      'Isso pode ser muito! Considere usar rodízio abreviado.';

  @override
  String wheelGeneratedSuccess(String type) {
    return 'Rodízio $type gerado com sucesso!';
  }

  @override
  String get abbreviated => 'abreviado';

  @override
  String get full => 'completo';

  @override
  String get aboutPatterns => 'Sobre os Padrões';

  @override
  String get patternsDescription =>
      'Esta análise identifica padrões frequentes nos resultados históricos da Lotofácil, como sequências, clusters e pares de números que aparecem juntos com frequência. Use essas informações para criar jogos mais estratégicos.';

  @override
  String get close => 'Fechar';

  @override
  String get information => 'Informações';

  @override
  String get error => 'Erro';

  @override
  String get tryAgain => 'Tentar Novamente';

  @override
  String get noConnection => 'Sem conexão com a internet';

  @override
  String get connectionTimeout => 'Tempo de conexão esgotado';

  @override
  String get errorLoadingData => 'Erro ao buscar dados';

  @override
  String get anErrorOccurred => 'Ocorreu um erro';

  @override
  String get duplicateGame => 'Jogo duplicado. Tente novamente.';

  @override
  String get similarGame => 'Jogo muito similar. Tente novamente.';

  @override
  String get insufficientNumbers => 'Não há números suficientes disponíveis';

  @override
  String get selectMoreNumbers => 'Selecione mais números';

  @override
  String get quantityBetween => 'Quantidade deve estar entre 15 e 20';

  @override
  String get fullWheelTooMany =>
      'Rodízio completo geraria muitos jogos. Use rodízio abreviado ou selecione menos números.';

  @override
  String get fixedExcludedSame =>
      'Números fixos e excluídos não podem ser os mesmos';

  @override
  String get fixedExceedsQuantity =>
      'Quantidade de números fixos excede o tamanho do jogo';

  @override
  String get noNumbersAvailable => 'Nenhum número disponível para seleção';

  @override
  String get errorImportingJSON => 'Erro ao importar arquivo JSON';

  @override
  String get errorImportingCSV => 'Erro ao importar arquivo CSV';

  @override
  String get needHistoricalResults =>
      'É necessário ter resultados históricos para simulação';

  @override
  String get availableNumbers => 'Números Disponíveis';

  @override
  String get insufficientNumbersWarning => 'Atenção: Números Insuficientes';

  @override
  String get available => 'Disponíveis';

  @override
  String get needed => 'Necessários';

  @override
  String attentionFilters(int available, int needed) {
    return 'Atenção: Com estes filtros, apenas $available números estarão disponíveis, mas você precisa de $needed. Ative outros filtros ou reduza a quantidade do jogo.';
  }

  @override
  String get quantityOfNumbers => 'Quantidade de Números';

  @override
  String get generationStrategy => 'Estratégia de Geração';

  @override
  String get chooseStrategy => 'Escolha como os números serão selecionados';

  @override
  String get recentGames => 'Jogos Recentes';

  @override
  String get totalGames => 'Total de Jogos';

  @override
  String get wins => 'Vitórias';

  @override
  String get bestScore => 'Melhor Pontuação';

  @override
  String get myGames => 'Meus Jogos';

  @override
  String get emptyStateNoGamesSubtitle =>
      'Use os botões acima para gerar seus jogos';

  @override
  String get emptyStateNoSearchResults => 'Nenhum jogo encontrado';

  @override
  String get emptyStateNoSearchResultsSubtitle =>
      'Tente ajustar os filtros ou busca';

  @override
  String get emptyStateClearFilters => 'Limpar Filtros';

  @override
  String get emptyStateNoData => 'Nenhum dado disponível';

  @override
  String get emptyStateNoDataSubtitle =>
      'Atualize para carregar os dados mais recentes';

  @override
  String get notifications => 'Notificações';

  @override
  String get notificationsDescription => 'Ativar todas as notificações';

  @override
  String get contestReminders => 'Lembretes de Sorteios';

  @override
  String get contestRemindersDescription => 'Notificar antes dos sorteios';

  @override
  String get reminderTime => 'Horário do Lembrete';

  @override
  String get newResults => 'Novos Resultados';

  @override
  String get newResultsDescription =>
      'Notificar quando houver novos resultados';

  @override
  String get prizeNotifications => 'Jogos Premiados';

  @override
  String get prizeNotificationsDescription =>
      'Notificar quando seus jogos ganharem';

  @override
  String get contestReminderTitle => 'Lembrete de Sorteio';

  @override
  String get contestReminderBody =>
      'Hoje tem sorteio da Lotofácil! Não esqueça de apostar.';

  @override
  String newResultTitle(int number) {
    return 'Novo Resultado - Concurso $number';
  }

  @override
  String get newResultBody => 'Confira os números sorteados';

  @override
  String get prizeTitle => 'Parabéns! Você ganhou!';

  @override
  String prizeBodySingle(int matches, int contest) {
    return 'Um de seus jogos teve $matches acertos no concurso $contest!';
  }

  @override
  String prizeBodyMultiple(int count, int contest, int best) {
    return '$count de seus jogos tiveram acertos no concurso $contest! Melhor: $best acertos.';
  }

  @override
  String get theme => 'Tema';

  @override
  String get selectTheme => 'Selecionar Tema';

  @override
  String get hapticFeedback => 'Feedback Háptico';

  @override
  String get hapticFeedbackDescription => 'Vibração ao tocar elementos';

  @override
  String get about => 'Sobre';

  @override
  String get appDescription => 'Gerador de jogos baseado em estatísticas';

  @override
  String get version => 'Versão';

  @override
  String get loading => 'Carregando...';

  @override
  String get actions => 'Ações';

  @override
  String get settingsAndPreferences => 'Ajustes e preferências';

  @override
  String get shareAndImportGames => 'Compartilhar e importar jogos';

  @override
  String get chooseContestToCheck => 'Escolher concurso para conferir jogos';

  @override
  String get strategyComparison => 'Comparação de Estratégias';

  @override
  String get strategyComparisonDescription =>
      'Análise de performance por estratégia';

  @override
  String get correlationAnalysisDescription => 'Correlações entre números';

  @override
  String get patternPredictions => 'Predições de Padrões';

  @override
  String get patternPredictionsDescription =>
      'Padrões previstos para próximos sorteios';

  @override
  String get hot => 'Quentes';

  @override
  String get cold => 'Frios';

  @override
  String get numberThermometer => 'Termômetro de Números';

  @override
  String get intelligenceXRay => 'Raio-X da Inteligência';

  @override
  String get trainingModel => 'TREINANDO MODELO...';

  @override
  String get modelUpdated => 'MODELO ATUALIZADO';

  @override
  String get contestLabel => 'Concurso:';

  @override
  String get confidence => 'CONFIANÇA';

  @override
  String get numberLabel => 'Número';

  @override
  String get probability => 'Prob:';

  @override
  String get processing => 'PROCESSANDO...';

  @override
  String get replayLearning => 'REPRODUZIR APRENDIZADO';

  @override
  String get sortBy => 'Ordenar por:';

  @override
  String get date => 'Data';

  @override
  String get points => 'Pontos';

  @override
  String get numbersLabel => 'Números';

  @override
  String get showCoverageAnalysis => 'Mostrar análise de cobertura';

  @override
  String get searchByNumbers => 'Buscar por números...';

  @override
  String get share => 'Compartilhar';

  @override
  String get clear => 'Limpar';

  @override
  String get lastResult => 'Último resultado';

  @override
  String get selectContestLabel => 'Selecionar concurso';

  @override
  String get gamesLabel => 'jogo';

  @override
  String get gamesLabelPlural => 'jogos';

  @override
  String get csvHeader => 'Jogo,Números,Data de Criação,Pontos,Concurso';

  @override
  String get pdfTitle => 'Meus Jogos da Lotofácil';

  @override
  String get pdfTotalGames => 'Total de jogos:';

  @override
  String get pdfGeneratedBy => 'Gerado pelo LotoGenius';

  @override
  String get pdfNumbers => 'Números';

  @override
  String get pdfContest => 'Concurso';

  @override
  String get appSubtitle => 'Gerador Inteligente de Jogos';

  @override
  String get loadingLocalData => 'Carregando dados locais...';

  @override
  String get loadingStatistics => 'Carregando estatísticas...';

  @override
  String get finalizing => 'Finalizando...';

  @override
  String get loadingError => 'Erro ao carregar. Continuando...';

  @override
  String get toggleTheme => 'Alternar tema';

  @override
  String get updateStatisticsAPI => 'Atualizar estatísticas da API';

  @override
  String filtersAdvancedFormat(int fixed, int excluded) {
    return 'Filtros Avançados ($fixed Fixos, $excluded Excluídos)';
  }

  @override
  String gameCount(int count) {
    return '$count jogos';
  }

  @override
  String get shareGamesTitle => 'Meus Jogos da Lotofácil:\n\n';

  @override
  String get moreHello => 'Olá!';

  @override
  String get moreStartFirstGame => 'COMECE GERANDO SEU PRIMEIRO JOGO';

  @override
  String moreStatsLine(int games, int wins) {
    return '$games JOGOS · $wins VITÓRIAS';
  }

  @override
  String get morePillWins => 'Vitórias';

  @override
  String get morePillGames => 'Jogos';

  @override
  String get morePillBest => 'Melhor';

  @override
  String get morePreferences => 'Preferências';

  @override
  String get moreVibration => 'Vibração';

  @override
  String get moreGameSection => 'Jogo';

  @override
  String get moreDefaultStrategy => 'Estratégia padrão';

  @override
  String get moreDefaultFilters => 'Filtros padrão';

  @override
  String moreActiveCount(int count) {
    return '$count ativos';
  }

  @override
  String get moreSmartBalance => 'Equilíbrio automático';

  @override
  String get moreAnalysisSection => 'Análises';

  @override
  String get moreDataSection => 'Dados';

  @override
  String get moreExportImport => 'Exportar / Importar jogos';

  @override
  String get moreSelectContest => 'Selecionar concurso';

  @override
  String get moreAboutApp => 'Sobre o app';

  @override
  String get moreRateApp => 'Avalie o app';

  @override
  String get aboutVersion => 'Versão';

  @override
  String get aboutDisclaimerTitle => 'Aviso legal';

  @override
  String get aboutDisclaimerBody =>
      'O LotoGenius é um aplicativo independente, sem qualquer vínculo com a Caixa Econômica Federal ou com a Lotofácil. Os jogos gerados têm caráter exclusivamente recreativo e estatístico — não há garantia de prêmios. Jogue com responsabilidade.';

  @override
  String get aboutPrivacyPolicy => 'Política de Privacidade';

  @override
  String get aboutOpenSourceLicenses => 'Licenças de software';

  @override
  String get shareAppMessage =>
      'Confira o LotoGenius — gerador inteligente de jogos da Lotofácil!';

  @override
  String get general => 'Geral';

  @override
  String get strategyEyebrow => 'ESTRATÉGIA PADRÃO';

  @override
  String get filtersEyebrow => 'FILTROS PADRÃO';

  @override
  String get languageEyebrow => 'IDIOMA';

  @override
  String moreFiltersSummary(int fixed, int excluded) {
    return 'Fixos: $fixed · Excluídos: $excluded';
  }

  @override
  String get moreConfigureIndividualNumbers =>
      'Configure números individuais na tela Gerar.';

  @override
  String get filterExcludeLow => 'Excluir números baixos (1–12)';

  @override
  String get filterExcludeHigh => 'Excluir números altos (13–25)';

  @override
  String get filterExcludeDecade1 => 'Excluir 1ª dezena (1–9)';

  @override
  String get filterExcludeDecade2 => 'Excluir 2ª dezena (10–19)';

  @override
  String get filterExcludeDecade3 => 'Excluir 3ª dezena (20–25)';

  @override
  String filterMaxGap(int gap) {
    return 'Distância máxima: $gap';
  }

  @override
  String get clearAllFilters => 'Limpar todos os filtros';

  @override
  String get exportImportTitle => 'Exportar/Importar Jogos';

  @override
  String get strategyComparisonTitle => 'Comparação de Estratégias';

  @override
  String get cancel => 'Cancelar';

  @override
  String get noDataAvailable => 'Nenhum dado disponível';

  @override
  String get strategyNoData => 'Nenhum dado disponível';

  @override
  String get strategyNoDataSubtitle =>
      'Gere jogos com diferentes estratégias\npara ver comparações';

  @override
  String get strategyRanking => 'Ranking de Estratégias';

  @override
  String get strategyTotalGames => 'Total de Jogos';

  @override
  String get strategyChecked => 'Conferidos';

  @override
  String get strategyWinRate => 'Taxa de Vitórias';

  @override
  String get strategyAvgPoints => 'Média de Pontos';

  @override
  String get strategyPointDistribution => 'Distribuição de Pontos';

  @override
  String get exportGames => 'Exportar Jogos';

  @override
  String get exportNoGames => 'Nenhum jogo para exportar';

  @override
  String get exportAsJson => 'Exportar como JSON';

  @override
  String get exportAsCsv => 'Exportar como CSV';

  @override
  String get exportAsPdf => 'Exportar como PDF';

  @override
  String get shareAsText => 'Compartilhar como Texto';

  @override
  String get qrCodes => 'QR Codes';

  @override
  String get qrCodesDescription =>
      'Visualize ou compartilhe QR codes dos seus jogos';

  @override
  String get viewQrCodes => 'Ver QR Codes';

  @override
  String get importGames => 'Importar Jogos';

  @override
  String get importDescription => 'Importe jogos de um arquivo JSON ou CSV';

  @override
  String get selectFile => 'Selecionar Arquivo';

  @override
  String get csvExportedSuccess => 'Jogos exportados como CSV!';

  @override
  String get pdfExportedSuccess => 'PDF exportado com sucesso!';

  @override
  String exportErrorPrefix(String error) {
    return 'Erro ao exportar: $error';
  }

  @override
  String exportPdfErrorPrefix(String error) {
    return 'Erro ao exportar PDF: $error';
  }

  @override
  String shareErrorPrefix(String error) {
    return 'Erro ao compartilhar: $error';
  }

  @override
  String importErrorPrefix(String error) {
    return 'Erro ao importar: $error';
  }

  @override
  String get qrCodesScreenTitle => 'QR Codes dos Jogos';

  @override
  String gameNumberLabel(int index) {
    return 'Jogo $index';
  }

  @override
  String get viewFullscreen => 'Ver em tela cheia';

  @override
  String get noValidGamesInFile => 'Nenhum jogo válido encontrado no arquivo';

  @override
  String get confirmImport => 'Confirmar Importação';

  @override
  String importHowMany(int count) {
    return 'Importar $count jogos?';
  }

  @override
  String get genFiltersTooRestrictive =>
      'Filtros muito restritivos: jogo gerado sem atender todos os critérios de balanceamento.';

  @override
  String get genFixedTitle => 'FIXOS · Sempre saem';

  @override
  String get genFixedSubtitle => 'Toque para incluir';

  @override
  String get genExcludedTitle => 'EXCLUÍDOS · Nunca saem';

  @override
  String genExcludedSubtitleMax(int max) {
    return 'Máx $max';
  }

  @override
  String get genSpin => 'Girar!';

  @override
  String get revealCalculating => 'Calculando…';

  @override
  String revealNumbersCount(int count) {
    return '$count números';
  }

  @override
  String revealQuality(int score) {
    return 'EQUILÍBRIO $score/100';
  }

  @override
  String revealEvens(int count) {
    return 'Pares: $count';
  }

  @override
  String revealOdds(int count) {
    return 'Ímpares: $count';
  }

  @override
  String revealSum(int sum) {
    return 'Soma: $sum';
  }

  @override
  String get revealAgain => 'De novo';

  @override
  String get revealViewGames => 'Ver jogos';

  @override
  String get intelligent => 'Inteligente';

  @override
  String get gameDetailNotPrized => 'Não premiado\ndesta vez';

  @override
  String get compare => 'Comparar';

  @override
  String get delete => 'Excluir';

  @override
  String get previousDraws => 'Sorteios anteriores';

  @override
  String get gamesUnchecked => 'NÃO CONFERIDO';

  @override
  String get statsAnalysisEyebrow => 'ANÁLISE';

  @override
  String get statsTabTitle => 'Estatísticas';

  @override
  String get statsAll25 => 'Todos os 25 números';

  @override
  String get statsTop3 => 'Top 3 números';

  @override
  String get statsHottest => 'NÚMERO MAIS QUENTE';

  @override
  String get deleteGameTitle => 'Excluir jogo?';

  @override
  String get deleteGameMessage =>
      'Esta ação não pode ser desfeita após sair da tela.';

  @override
  String get deleteGameUndoLabel => 'Desfazer';

  @override
  String get deleteGameRemoved => 'Jogo removido';

  @override
  String get shareGamesHeader => 'Meus Jogos da Lotofácil:';

  @override
  String get shareGameLinePrefix => 'Jogo:';

  @override
  String genPartialBatch(int count, int requested) {
    return 'Só foi possível gerar $count de $requested jogos diferentes com estes filtros.';
  }

  @override
  String get genErrorTooSimilar =>
      'Não foi possível gerar um jogo diferente dos já salvos. Ajuste os filtros ou exclua jogos antigos.';

  @override
  String get genErrorFilters =>
      'Os filtros escolhidos não permitem montar um jogo. Revise fixos, excluídos e faixas.';

  @override
  String genQuantityBelowFixed(int count, int quantity) {
    return 'Você tem $count números fixos. Remova alguns para jogar com $quantity.';
  }

  @override
  String genFixedLimit(int max) {
    return 'Limite de fixos atingido: no máximo $max para este jogo.';
  }

  @override
  String genExcludedLimit(int max) {
    return 'Você pode excluir no máximo $max números neste jogo.';
  }

  @override
  String get revealSpinning => '· · · GIRANDO · · ·';

  @override
  String get revealYourGame => 'SEU JOGO DA SORTE';

  @override
  String revealGameOf(int index, int total) {
    return 'JOGO $index DE $total';
  }

  @override
  String get importNothingNew => 'Todos os jogos do arquivo já estão salvos.';

  @override
  String importSkippedDuplicates(int added, int skipped) {
    return '$added jogos importados · $skipped já existiam.';
  }

  @override
  String get qrCodeHint =>
      'Mostre ou compartilhe este QR code: ele contém os números do jogo.';

  @override
  String get notificationsPermissionDenied =>
      'Notificações bloqueadas. Permita nas configurações do Android para ativar.';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get statsInfoTitle => 'Como ler a análise';

  @override
  String get statsInfoBody =>
      'Os números são calculados a partir dos últimos concursos escolhidos no seletor.\n\n• Quentes: dezenas que mais saíram no período.\n• Frios: dezenas que menos saíram.\n• Mapa de calor: frequência de cada dezena, do azul (menos) ao vermelho (mais).\n• Tendência: compara a frequência entre períodos.\n\nA estatística descreve o passado. Cada sorteio é independente e todas as combinações têm a mesma chance.';

  @override
  String get genInfoTitle => 'Como funciona o gerador';

  @override
  String get genInfoBody =>
      '• Quantidade: jogar com mais números (até 20) aumenta a chance e também o preço da aposta.\n• Estratégia: define como as dezenas são escolhidas — Inteligente (mistura), Conservadora (mais sorteadas), Agressiva (menos sorteadas) ou Cobertura (diversifica entre seus jogos).\n• Fixos entram sempre no jogo; excluídos nunca entram.\n• O equilíbrio inteligente (em Mais) mantém soma, pares/ímpares e repetições dentro do padrão dos sorteios reais.\n\nNenhuma estratégia aumenta a probabilidade real de acerto: cada sorteio é independente. Elas apenas organizam suas escolhas.';

  @override
  String get gamesDeleteAll => 'Excluir todos os jogos';

  @override
  String get gamesDeleteAllTitle => 'Excluir todos os jogos?';

  @override
  String gamesDeleteAllMessage(int count) {
    return '$count jogos serão removidos. Esta ação não pode ser desfeita.';
  }

  @override
  String get statsLoading => 'Carregando sorteios…';

  @override
  String get statsNoData =>
      'Não foi possível carregar os sorteios. Verifique sua conexão.';

  @override
  String get gamesResultUnavailable =>
      'Último resultado indisponível para conferir.';

  @override
  String get navHome => 'INÍCIO';

  @override
  String get navGames => 'JOGOS';

  @override
  String get navAnalysis => 'ANÁLISE';

  @override
  String get navMore => 'MAIS';

  @override
  String get strategyConservativeDesc =>
      'Prioriza números mais sorteados (quentes)';

  @override
  String get strategyBalancedDesc => 'Mistura números quentes e frios';

  @override
  String get strategyAggressiveDesc =>
      'Foca em números menos sorteados (frios)';

  @override
  String get strategyCoverageDesc => 'Maximiza diversidade entre jogos';

  @override
  String homeLastResultEyebrow(int number, String date) {
    return 'CONCURSO $number · $date';
  }

  @override
  String get homeSeeMore => 'Ver mais';

  @override
  String get homeHotColdEyebrow => 'ANÁLISE · ÚLTIMOS 25 SORTEIOS';

  @override
  String get homeHotColdTitle => 'Quentes & frios';

  @override
  String homeYourGamesEyebrow(int count) {
    return '$count JOGOS · DESLIZE';
  }

  @override
  String get homeYourGamesTitle => 'Seus jogos';

  @override
  String get homeSeeAll => 'Ver todos';

  @override
  String get homeStrategiesEyebrow => 'ESTRATÉGIAS';

  @override
  String get homeStrategiesTitle => 'Padrões';

  @override
  String homeNextDrawEyebrow(String weekday, String date) {
    return 'PRÓXIMO SORTEIO · $weekday $date';
  }

  @override
  String get homeContestTitle => 'Concurso';

  @override
  String homeContestNumber(int number) {
    return 'nº $number';
  }

  @override
  String get homeEstimate => 'ESTIMATIVA';

  @override
  String get homeCountdownIn => 'EM';

  @override
  String get homeStatGames => 'JOGOS';

  @override
  String get homeStatHits => 'ACERTOS';

  @override
  String get homeStatBest => 'MELHOR';

  @override
  String get homeCtaEyebrow => 'SLOT MACHINE';

  @override
  String get homeCtaLine1 => 'Gerar';

  @override
  String get homeCtaLine2 => 'jogo';

  @override
  String get home15Hits => '15 ACERTOS';

  @override
  String get homePrize15 => 'PRÊMIO 15 PTS';

  @override
  String get homeWinnersUnknown => '— ganhadores';

  @override
  String get homeAccumulated => 'Acumulou';

  @override
  String homeWinners(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ganhadores',
      one: '1 ganhador',
    );
    return '$_temp0';
  }

  @override
  String get hotEyebrow => 'QUENTES';

  @override
  String get coldEyebrow => 'FRIOS';

  @override
  String gameNumberEyebrow(String number) {
    return 'JOGO #$number';
  }

  @override
  String pointsUpper(int count) {
    return '$count PTS';
  }

  @override
  String pointsLower(int count) {
    return '$count pts';
  }

  @override
  String get homeTileBalancedSub => 'Equilibra ímpares/pares + soma';

  @override
  String get homeTileConservativeSub => 'Números mais sorteados';

  @override
  String get homeTileCoverageSub => 'Diversidade máxima';

  @override
  String get gamesFilterAll => 'Todos';

  @override
  String get gamesFilterUnchecked => 'Não conferidos';

  @override
  String get gamesFilterChecked => 'Conferidos';

  @override
  String get gamesTabTitle => 'Meus jogos';

  @override
  String gamesCheckedCount(int count) {
    return '$count jogos conferidos';
  }

  @override
  String get gamesCheckAll => 'Conferir tudo';

  @override
  String get gamesCheck => 'Conferir';

  @override
  String gamesRowEyebrow(String number, String strategy) {
    return 'JOGO #$number · $strategy';
  }

  @override
  String gamesEstimatedPrize(String amount) {
    return 'Prêmio estimado · $amount';
  }

  @override
  String get gamesEmptyTitle => 'Sem jogos ainda';

  @override
  String get gamesEmptySubtitle => 'Toque em Gerar para começar';

  @override
  String get statsPeriodAll => 'Tudo';

  @override
  String statsPeriodCaption(int count, int last) {
    return 'Últimos $count concursos · até #$last';
  }

  @override
  String get statsNoDataLoaded => 'Sem dados carregados';

  @override
  String get statsViewHeatmap => 'Mapa de calor';

  @override
  String get statsViewTrend => 'Tendência';

  @override
  String get statsViewFrequency => 'Frequência';

  @override
  String get statsExtremesEyebrow => 'EXTREMOS';

  @override
  String get statsTop5 => 'Top 5';

  @override
  String get statsTrendStable => 'estável';

  @override
  String get statsHeroPrefix => 'Saiu ';

  @override
  String statsHeroCount(int count, String total) {
    return '$count de $total';
  }

  @override
  String get statsHeroSuffix => ' vezes';

  @override
  String get statsFrequencyEyebrow => 'FREQUÊNCIA';

  @override
  String get statsEvolutionEyebrow => 'EVOLUÇÃO';

  @override
  String get statsRankingEyebrow => 'RANKING';

  @override
  String get genEyebrow => 'GERADOR';

  @override
  String get genTitle => 'Novo jogo';

  @override
  String get genHowManyNumbers => 'QUANTOS NÚMEROS';

  @override
  String get genStrategyEyebrow => 'ESTRATÉGIA';

  @override
  String genSpinEyebrow(int count, String strategy) {
    return '$count NÚMEROS · $strategy';
  }

  @override
  String get genFiltersEyebrow => 'FILTROS';

  @override
  String genFiltersSummary(int fixed, int excluded) {
    return '$fixed fixos · $excluded excluídos';
  }

  @override
  String get detailTicketEyebrow => 'LOTOFÁCIL · TICKET';

  @override
  String get detailOdds => 'ÍMPARES';

  @override
  String get detailEvens => 'PARES';

  @override
  String get detailSum => 'SOMA';

  @override
  String detailContestEyebrow(int number) {
    return 'CONCURSO $number';
  }

  @override
  String detailPoints(int count) {
    return '$count pontos';
  }

  @override
  String get detailYouWon => 'VOCÊ GANHOU';

  @override
  String get detailQualityEyebrow => 'EQUILÍBRIO DO JOGO';

  @override
  String get detailOddEvenDistribution => 'Distribuição ímpares/pares';

  @override
  String get detailSumInRange => 'Soma na faixa ideal';

  @override
  String get detailStatisticalAlignment => 'Alinhamento estatístico';

  @override
  String get detailPatternConformity => 'Conformidade de padrões';

  @override
  String get detailBalancedAll => 'Equilibrado em todos os critérios.';

  @override
  String detailWeakest(String criterion) {
    return 'Ponto mais fraco: $criterion.';
  }

  @override
  String get qualityExcellent => 'Excelente';

  @override
  String get qualityVeryGood => 'Muito Bom';

  @override
  String get qualityGood => 'Bom';

  @override
  String get qualityFair => 'Regular';

  @override
  String get qualityLow => 'Baixo';

  @override
  String cmpHeaderEyebrow(String number) {
    return 'COMPARAÇÃO · JOGO #$number';
  }

  @override
  String get cmpYourNumbers => 'SEUS NÚMEROS';

  @override
  String get cmpNoDraws => 'Nenhum sorteio carregado';

  @override
  String get cmpCheckConnection => 'Verifique sua conexão e tente novamente.';

  @override
  String get cmpDrawsEyebrow => 'SORTEIOS';

  @override
  String get cmpSortMostPoints => 'Mais pontos';

  @override
  String get cmpSortRecent => 'Recentes';

  @override
  String get cmpHistoricalPerformance => 'DESEMPENHO HISTÓRICO';

  @override
  String get cmpAverage => 'MÉDIA';

  @override
  String get cmpWorst => 'PIOR';

  @override
  String cmpBestContest(int number, int points) {
    return 'Melhor: concurso #$number ($points pontos)';
  }

  @override
  String get cmpPrizeTiers => 'FAIXAS PREMIADAS';

  @override
  String get cmpWinningContests => 'CONCURSOS PREMIADOS';

  @override
  String cmpCountOf(int count, int total) {
    return '$count de $total';
  }

  @override
  String get cmpTotalPrize => 'PRÊMIO TOTAL';

  @override
  String get cmpPtsUnit => 'pts';

  @override
  String get cmpNoPrize => 'Sem prêmio';

  @override
  String get splashTagline => 'SUA SORTE, CALCULADA';

  @override
  String get corrCorrelationLower => 'correlação';

  @override
  String scWinsPercent(String rate) {
    return '$rate% vitórias';
  }

  @override
  String ptsValue(String value) {
    return '$value pts';
  }

  @override
  String scWinningGamesCount(int count) {
    return '$count jogos premiados (11+ pontos)';
  }

  @override
  String get scCheckedGames => 'Jogos Conferidos';

  @override
  String get scWinningGames => 'Jogos Premiados';

  @override
  String scPointsDistEntry(int points, int count) {
    return '$points pts: ${count}x';
  }

  @override
  String exportAvailableCount(int count) {
    return '$count jogos disponíveis para exportação';
  }

  @override
  String get exportShareText => 'Meus jogos da Lotofácil';

  @override
  String get qrShareText => 'QR Code do meu jogo da Lotofácil';

  @override
  String qrShareError(String error) {
    return 'Erro ao compartilhar QR code: $error';
  }

  @override
  String get qrDialogTitle => 'QR Code do Jogo';

  @override
  String qrGameWithNumbers(int count) {
    return 'Jogo com $count números';
  }

  @override
  String gamesCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count JOGOS',
      one: '1 JOGO',
    );
    return '$_temp0';
  }

  @override
  String get gamesSortDate => 'Data';

  @override
  String get gamesSortPoints => 'Pontos';

  @override
  String get statsPatternsEyebrow => 'PADRÕES OBSERVADOS';

  @override
  String get statsDistributionTitle => 'Distribuição';

  @override
  String get statsOddEvenTitle => 'Ímpares vs pares';

  @override
  String get statsOdds => 'Ímpares';

  @override
  String get statsEvens => 'Pares';

  @override
  String get statsPerDrawAverage => 'Média por sorteio';

  @override
  String get statsSumTitle => 'Soma dos 15 números';

  @override
  String get statsMin => 'Mínima';

  @override
  String get statsAverage => 'Média';

  @override
  String get statsMax => 'Máxima';

  @override
  String statsIdealRange(int min, int max) {
    return 'Faixa ideal: $min–$max';
  }

  @override
  String get statsDecadesTitle => 'Décadas';

  @override
  String get statsPerRangeAverage => 'Média de números por faixa';

  @override
  String get detailQrCode => 'QR Code';

  @override
  String get homeSeeEverything => 'Ver tudo';

  @override
  String get moreSyncResults => 'Sincronizar resultados';

  @override
  String moreSyncDone(int contest) {
    return 'Resultados atualizados até o concurso $contest.';
  }

  @override
  String get moreDeleteAll => 'Apagar tudo';

  @override
  String get moreScanTicket => 'Ler recibo da lotérica';

  @override
  String get ticketEyebrow => 'LOTÉRICA';

  @override
  String get ticketTitle => 'Ler recibo';

  @override
  String get ticketIntroTitle => 'Importe seu jogo da lotérica';

  @override
  String get ticketIntroBody =>
      'Fotografe o recibo inteiro, com boa luz e sem dobras. O app lê o QR code e as dezenas impressas no próprio aparelho — nada é enviado para a internet. Depois é só conferir e salvar.';

  @override
  String get ticketTakePhoto => 'Fotografar recibo';

  @override
  String get ticketFromGallery => 'Escolher da galeria';

  @override
  String get ticketReading => 'Lendo recibo…';

  @override
  String get ticketNotLotofacil => 'Este recibo não é da Lotofácil.';

  @override
  String get ticketReadAnother => 'Ler outro recibo';

  @override
  String get ticketNoQr => 'QR CODE NÃO LIDO · CONCURSO NÃO IDENTIFICADO';

  @override
  String ticketContest(int contest) {
    return 'CONCURSO $contest';
  }

  @override
  String ticketContestRange(int first, int last) {
    return 'CONCURSOS $first–$last';
  }

  @override
  String get ticketReviewHint =>
      'Confira as dezenas com o recibo antes de salvar. Toque em um número para corrigir.';

  @override
  String get ticketNoNumbers =>
      'Não consegui ler as dezenas. Marque-as na grade abaixo ou tente outra foto.';

  @override
  String ticketGameLabel(String label) {
    return 'JOGO $label';
  }

  @override
  String get ticketAddGame => 'Adicionar jogo';

  @override
  String get ticketInvalidCount => 'Cada jogo precisa ter de 15 a 20 números.';

  @override
  String ticketSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Salvar $count jogos',
      one: 'Salvar jogo',
    );
    return '$_temp0';
  }

  @override
  String ticketSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jogos importados',
      one: '1 jogo importado',
    );
    return '$_temp0';
  }

  @override
  String ticketSavedChecked(int count, int contest) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jogos importados',
      one: '1 jogo importado',
    );
    return '$_temp0 e conferido(s) no concurso $contest';
  }

  @override
  String get ticketNothingNew => 'Esses jogos já estão salvos.';

  @override
  String get strategyOther => 'Outro';

  @override
  String get homeTileAggressiveSub => 'Números menos sorteados';

  @override
  String balanceBadge(int score) {
    return 'EQ$score';
  }

  @override
  String get detailBalanceNote =>
      'Mede o quanto o jogo se parece com os sorteios reais (soma, pares/ímpares, distribuição). Não muda a chance de ganhar: todas as combinações têm a mesma probabilidade.';

  @override
  String genCost(String price, int bets) {
    String _temp0 = intl.Intl.pluralLogic(
      bets,
      locale: localeName,
      other: '$bets apostas',
      one: '1 aposta',
    );
    return '$price · $_temp0';
  }

  @override
  String genOdds(String anyPrize, String fifteen) {
    return 'Prêmio: 1 em $anyPrize\n15 pontos: 1 em $fifteen';
  }

  @override
  String get wheelEyebrow => 'DESDOBRAMENTO';

  @override
  String get wheelTitle => 'Garantia de pontos';

  @override
  String get wheelEntryTitle => 'Desdobramento com garantia';

  @override
  String get wheelEntrySubtitle =>
      'Escolha 16 a 20 dezenas e garanta pontos se elas forem sorteadas';

  @override
  String get wheelPickNumbers => 'SUAS DEZENAS';

  @override
  String get wheelPickHint =>
      'Escolha de 16 a 20 dezenas para ver as garantias possíveis.';

  @override
  String get wheelGuaranteeEyebrow => 'GARANTIA';

  @override
  String wheelPoints(int points) {
    return '$points pontos';
  }

  @override
  String wheelGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jogos',
      one: '1 jogo',
    );
    return '$_temp0';
  }

  @override
  String wheelCondition(int numbers, int points) {
    return 'Se as 15 dezenas sorteadas estiverem entre as suas $numbers, pelo menos um jogo faz $points pontos.';
  }

  @override
  String wheelConditionOdds(String oneIn) {
    return 'Chance de isso acontecer em um concurso: 1 em $oneIn. Fora dessa condição não há garantia — cada jogo tem as chances normais.';
  }

  @override
  String wheelTooBig(int max) {
    return 'Grande demais para salvar (máximo $max jogos). Escolha menos dezenas ou uma garantia menor.';
  }

  @override
  String get wheelInfoBody =>
      'Um desdobramento distribui suas dezenas em vários jogos de 15 de forma que, se as 15 sorteadas estiverem todas entre as escolhidas, pelo menos um jogo atinja a pontuação garantida.\n\nA garantia é matemática e verificada para todos os sorteios possíveis — mas só vale nessa condição, que é rara (o app mostra a chance). Ele não aumenta a probabilidade de cada jogo; troca custo por cobertura organizada das suas dezenas.';

  @override
  String get poolMenuEntry => 'Montar bolão';

  @override
  String get poolEyebrow => 'BOLÃO';

  @override
  String get poolTitle => 'Dividir jogos';

  @override
  String get poolParticipants => 'PARTICIPANTES';

  @override
  String get poolPerPerson => 'CADA UM PAGA';

  @override
  String poolTotalLine(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jogos',
      one: '1 jogo',
    );
    return '$_temp0 · total $total';
  }

  @override
  String poolPrizeLine(String total, String perPerson) {
    return 'Prêmios conferidos: $total · $perPerson para cada';
  }

  @override
  String get poolGamesEyebrow => 'JOGOS DO BOLÃO';

  @override
  String get poolSelectAll => 'Selecionar todos';

  @override
  String get poolSelectNone => 'Limpar seleção';

  @override
  String get poolNoGames => 'Gere ou importe jogos para montar um bolão.';

  @override
  String get poolShare => 'Compartilhar com o grupo';

  @override
  String poolShareHeader(int count, int people) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jogos',
      one: '1 jogo',
    );
    return 'Bolão Lotofácil · $_temp0 · $people participantes';
  }

  @override
  String poolShareTotal(String total) {
    return 'Total: $total';
  }

  @override
  String poolSharePerPerson(String amount) {
    return 'Cada um: $amount';
  }

  @override
  String get spendingEyebrow => 'CONTROLE DE GASTOS';

  @override
  String get spendingTitle => 'Controle de gastos';

  @override
  String get spendingStakedThisMonth => 'apostados este mês';

  @override
  String get spendingSetLimit => 'Definir limite mensal';

  @override
  String get spendingEditLimit => 'Alterar limite mensal';

  @override
  String get spendingLimitTitle => 'Limite mensal';

  @override
  String get spendingLimitHint => 'Ex.: 100';

  @override
  String get spendingLimitRemove => 'Remover';

  @override
  String spendingLeft(String left, String limit) {
    return 'Restam $left do limite de $limit';
  }

  @override
  String spendingOverLimitShort(String over) {
    return '$over acima do seu limite';
  }

  @override
  String spendingOverLimit(String limit, String staked) {
    return 'Você passou do seu limite mensal de $limit: $staked apostados este mês.';
  }

  @override
  String get spendingHistoryEyebrow => 'POR MÊS';

  @override
  String spendingMonthLine(int count, String staked, String won) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jogos',
      one: '1 jogo',
    );
    return '$_temp0 · apostado $staked · ganho $won';
  }

  @override
  String get spendingEmpty =>
      'Nenhum jogo marcado como jogado ainda. Ative \"Joguei este jogo\" nos jogos que você apostou — os lidos de recibo entram automaticamente.';

  @override
  String get spendingResponsible =>
      'Loteria é entretenimento, não investimento: no longo prazo, o valor apostado é maior que o ganho. Jogue só o que pode perder.';

  @override
  String get detailPlayed => 'Joguei este jogo';

  @override
  String detailPlayedHint(String cost) {
    return 'Conta no controle de gastos · $cost';
  }

  @override
  String get save => 'Salvar';
}
