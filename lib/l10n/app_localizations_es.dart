// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Lotofácil Pro';

  @override
  String get home => 'Inicio';

  @override
  String get games => 'Juegos';

  @override
  String get statistics => 'Estadísticas';

  @override
  String get more => 'Más';

  @override
  String get generateGame => 'GENERAR JUEGO';

  @override
  String get generateMultiple => 'MÚLTIPLES';

  @override
  String get generateMultipleGames => 'Generar Múltiples Juegos';

  @override
  String gamesGenerated(int count) {
    return '¡$count juegos generados con éxito!';
  }

  @override
  String get gameGenerated => '¡Juego generado con éxito!';

  @override
  String get quantity => 'Cantidad';

  @override
  String get numbers => 'números';

  @override
  String get filters => 'Filtros Avanzados';

  @override
  String get fixedNumbers => 'Números Fijos (Terco)';

  @override
  String get fixedNumbersDescription =>
      'Estos números SIEMPRE aparecerán en los juegos.';

  @override
  String get excludedNumbers => 'Números Excluidos';

  @override
  String get excludedNumbersDescription =>
      'Estos números NUNCA aparecerán en los juegos.';

  @override
  String get clearFilters => 'Limpiar Filtros';

  @override
  String get confirm => 'Confirmar';

  @override
  String adjustFilters(int needed) {
    return 'Ajuste los filtros para tener al menos $needed números disponibles';
  }

  @override
  String get strategy => 'Estrategia';

  @override
  String get conservative => 'Conservadora';

  @override
  String get balanced => 'Equilibrada';

  @override
  String get aggressive => 'Agresiva';

  @override
  String get coverage => 'Cobertura';

  @override
  String get mlBased => 'Basada en IA';

  @override
  String generatedGames(int count) {
    return 'Juegos Generados ($count)';
  }

  @override
  String get noGames => 'Aún no se han generado juegos';

  @override
  String get checkGames => 'Verificar juegos';

  @override
  String get clearChecks => 'Limpiar verificación';

  @override
  String checkWithContest(int number) {
    return 'Juegos verificados con concurso $number';
  }

  @override
  String get updateStatistics =>
      'Actualice las estadísticas para obtener el último resultado';

  @override
  String get selectContest => 'Seleccionar Concurso';

  @override
  String contest(int number) {
    return 'Concurso $number';
  }

  @override
  String get noContestsAvailable => 'No hay concursos disponibles';

  @override
  String get couldNotLoadContests => 'No se pudieron cargar los concursos';

  @override
  String get detailedStatistics => 'Estadísticas detalladas';

  @override
  String get howAIThinks => '¿Cómo piensa la IA?';

  @override
  String get howAIThinksDescription =>
      'El modelo analiza los últimos 100 sorteos. Los números que salen más veces recientemente ganan más peso (Decaimiento Temporal). Con cada nuevo concurso procesado, ajusta las probabilidades para sugerir los números más calientes del momento.';

  @override
  String get understood => 'Entendido';

  @override
  String get exportImport => 'Exportar/Importar';

  @override
  String get export => 'Exportar';

  @override
  String get import => 'Importar';

  @override
  String get exportSuccess => '¡Juegos exportados con éxito!';

  @override
  String get importSuccess => '¡Juegos importados con éxito!';

  @override
  String get exportError => 'Error al exportar juegos';

  @override
  String get importError => 'Error al importar juegos';

  @override
  String get settings => 'Configuración';

  @override
  String get appearance => 'Apariencia';

  @override
  String get lightMode => 'Modo Claro';

  @override
  String get darkMode => 'Modo Oscuro';

  @override
  String get systemMode => 'Seguir Sistema';

  @override
  String get language => 'Idioma';

  @override
  String get portuguese => 'Portugués';

  @override
  String get english => 'Inglés';

  @override
  String get spanish => 'Español';

  @override
  String get wheelGenerator => 'Generar Sistema de Rueda';

  @override
  String get abbreviatedWheel => 'Rueda Abreviada';

  @override
  String get fullWheel => 'Rueda Completa';

  @override
  String get maxGames => 'Máximo de Juegos';

  @override
  String get selectNumbers => 'Seleccione los números para la rueda';

  @override
  String get attention => '¡Atención!';

  @override
  String fullWheelWillGenerate(int count) {
    return 'La rueda completa generará $count juegos.';
  }

  @override
  String get considerAbbreviated =>
      '¡Esto podría ser demasiado! Considere usar rueda abreviada.';

  @override
  String wheelGeneratedSuccess(String type) {
    return '¡Rueda $type generada con éxito!';
  }

  @override
  String get abbreviated => 'abreviada';

  @override
  String get full => 'completa';

  @override
  String get aboutPatterns => 'Acerca de los Patrones';

  @override
  String get patternsDescription =>
      'Este análisis identifica patrones frecuentes en los resultados históricos de Lotofácil, como secuencias, grupos y pares de números que aparecen juntos con frecuencia. Use esta información para crear juegos más estratégicos.';

  @override
  String get close => 'Cerrar';

  @override
  String get information => 'Información';

  @override
  String get error => 'Error';

  @override
  String get tryAgain => 'Intentar de Nuevo';

  @override
  String get noConnection => 'Sin conexión a internet';

  @override
  String get connectionTimeout => 'Tiempo de conexión agotado';

  @override
  String get errorLoadingData => 'Error al cargar datos';

  @override
  String get anErrorOccurred => 'Ocurrió un error';

  @override
  String get duplicateGame => 'Juego duplicado. Intente de nuevo.';

  @override
  String get similarGame => 'Juego muy similar. Intente de nuevo.';

  @override
  String get insufficientNumbers => 'Números insuficientes disponibles';

  @override
  String get selectMoreNumbers => 'Seleccione más números';

  @override
  String get quantityBetween => 'La cantidad debe estar entre 15 y 20';

  @override
  String get fullWheelTooMany =>
      'La rueda completa generaría demasiados juegos. Use rueda abreviada o seleccione menos números.';

  @override
  String get fixedExcludedSame =>
      'Los números fijos y excluidos no pueden ser los mismos';

  @override
  String get fixedExceedsQuantity =>
      'La cantidad de números fijos excede el tamaño del juego';

  @override
  String get noNumbersAvailable => 'No hay números disponibles para selección';

  @override
  String get errorImportingJSON => 'Error al importar archivo JSON';

  @override
  String get errorImportingCSV => 'Error al importar archivo CSV';

  @override
  String get needHistoricalResults =>
      'Se necesitan resultados históricos para la simulación';

  @override
  String get availableNumbers => 'Números Disponibles';

  @override
  String get insufficientNumbersWarning => 'Advertencia: Números Insuficientes';

  @override
  String get available => 'Disponibles';

  @override
  String get needed => 'Necesarios';

  @override
  String attentionFilters(int available, int needed) {
    return 'Atención: Con estos filtros, solo $available números estarán disponibles, pero necesita $needed. Active otros filtros o reduzca la cantidad del juego.';
  }

  @override
  String get quantityOfNumbers => 'Cantidad de Números';

  @override
  String get generationStrategy => 'Estrategia de Generación';

  @override
  String get chooseStrategy => 'Elija cómo se seleccionarán los números';

  @override
  String get recentGames => 'Juegos Recientes';

  @override
  String get totalGames => 'Total de Juegos';

  @override
  String get wins => 'Victorias';

  @override
  String get bestScore => 'Mejor Puntuación';

  @override
  String get myGames => 'Mis Juegos';

  @override
  String get emptyStateNoGamesSubtitle =>
      'Use los botones arriba para generar tus juegos';

  @override
  String get emptyStateNoSearchResults => 'No se encontraron juegos';

  @override
  String get emptyStateNoSearchResultsSubtitle =>
      'Intenta ajustar los filtros o búsqueda';

  @override
  String get emptyStateClearFilters => 'Limpiar Filtros';

  @override
  String get emptyStateNoData => 'No hay datos disponibles';

  @override
  String get emptyStateNoDataSubtitle =>
      'Actualiza para cargar los datos más recientes';

  @override
  String get notifications => 'Notificaciones';

  @override
  String get notificationsDescription => 'Activar todas las notificaciones';

  @override
  String get contestReminders => 'Recordatorios de Sorteos';

  @override
  String get contestRemindersDescription => 'Notificar antes de los sorteos';

  @override
  String get reminderTime => 'Hora del Recordatorio';

  @override
  String get newResults => 'Nuevos Resultados';

  @override
  String get newResultsDescription => 'Notificar cuando haya nuevos resultados';

  @override
  String get prizeNotifications => 'Juegos Premiados';

  @override
  String get prizeNotificationsDescription =>
      'Notificar cuando tus juegos ganen';

  @override
  String get contestReminderTitle => 'Recordatorio de Sorteo';

  @override
  String get contestReminderBody =>
      'Hoy hay sorteo de Lotofácil. No olvides jugar.';

  @override
  String newResultTitle(int number) {
    return 'Nuevo Resultado - Sorteo $number';
  }

  @override
  String get newResultBody => 'Revisa los números sorteados';

  @override
  String get prizeTitle => '¡Felicidades! ¡Ganaste!';

  @override
  String prizeBodySingle(int matches, int contest) {
    return 'Uno de tus juegos tuvo $matches aciertos en el sorteo $contest!';
  }

  @override
  String prizeBodyMultiple(int count, int contest, int best) {
    return '$count de tus juegos tuvieron aciertos en el sorteo $contest! Mejor: $best aciertos.';
  }

  @override
  String get theme => 'Tema';

  @override
  String get selectTheme => 'Seleccionar Tema';

  @override
  String get hapticFeedback => 'Retroalimentación Háptica';

  @override
  String get hapticFeedbackDescription => 'Vibración al tocar elementos';

  @override
  String get about => 'Acerca de';

  @override
  String get appDescription => 'Generador de juegos basado en estadísticas';

  @override
  String get version => 'Versión';

  @override
  String get loading => 'Cargando...';

  @override
  String get actions => 'Acciones';

  @override
  String get settingsAndPreferences => 'Ajustes y preferencias';

  @override
  String get shareAndImportGames => 'Compartir e importar juegos';

  @override
  String get chooseContestToCheck => 'Elegir concurso para verificar juegos';

  @override
  String get mlAnalytics => 'Machine Learning & Analytics';

  @override
  String get mlPerformance => 'Rendimiento del ML';

  @override
  String get mlPerformanceDescription => 'Historial y métricas de predicciones';

  @override
  String get strategyComparison => 'Comparación de Estrategias';

  @override
  String get strategyComparisonDescription =>
      'Análisis de rendimiento por estrategia';

  @override
  String get correlationAnalysis => 'Análisis de Correlación';

  @override
  String get correlationAnalysisDescription => 'Correlaciones entre números';

  @override
  String get patternPredictions => 'Predicciones de Patrones';

  @override
  String get patternPredictionsDescription =>
      'Patrones previstos para próximos sorteos';

  @override
  String get hot => 'Calientes';

  @override
  String get cold => 'Fríos';

  @override
  String get numberThermometer => 'Termómetro de Números';

  @override
  String get intelligenceXRay => 'Rayos-X de la Inteligencia';

  @override
  String get trainingModel => 'ENTRENANDO MODELO...';

  @override
  String get modelUpdated => 'MODELO ACTUALIZADO';

  @override
  String get contestLabel => 'Concurso:';

  @override
  String get confidence => 'CONFIANZA';

  @override
  String get numberLabel => 'Número';

  @override
  String get probability => 'Prob:';

  @override
  String get processing => 'PROCESANDO...';

  @override
  String get replayLearning => 'REPRODUCIR APRENDIZAJE';

  @override
  String get sortBy => 'Ordenar por:';

  @override
  String get date => 'Fecha';

  @override
  String get points => 'Puntos';

  @override
  String get numbersLabel => 'Números';

  @override
  String get quality => 'Calidad';

  @override
  String get showHighQualityOnly => 'Mostrar solo juegos de alta calidad (≥65)';

  @override
  String get showCoverageAnalysis => 'Mostrar análisis de cobertura';

  @override
  String get searchByNumbers => 'Buscar por números...';

  @override
  String get share => 'Compartir';

  @override
  String get clear => 'Limpiar';

  @override
  String get lastResult => 'Último resultado';

  @override
  String get selectContestLabel => 'Seleccionar concurso';

  @override
  String get gamesLabel => 'juego';

  @override
  String get gamesLabelPlural => 'juegos';

  @override
  String get csvHeader => 'Juego,Números,Fecha de Creación,Puntos,Concurso';

  @override
  String get pdfTitle => 'Mis Juegos de Lotofácil';

  @override
  String get pdfTotalGames => 'Total de juegos:';

  @override
  String get pdfGeneratedBy => 'Generado por LotoGenius';

  @override
  String get pdfNumbers => 'Números';

  @override
  String get pdfContest => 'Concurso';

  @override
  String get appSubtitle => 'Generador Inteligente de Juegos';

  @override
  String get loadingLocalData => 'Cargando datos locales...';

  @override
  String get loadingStatistics => 'Cargando estadísticas...';

  @override
  String get finalizing => 'Finalizando...';

  @override
  String get loadingError => 'Error al cargar. Continuando...';

  @override
  String get toggleTheme => 'Alternar tema';

  @override
  String get updateStatisticsAPI => 'Actualizar estadísticas de la API';

  @override
  String filtersAdvancedFormat(int fixed, int excluded) {
    return 'Filtros Avanzados ($fixed Fijos, $excluded Excluidos)';
  }

  @override
  String gameCount(int count) {
    return '$count juegos';
  }

  @override
  String get shareGamesTitle => 'Mis Juegos de Lotofácil:\n\n';

  @override
  String get moreHello => '¡Hola!';

  @override
  String get moreStartFirstGame => 'EMPIEZA GENERANDO TU PRIMER JUEGO';

  @override
  String moreStatsLine(int games, int wins) {
    return '$games JUEGOS · $wins VICTORIAS';
  }

  @override
  String get morePillWins => 'Victorias';

  @override
  String get morePillGames => 'Juegos';

  @override
  String get morePillBest => 'Mejor';

  @override
  String get morePreferences => 'Preferencias';

  @override
  String get moreVibration => 'Vibración';

  @override
  String get moreGameSection => 'Juego';

  @override
  String get moreDefaultStrategy => 'Estrategia predeterminada';

  @override
  String get moreDefaultFilters => 'Filtros predeterminados';

  @override
  String moreActiveCount(int count) {
    return '$count activos';
  }

  @override
  String get moreSmartBalance => 'Equilibrio automático';

  @override
  String get moreAnalysisSection => 'Análisis';

  @override
  String get morePatternPredictions => 'Predicciones de patrones';

  @override
  String get moreDataSection => 'Datos';

  @override
  String get moreExportImport => 'Exportar / Importar juegos';

  @override
  String get moreSelectContest => 'Seleccionar concurso';

  @override
  String get moreAboutApp => 'Acerca de la app';

  @override
  String get moreRateApp => 'Califica la app';

  @override
  String get aboutVersion => 'Versión';

  @override
  String get aboutDisclaimerTitle => 'Aviso legal';

  @override
  String get aboutDisclaimerBody =>
      'LotoGenius es una aplicación independiente, sin vínculo con Caixa Econômica Federal o Lotofácil. Los juegos generados son solo para entretenimiento y análisis estadístico — no se garantizan premios. Juega con responsabilidad.';

  @override
  String get aboutPrivacyPolicy => 'Política de Privacidad';

  @override
  String get aboutOpenSourceLicenses => 'Licencias de software';

  @override
  String get shareAppMessage =>
      '¡Mira LotoGenius — generador inteligente de juegos de Lotofácil!';

  @override
  String get general => 'General';

  @override
  String get strategyEyebrow => 'ESTRATEGIA PREDETERMINADA';

  @override
  String get filtersEyebrow => 'FILTROS PREDETERMINADOS';

  @override
  String get languageEyebrow => 'IDIOMA';

  @override
  String moreFiltersSummary(int fixed, int excluded) {
    return 'Fijos: $fixed · Excluidos: $excluded';
  }

  @override
  String get moreConfigureIndividualNumbers =>
      'Configura números individuales en la pantalla Generar.';

  @override
  String get filterExcludeLow => 'Excluir números bajos (1–12)';

  @override
  String get filterExcludeHigh => 'Excluir números altos (13–25)';

  @override
  String get filterExcludeDecade1 => 'Excluir 1ª decena (1–9)';

  @override
  String get filterExcludeDecade2 => 'Excluir 2ª decena (10–19)';

  @override
  String get filterExcludeDecade3 => 'Excluir 3ª decena (20–25)';

  @override
  String filterMaxGap(int gap) {
    return 'Distancia máxima: $gap';
  }

  @override
  String get clearAllFilters => 'Limpiar todos los filtros';

  @override
  String get correlationAnalysisTitle => 'Análisis de Correlación';

  @override
  String get mlPerformanceTitle => 'Rendimiento del ML';

  @override
  String get patternPredictionsTitle => 'Predicciones de Patrones';

  @override
  String get exportImportTitle => 'Exportar/Importar Juegos';

  @override
  String get strategyComparisonTitle => 'Comparación de Estrategias';

  @override
  String get cancel => 'Cancelar';

  @override
  String get noDataAvailable => 'No hay datos disponibles';

  @override
  String get selectNumber => 'Selecciona un número';

  @override
  String get pairs => 'Pares';

  @override
  String get triplets => 'Tripletas';

  @override
  String get correlationNoSignificant =>
      'No se encontraron correlaciones significativas';

  @override
  String get correlationSignificantTitle => 'Correlaciones Significativas';

  @override
  String get correlationCorrelatedNumbers => 'Números Correlacionados';

  @override
  String get correlationNoTriplets =>
      'No se encontraron tripletas correlacionadas';

  @override
  String get correlationTopTriplets => 'Top Tripletas Correlacionadas';

  @override
  String get correlationLabel => 'Correlación';

  @override
  String get expectedLabel => 'Esperado';

  @override
  String get correlationAppearTogether =>
      'Estos números tienden a aparecer juntos';

  @override
  String get correlationRarelyTogether =>
      'Estos números raramente aparecen juntos';

  @override
  String get mlNoData => 'Sin datos de rendimiento';

  @override
  String get mlNoDataSubtitle =>
      'El historial se completará a medida que se evalúen las predicciones';

  @override
  String get mlEvaluations => 'Evaluaciones';

  @override
  String get mlAvgPrecision => 'Precisión Media';

  @override
  String get mlAvgRecall => 'Recall Media';

  @override
  String get mlBest => 'Mejor';

  @override
  String get mlWorst => 'Peor';

  @override
  String get mlEvaluationsHistory => 'Historial de Evaluaciones';

  @override
  String get mlPrecision => 'Precisión';

  @override
  String get mlRecall => 'Recall';

  @override
  String get mlDate => 'Fecha';

  @override
  String get mlHits => 'Aciertos';

  @override
  String get mlDrawnNumbers => 'Números Sorteados';

  @override
  String get mlClearHistory => 'Limpiar Historial';

  @override
  String get mlHistoryCleared => 'Historial limpiado correctamente';

  @override
  String get patternsInsufficientData => 'Datos insuficientes';

  @override
  String get patternsInsufficientDataSubtitle =>
      'Se necesitan al menos 10 resultados históricos para generar predicciones';

  @override
  String get patternsNoPredictions => 'No hay predicciones disponibles';

  @override
  String get patternsDescriptionShort =>
      'Patrones previstos para el próximo sorteo basados en análisis histórico y tendencias';

  @override
  String get patternTypeSequence => 'Secuencia';

  @override
  String get patternTypeCluster => 'Cluster';

  @override
  String get patternTypePair => 'Par';

  @override
  String get confidence2 => 'Confianza';

  @override
  String get typeLabel => 'Tipo';

  @override
  String get strategyNoData => 'No hay datos disponibles';

  @override
  String get strategyNoDataSubtitle =>
      'Genera juegos con distintas estrategias\npara ver comparaciones';

  @override
  String get strategyRanking => 'Ranking de Estrategias';

  @override
  String get strategyTotalGames => 'Total de Juegos';

  @override
  String get strategyChecked => 'Verificados';

  @override
  String get strategyWinRate => 'Tasa de Victorias';

  @override
  String get strategyAvgPoints => 'Promedio de Puntos';

  @override
  String get strategyPointDistribution => 'Distribución de Puntos';

  @override
  String get exportGames => 'Exportar Juegos';

  @override
  String get exportNoGames => 'No hay juegos para exportar';

  @override
  String get exportAsJson => 'Exportar como JSON';

  @override
  String get exportAsCsv => 'Exportar como CSV';

  @override
  String get exportAsPdf => 'Exportar como PDF';

  @override
  String get shareAsText => 'Compartir como Texto';

  @override
  String get qrCodes => 'Códigos QR';

  @override
  String get qrCodesDescription =>
      'Visualiza o comparte códigos QR de tus juegos';

  @override
  String get viewQrCodes => 'Ver Códigos QR';

  @override
  String get importGames => 'Importar Juegos';

  @override
  String get importDescription => 'Importa juegos desde un archivo JSON o CSV';

  @override
  String get selectFile => 'Seleccionar Archivo';

  @override
  String get csvExportedSuccess => 'Juegos exportados como CSV!';

  @override
  String get pdfExportedSuccess => 'PDF exportado correctamente!';

  @override
  String exportErrorPrefix(String error) {
    return 'Error al exportar: $error';
  }

  @override
  String exportPdfErrorPrefix(String error) {
    return 'Error al exportar PDF: $error';
  }

  @override
  String shareErrorPrefix(String error) {
    return 'Error al compartir: $error';
  }

  @override
  String importErrorPrefix(String error) {
    return 'Error al importar: $error';
  }

  @override
  String get qrCodesScreenTitle => 'Códigos QR de los Juegos';

  @override
  String gameNumberLabel(int index) {
    return 'Juego $index';
  }

  @override
  String get viewFullscreen => 'Ver en pantalla completa';

  @override
  String get noValidGamesInFile =>
      'No se encontraron juegos válidos en el archivo';

  @override
  String get confirmImport => 'Confirmar Importación';

  @override
  String importHowMany(int count) {
    return '¿Importar $count juegos?';
  }

  @override
  String get genFiltersTooRestrictive =>
      'Filtros demasiado restrictivos: juego generado sin cumplir todos los criterios de balance.';

  @override
  String get genCheaper => 'Más económico';

  @override
  String get genFixedTitle => 'FIJOS · Siempre salen';

  @override
  String get genFixedSubtitle => 'Toca para incluir';

  @override
  String get genExcludedTitle => 'EXCLUIDOS · Nunca salen';

  @override
  String genExcludedSubtitleMax(int max) {
    return 'Máx $max';
  }

  @override
  String get genSpin => '¡Girar!';

  @override
  String get revealCalculating => 'Calculando…';

  @override
  String revealNumbersCount(int count) {
    return '$count números';
  }

  @override
  String revealQuality(int score) {
    return 'CALIDAD $score/100';
  }

  @override
  String revealEvens(int count) {
    return 'Pares: $count';
  }

  @override
  String revealOdds(int count) {
    return 'Impares: $count';
  }

  @override
  String revealSum(int sum) {
    return 'Suma: $sum';
  }

  @override
  String get revealAgain => 'De nuevo';

  @override
  String get revealViewGames => 'Ver juegos';

  @override
  String get intelligent => 'Inteligente';

  @override
  String get gameDetailNotPrized => 'No premiado\nesta vez';

  @override
  String get compare => 'Comparar';

  @override
  String get delete => 'Eliminar';

  @override
  String get previousDraws => 'Sorteos anteriores';

  @override
  String get gamesUnchecked => 'NO VERIFICADO';

  @override
  String get statsAnalysisEyebrow => 'ANÁLISIS';

  @override
  String get statsTabTitle => 'Estadísticas';

  @override
  String get statsAll25 => 'Todos los 25 números';

  @override
  String get statsTop3 => 'Top 3 números';

  @override
  String get statsHottest => 'NÚMERO MÁS CALIENTE';

  @override
  String get deleteGameTitle => '¿Eliminar juego?';

  @override
  String get deleteGameMessage =>
      'Esta acción no se puede deshacer después de salir de esta pantalla.';

  @override
  String get deleteGameUndoLabel => 'Deshacer';

  @override
  String get deleteGameRemoved => 'Juego eliminado';

  @override
  String get shareGamesHeader => 'Mis juegos de Lotofácil:';

  @override
  String get shareGameLinePrefix => 'Juego:';

  @override
  String genPartialBatch(int count, int requested) {
    return 'Solo se pudieron generar $count de $requested juegos distintos con estos filtros.';
  }

  @override
  String get genErrorTooSimilar =>
      'No se pudo generar un juego distinto de los guardados. Ajusta los filtros o elimina juegos antiguos.';

  @override
  String get genErrorFilters =>
      'Los filtros elegidos no permiten armar un juego. Revisa fijos, excluidos y rangos.';

  @override
  String genQuantityBelowFixed(int count, int quantity) {
    return 'Tienes $count números fijos. Quita algunos para jugar con $quantity.';
  }

  @override
  String genFixedLimit(int max) {
    return 'Límite de fijos alcanzado: máximo $max para este juego.';
  }

  @override
  String genExcludedLimit(int max) {
    return 'Puedes excluir como máximo $max números en este juego.';
  }

  @override
  String get revealSpinning => '· · · GIRANDO · · ·';

  @override
  String get revealYourGame => 'TU JUEGO DE LA SUERTE';

  @override
  String revealGameOf(int index, int total) {
    return 'JUEGO $index DE $total';
  }

  @override
  String get importNothingNew =>
      'Todos los juegos del archivo ya están guardados.';

  @override
  String importSkippedDuplicates(int added, int skipped) {
    return '$added juegos importados · $skipped ya existían.';
  }

  @override
  String get qrCodeHint =>
      'Muestra o comparte este código QR: contiene los números del juego.';

  @override
  String get notificationsPermissionDenied =>
      'Notificaciones bloqueadas. Permítelas en los ajustes de Android para activarlas.';

  @override
  String get retry => 'Reintentar';

  @override
  String get statsInfoTitle => 'Cómo leer el análisis';

  @override
  String get statsInfoBody =>
      'Los números se calculan a partir de los últimos sorteos elegidos en el selector.\n\n• Calientes: números que más salieron en el período.\n• Fríos: números que menos salieron.\n• Mapa de calor: frecuencia de cada número, del azul (menos) al rojo (más).\n• Tendencia: compara la frecuencia entre períodos.\n\nLa estadística describe el pasado. Cada sorteo es independiente y todas las combinaciones tienen la misma probabilidad.';

  @override
  String get genInfoTitle => 'Cómo funciona el generador';

  @override
  String get genInfoBody =>
      '• Cantidad: jugar con más números (hasta 20) aumenta la probabilidad y también el precio de la apuesta.\n• Estrategia: define cómo se eligen los números (calientes, fríos, equilibrio, ML, cobertura o genético).\n• Los fijos siempre entran; los excluidos nunca.\n• El equilibrio inteligente (en Más) mantiene la suma, pares/impares y repeticiones dentro del patrón de los sorteos reales.\n\nNinguna estrategia aumenta la probabilidad real de acierto: solo organizan tus elecciones.';

  @override
  String get gamesDeleteAll => 'Eliminar todos los juegos';

  @override
  String get gamesDeleteAllTitle => '¿Eliminar todos los juegos?';

  @override
  String gamesDeleteAllMessage(int count) {
    return 'Se eliminarán $count juegos. Esta acción no se puede deshacer.';
  }

  @override
  String get mlAvgHits => 'Aciertos medios';

  @override
  String get mlVsChance => 'vs. azar (9/15)';

  @override
  String get statsLoading => 'Cargando sorteos…';

  @override
  String get statsNoData =>
      'No se pudieron cargar los sorteos. Verifica tu conexión.';

  @override
  String get gamesResultUnavailable =>
      'Último resultado no disponible para verificar.';

  @override
  String get navHome => 'INICIO';

  @override
  String get navGames => 'JUEGOS';

  @override
  String get navAnalysis => 'ANÁLISIS';

  @override
  String get navMore => 'MÁS';

  @override
  String get strategyMlLabel => 'ML (IA)';

  @override
  String get strategyGeneticLabel => 'Genético';

  @override
  String get strategyConservativeDesc =>
      'Prioriza los números más sorteados (calientes)';

  @override
  String get strategyBalancedDesc => 'Mezcla números calientes y fríos';

  @override
  String get strategyAggressiveDesc =>
      'Se enfoca en los números menos sorteados (fríos)';

  @override
  String get strategyCoverageDesc => 'Maximiza la diversidad entre juegos';

  @override
  String get strategyMlDesc => 'Usa machine learning para predecir números';

  @override
  String get strategyGeneticDesc =>
      'Evoluciona una población de juegos para maximizar la calidad';

  @override
  String homeLastResultEyebrow(int number, String date) {
    return 'CONCURSO $number · $date';
  }

  @override
  String get homeSeeMore => 'Ver más';

  @override
  String get homeHotColdEyebrow => 'ANÁLISIS · ÚLTIMOS 25 SORTEOS';

  @override
  String get homeHotColdTitle => 'Calientes y fríos';

  @override
  String homeYourGamesEyebrow(int count) {
    return '$count JUEGOS · DESLIZA';
  }

  @override
  String get homeYourGamesTitle => 'Tus juegos';

  @override
  String get homeSeeAll => 'Ver todos';

  @override
  String get homeStrategiesEyebrow => 'ESTRATEGIAS';

  @override
  String get homeStrategiesTitle => 'Patrones';

  @override
  String homeNextDrawEyebrow(String weekday, String date) {
    return 'PRÓXIMO SORTEO · $weekday $date';
  }

  @override
  String get homeContestTitle => 'Concurso';

  @override
  String homeContestNumber(int number) {
    return 'n.º $number';
  }

  @override
  String get homeEstimate => 'ESTIMACIÓN';

  @override
  String get homeCountdownIn => 'EN';

  @override
  String get homeStatGames => 'JUEGOS';

  @override
  String get homeStatHits => 'ACIERTOS';

  @override
  String get homeStatBest => 'MEJOR';

  @override
  String get homeCtaEyebrow => 'TRAGAMONEDAS';

  @override
  String get homeCtaLine1 => 'Generar';

  @override
  String get homeCtaLine2 => 'juego';

  @override
  String get home15Hits => '15 ACIERTOS';

  @override
  String get homePrize15 => 'PREMIO 15 PTS';

  @override
  String get homeWinnersUnknown => '— ganadores';

  @override
  String get homeAccumulated => 'Acumulado';

  @override
  String homeWinners(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ganadores',
      one: '1 ganador',
    );
    return '$_temp0';
  }

  @override
  String get hotEyebrow => 'CALIENTES';

  @override
  String get coldEyebrow => 'FRÍOS';

  @override
  String gameNumberEyebrow(String number) {
    return 'JUEGO #$number';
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
  String get homeTileConservative => 'Conservador';

  @override
  String get homeTileMl => 'ML local';

  @override
  String get homeTileBalancedSub => 'Equilibra impares/pares + suma';

  @override
  String get homeTileConservativeSub => 'Números más sorteados';

  @override
  String get homeTileMlSub => 'Red neuronal entrenada';

  @override
  String get homeTileCoverageSub => 'Diversidad máxima';

  @override
  String get gamesFilterAll => 'Todos';

  @override
  String get gamesFilterUnchecked => 'No verificados';

  @override
  String get gamesFilterChecked => 'Verificados';

  @override
  String get gamesTabTitle => 'Mis juegos';

  @override
  String gamesCheckedCount(int count) {
    return '$count juegos verificados';
  }

  @override
  String get gamesCheckAll => 'Verificar todo';

  @override
  String get gamesCheck => 'Verificar';

  @override
  String gamesRowEyebrow(String number, String strategy) {
    return 'JUEGO #$number · $strategy';
  }

  @override
  String gamesEstimatedPrize(String amount) {
    return 'Premio estimado · $amount';
  }

  @override
  String get gamesEmptyTitle => 'Aún no hay juegos';

  @override
  String get gamesEmptySubtitle => 'Toca Generar para empezar';

  @override
  String get statsPeriodAll => 'Todo';

  @override
  String statsPeriodCaption(int count, int last) {
    return 'Últimos $count concursos · hasta #$last';
  }

  @override
  String get statsNoDataLoaded => 'Sin datos cargados';

  @override
  String get statsViewHeatmap => 'Mapa de calor';

  @override
  String get statsViewTrend => 'Tendencia';

  @override
  String get statsViewFrequency => 'Frecuencia';

  @override
  String get statsExtremesEyebrow => 'EXTREMOS';

  @override
  String get statsTop5 => 'Top 5';

  @override
  String get statsTrendStable => 'estable';

  @override
  String get statsHeroPrefix => 'Salió ';

  @override
  String statsHeroCount(int count, String total) {
    return '$count de $total';
  }

  @override
  String get statsHeroSuffix => ' veces';

  @override
  String get statsFrequencyEyebrow => 'FRECUENCIA';

  @override
  String get statsEvolutionEyebrow => 'EVOLUCIÓN';

  @override
  String get statsRankingEyebrow => 'RANKING';

  @override
  String get genEyebrow => 'GENERADOR';

  @override
  String get genTitle => 'Nuevo juego';

  @override
  String get genHowManyNumbers => 'CUÁNTOS NÚMEROS';

  @override
  String get genPricier => '+ chance · + caro';

  @override
  String get genStrategyEyebrow => 'ESTRATEGIA';

  @override
  String genSpinEyebrow(int count, String strategy) {
    return '$count NÚMEROS · $strategy';
  }

  @override
  String get genFiltersEyebrow => 'FILTROS';

  @override
  String genFiltersSummary(int fixed, int excluded) {
    return '$fixed fijos · $excluded excluidos';
  }

  @override
  String get detailTicketEyebrow => 'LOTOFÁCIL · BOLETO';

  @override
  String get detailOdds => 'IMPARES';

  @override
  String get detailEvens => 'PARES';

  @override
  String get detailSum => 'SUMA';

  @override
  String detailContestEyebrow(int number) {
    return 'CONCURSO $number';
  }

  @override
  String detailPoints(int count) {
    return '$count puntos';
  }

  @override
  String get detailYouWon => 'GANASTE';

  @override
  String get detailQualityEyebrow => 'CALIDAD DEL JUEGO';

  @override
  String get detailOddEvenDistribution => 'Distribución impares/pares';

  @override
  String get detailSumInRange => 'Suma en el rango ideal';

  @override
  String get detailStatisticalAlignment => 'Alineación estadística';

  @override
  String get detailPatternConformity => 'Conformidad con patrones';

  @override
  String get detailBalancedAll => 'Equilibrado en todos los criterios.';

  @override
  String detailWeakest(String criterion) {
    return 'Punto más débil: $criterion.';
  }

  @override
  String get qualityExcellent => 'Excelente';

  @override
  String get qualityVeryGood => 'Muy Bueno';

  @override
  String get qualityGood => 'Bueno';

  @override
  String get qualityFair => 'Regular';

  @override
  String get qualityLow => 'Bajo';

  @override
  String cmpHeaderEyebrow(String number) {
    return 'COMPARACIÓN · JUEGO #$number';
  }

  @override
  String get cmpYourNumbers => 'TUS NÚMEROS';

  @override
  String get cmpNoDraws => 'Ningún sorteo cargado';

  @override
  String get cmpCheckConnection => 'Verifica tu conexión e inténtalo de nuevo.';

  @override
  String get cmpDrawsEyebrow => 'SORTEOS';

  @override
  String get cmpSortMostPoints => 'Más puntos';

  @override
  String get cmpSortRecent => 'Recientes';

  @override
  String get cmpHistoricalPerformance => 'DESEMPEÑO HISTÓRICO';

  @override
  String get cmpAverage => 'PROMEDIO';

  @override
  String get cmpWorst => 'PEOR';

  @override
  String cmpBestContest(int number, int points) {
    return 'Mejor: concurso #$number ($points puntos)';
  }

  @override
  String get cmpPrizeTiers => 'CATEGORÍAS PREMIADAS';

  @override
  String get cmpWinningContests => 'CONCURSOS PREMIADOS';

  @override
  String cmpCountOf(int count, int total) {
    return '$count de $total';
  }

  @override
  String get cmpTotalPrize => 'PREMIO TOTAL';

  @override
  String get cmpPtsUnit => 'pts';

  @override
  String get cmpNoPrize => 'Sin premio';

  @override
  String get splashTagline => 'TU SUERTE, CALCULADA';

  @override
  String mlLoadError(String error) {
    return 'Error al cargar datos: $error';
  }

  @override
  String get mlBestWorstPrecision => 'Mejor/Peor Precisión';

  @override
  String mlMoreEvaluations(int count) {
    return '... y $count evaluaciones más';
  }

  @override
  String mlHitsOf15(int count) {
    return '$count/15 aciertos';
  }

  @override
  String get mlTop15Predicted => 'Top 15 Previstos';

  @override
  String get mlClearHistoryConfirm =>
      '¿Seguro que deseas borrar todo el historial de rendimiento?';

  @override
  String patternsTopN(int count) {
    return 'Top $count Predicciones';
  }

  @override
  String get patternsPredictedNumbers => 'Números Previstos';

  @override
  String get patternsReason => 'Razón';

  @override
  String patternReasonSequence(int count) {
    return 'Secuencia frecuente (${count}x) con números en alza';
  }

  @override
  String patternReasonCluster(int count) {
    return 'Cluster frecuente (${count}x) con números en alza';
  }

  @override
  String patternReasonPair(int count) {
    return 'Par frecuente (${count}x) con números en alza';
  }

  @override
  String get corrLoadStatsHint =>
      'Carga las estadísticas para ver\nanálisis de correlación';

  @override
  String get corrAntiCorrelated => 'Números Anticorrelacionados';

  @override
  String corrNoneForNumber(int number) {
    return 'No se encontró ninguna correlación significativa\npara el número $number';
  }

  @override
  String corrCorrelationValue(String value) {
    return 'Correlación: $value%';
  }

  @override
  String corrCoOccurrencesValue(int count) {
    return 'Coocurrencias: ${count}x';
  }

  @override
  String get corrCorrelationLower => 'correlación';

  @override
  String get corrCoOccurrences => 'Coocurrencias';

  @override
  String scWinsPercent(String rate) {
    return '$rate% victorias';
  }

  @override
  String ptsValue(String value) {
    return '$value pts';
  }

  @override
  String scWinningGamesCount(int count) {
    return '$count juegos premiados (11+ puntos)';
  }

  @override
  String get scCheckedGames => 'Juegos Verificados';

  @override
  String get scWinningGames => 'Juegos Premiados';

  @override
  String scPointsDistEntry(int points, int count) {
    return '$points pts: ${count}x';
  }

  @override
  String exportAvailableCount(int count) {
    return '$count juegos disponibles para exportar';
  }

  @override
  String get exportShareText => 'Mis juegos de Lotofácil';

  @override
  String get qrShareText => 'Código QR de mi juego de Lotofácil';

  @override
  String qrShareError(String error) {
    return 'Error al compartir el código QR: $error';
  }

  @override
  String get qrDialogTitle => 'Código QR del Juego';

  @override
  String qrGameWithNumbers(int count) {
    return 'Juego con $count números';
  }

  @override
  String gamesCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count JUEGOS',
      one: '1 JUEGO',
    );
    return '$_temp0';
  }

  @override
  String get gamesSortDate => 'Fecha';

  @override
  String get gamesSortPoints => 'Puntos';

  @override
  String get statsPatternsEyebrow => 'PATRONES OBSERVADOS';

  @override
  String get statsDistributionTitle => 'Distribución';

  @override
  String get statsOddEvenTitle => 'Impares vs pares';

  @override
  String get statsOdds => 'Impares';

  @override
  String get statsEvens => 'Pares';

  @override
  String get statsPerDrawAverage => 'Promedio por sorteo';

  @override
  String get statsSumTitle => 'Suma de los 15 números';

  @override
  String get statsMin => 'Mínima';

  @override
  String get statsAverage => 'Media';

  @override
  String get statsMax => 'Máxima';

  @override
  String statsIdealRange(int min, int max) {
    return 'Rango ideal: $min–$max';
  }

  @override
  String get statsDecadesTitle => 'Décadas';

  @override
  String get statsPerRangeAverage => 'Promedio de números por rango';

  @override
  String get detailQrCode => 'Código QR';

  @override
  String get homeSeeEverything => 'Ver todo';

  @override
  String get moreSyncResults => 'Sincronizar resultados';

  @override
  String moreSyncDone(int contest) {
    return 'Resultados actualizados hasta el sorteo $contest.';
  }

  @override
  String get moreDeleteAll => 'Borrar todo';

  @override
  String get moreScanTicket => 'Leer recibo de la lotería';

  @override
  String get ticketEyebrow => 'LOTERÍA';

  @override
  String get ticketTitle => 'Leer recibo';

  @override
  String get ticketIntroTitle => 'Importa tu juego de la lotería';

  @override
  String get ticketIntroBody =>
      'Fotografía el recibo completo, con buena luz y sin dobleces. La app lee el código QR y los números impresos en el propio dispositivo: no se envía nada a internet. Luego solo revisa y guarda.';

  @override
  String get ticketTakePhoto => 'Fotografiar recibo';

  @override
  String get ticketFromGallery => 'Elegir de la galería';

  @override
  String get ticketReading => 'Leyendo recibo…';

  @override
  String get ticketNotLotofacil => 'Este recibo no es de Lotofácil.';

  @override
  String get ticketReadAnother => 'Leer otro recibo';

  @override
  String get ticketNoQr => 'QR NO LEÍDO · SORTEO NO IDENTIFICADO';

  @override
  String ticketContest(int contest) {
    return 'SORTEO $contest';
  }

  @override
  String ticketContestRange(int first, int last) {
    return 'SORTEOS $first–$last';
  }

  @override
  String get ticketReviewHint =>
      'Compara los números con el recibo antes de guardar. Toca un número para corregirlo.';

  @override
  String get ticketNoNumbers =>
      'No pude leer los números. Márcalos en la cuadrícula o prueba con otra foto.';

  @override
  String ticketGameLabel(String label) {
    return 'JUEGO $label';
  }

  @override
  String get ticketAddGame => 'Añadir juego';

  @override
  String get ticketInvalidCount => 'Cada juego necesita de 15 a 20 números.';

  @override
  String ticketSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Guardar $count juegos',
      one: 'Guardar juego',
    );
    return '$_temp0';
  }

  @override
  String ticketSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count juegos importados',
      one: '1 juego importado',
    );
    return '$_temp0';
  }

  @override
  String ticketSavedChecked(int count, int contest) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count juegos importados',
      one: '1 juego importado',
    );
    return '$_temp0 y verificado(s) en el sorteo $contest';
  }

  @override
  String get ticketNothingNew => 'Estos juegos ya están guardados.';
}
