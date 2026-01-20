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
  String get fixedNumbersDescription => 'Estos números SIEMPRE aparecerán en los juegos.';

  @override
  String get excludedNumbers => 'Números Excluidos';

  @override
  String get excludedNumbersDescription => 'Estos números NUNCA aparecerán en los juegos.';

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
  String get updateStatistics => 'Actualice las estadísticas para obtener el último resultado';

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
  String get howAIThinksDescription => 'El modelo analiza los últimos 100 sorteos. Los números que salen más veces recientemente ganan más peso (Decaimiento Temporal). Con cada nuevo concurso procesado, ajusta las probabilidades para sugerir los números más calientes del momento.';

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
  String get considerAbbreviated => '¡Esto podría ser demasiado! Considere usar rueda abreviada.';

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
  String get patternsDescription => 'Este análisis identifica patrones frecuentes en los resultados históricos de Lotofácil, como secuencias, grupos y pares de números que aparecen juntos con frecuencia. Use esta información para crear juegos más estratégicos.';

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
  String get fullWheelTooMany => 'La rueda completa generaría demasiados juegos. Use rueda abreviada o seleccione menos números.';

  @override
  String get fixedExcludedSame => 'Los números fijos y excluidos no pueden ser los mismos';

  @override
  String get fixedExceedsQuantity => 'La cantidad de números fijos excede el tamaño del juego';

  @override
  String get noNumbersAvailable => 'No hay números disponibles para selección';

  @override
  String get errorImportingJSON => 'Error al importar archivo JSON';

  @override
  String get errorImportingCSV => 'Error al importar archivo CSV';

  @override
  String get needHistoricalResults => 'Se necesitan resultados históricos para la simulación';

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
  String get emptyStateNoGamesSubtitle => 'Use los botones arriba para generar tus juegos';

  @override
  String get emptyStateNoSearchResults => 'No se encontraron juegos';

  @override
  String get emptyStateNoSearchResultsSubtitle => 'Intenta ajustar los filtros o búsqueda';

  @override
  String get emptyStateClearFilters => 'Limpiar Filtros';

  @override
  String get emptyStateNoData => 'No hay datos disponibles';

  @override
  String get emptyStateNoDataSubtitle => 'Actualiza para cargar los datos más recientes';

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
  String get strategyComparisonDescription => 'Análisis de rendimiento por estrategia';

  @override
  String get correlationAnalysis => 'Análisis de Correlación';

  @override
  String get correlationAnalysisDescription => 'Correlaciones entre números';

  @override
  String get patternPredictions => 'Predicciones de Patrones';

  @override
  String get patternPredictionsDescription => 'Patrones previstos para próximos sorteos';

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
  String get prizeNotificationsDescription => 'Notificar cuando tus juegos ganen';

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
}
