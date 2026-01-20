import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/statistics_provider.dart';
import '../theme/app_colors.dart';
import '../l10n/app_localizations.dart';
import 'main_navigation_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  String _currentStatus = '';
  double _progress = 0.0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    ));

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutBack,
    ));

    _animationController.forward();
    
    // Aguardar o primeiro frame para garantir que os inherited widgets estejam disponíveis
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeApp();
    });
  }

  Future<void> _initializeApp() async {
    if (!mounted) return;
    
    final statisticsProvider =
        Provider.of<StatisticsProvider>(context, listen: false);

    // Obter localizações uma vez no início para evitar múltiplas chamadas
    final l10n = AppLocalizations.of(context);

    try {
      // Step 1: Carregar configurações locais (GameProvider já está carregando)
      if (mounted) {
        setState(() {
          _currentStatus = l10n?.loadingLocalData ?? 'Carregando dados locais...';
          _progress = 0.2;
        });
      }

      // Aguardar o GameProvider terminar de carregar
      await Future.delayed(const Duration(milliseconds: 500));

      // Step 2: Carregar estatísticas da API
      if (mounted) {
        setState(() {
          _currentStatus = l10n?.loadingStatistics ?? 'Carregando estatísticas...';
          _progress = 0.5;
        });
      }

      // Adicionar timeout para evitar que trave indefinidamente
      try {
        await statisticsProvider.loadStatistics().timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            debugPrint('SplashScreen: Timeout ao carregar estatísticas');
          },
        );
      } catch (e, stackTrace) {
        // Log do erro mas continua a execução
        debugPrint('SplashScreen: Erro ao carregar estatísticas: $e');
        debugPrint('Stack trace: $stackTrace');
        // Continua mesmo com erro - o app pode funcionar sem dados da API
      }

      // Step 3: Finalizar carregamento
      if (mounted) {
        setState(() {
          _currentStatus = l10n?.finalizing ?? 'Finalizando...';
          _progress = 0.9;
        });
      }

      await Future.delayed(const Duration(milliseconds: 300));

      if (mounted) {
        setState(() {
          _progress = 1.0;
        });
      }

      // Aguardar um pouco antes de navegar
      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const MainNavigationScreen(),
          ),
        );
      }
    } catch (e, stackTrace) {
      // Em caso de erro crítico, ainda navega para a tela principal
      // O app pode funcionar sem dados da API
      debugPrint('SplashScreen: Erro crítico na inicialização: $e');
      debugPrint('Stack trace: $stackTrace');
      
      if (mounted) {
        setState(() {
          _currentStatus = l10n?.loadingError ?? 'Erro ao carregar. Continuando...';
          _progress = 1.0;
        });

        await Future.delayed(const Duration(milliseconds: 1000));

        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => const MainNavigationScreen(),
            ),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    AppColors.darkBackground,
                    AppColors.darkSurface,
                  ]
                : [
                    AppColors.primaryGreen,
                    AppColors.secondaryGreen,
                  ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo/Ícone do App
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.casino,
                        size: 70,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Nome do App
                    Text(
                      'LotoGenius',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppLocalizations.of(context)?.appSubtitle ??
                          'Gerador Inteligente de Jogos',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                    const SizedBox(height: 60),

                    // Indicador de Progresso
                    Container(
                      width: MediaQuery.of(context).size.width * 0.7,
                      child: Column(
                        children: [
                          // Barra de progresso
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: _progress,
                              minHeight: 6,
                              backgroundColor: Colors.white.withOpacity(0.3),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Status atual
                          Text(
                            _currentStatus,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.9),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),

                          // Percentual
                          Text(
                            '${(_progress * 100).toInt()}%',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.7),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
