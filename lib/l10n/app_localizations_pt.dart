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
  String get fixedNumbersDescription => 'Estes números SEMPRE aparecerão nos jogos.';

  @override
  String get excludedNumbers => 'Números Excluídos';

  @override
  String get excludedNumbersDescription => 'Estes números NUNCA aparecerão nos jogos.';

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
  String get mlBased => 'Baseada em IA';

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
  String get updateStatistics => 'Atualize as estatísticas para obter o último resultado';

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
  String get howAIThinks => 'Como a IA pensa?';

  @override
  String get howAIThinksDescription => 'O modelo analisa os últimos 100 sorteios. Números que saem mais vezes recentemente ganham mais peso (Decaimento Temporal). A cada novo concurso processado, ela ajusta as probabilidades para sugerir os números mais quentes do momento.';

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
  String get considerAbbreviated => 'Isso pode ser muito! Considere usar rodízio abreviado.';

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
  String get patternsDescription => 'Esta análise identifica padrões frequentes nos resultados históricos da Lotofácil, como sequências, clusters e pares de números que aparecem juntos com frequência. Use essas informações para criar jogos mais estratégicos.';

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
  String get fullWheelTooMany => 'Rodízio completo geraria muitos jogos. Use rodízio abreviado ou selecione menos números.';

  @override
  String get fixedExcludedSame => 'Números fixos e excluídos não podem ser os mesmos';

  @override
  String get fixedExceedsQuantity => 'Quantidade de números fixos excede o tamanho do jogo';

  @override
  String get noNumbersAvailable => 'Nenhum número disponível para seleção';

  @override
  String get errorImportingJSON => 'Erro ao importar arquivo JSON';

  @override
  String get errorImportingCSV => 'Erro ao importar arquivo CSV';

  @override
  String get needHistoricalResults => 'É necessário ter resultados históricos para simulação';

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
  String get emptyStateNoGamesSubtitle => 'Use os botões acima para gerar seus jogos';

  @override
  String get emptyStateNoSearchResults => 'Nenhum jogo encontrado';

  @override
  String get emptyStateNoSearchResultsSubtitle => 'Tente ajustar os filtros ou busca';

  @override
  String get emptyStateClearFilters => 'Limpar Filtros';

  @override
  String get emptyStateNoData => 'Nenhum dado disponível';

  @override
  String get emptyStateNoDataSubtitle => 'Atualize para carregar os dados mais recentes';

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
  String get mlAnalytics => 'Machine Learning & Analytics';

  @override
  String get mlPerformance => 'Performance do ML';

  @override
  String get mlPerformanceDescription => 'Histórico e métricas de previsões';

  @override
  String get strategyComparison => 'Comparação de Estratégias';

  @override
  String get strategyComparisonDescription => 'Análise de performance por estratégia';

  @override
  String get correlationAnalysis => 'Análise de Correlação';

  @override
  String get correlationAnalysisDescription => 'Correlações entre números';

  @override
  String get patternPredictions => 'Predições de Padrões';

  @override
  String get patternPredictionsDescription => 'Padrões previstos para próximos sorteios';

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
  String get quality => 'Qualidade';

  @override
  String get showHighQualityOnly => 'Mostrar apenas jogos de alta qualidade (≥65)';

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
  String get newResultsDescription => 'Notificar quando houver novos resultados';

  @override
  String get prizeNotifications => 'Jogos Premiados';

  @override
  String get prizeNotificationsDescription => 'Notificar quando seus jogos ganharem';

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
}
