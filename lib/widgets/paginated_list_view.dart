import 'package:flutter/material.dart';

/// Widget de lista paginada com lazy loading
/// Carrega itens conforme o usuário rola a lista
class PaginatedListView<T> extends StatefulWidget {
  final List<T> items;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final int itemsPerPage;
  final Widget? emptyWidget;
  final Widget? loadingWidget;
  final ScrollController? scrollController;
  final EdgeInsets? padding;
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  const PaginatedListView({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.itemsPerPage = 20,
    this.emptyWidget,
    this.loadingWidget,
    this.scrollController,
    this.padding,
    this.shrinkWrap = false,
    this.physics,
  });

  @override
  State<PaginatedListView<T>> createState() => _PaginatedListViewState<T>();
}

class _PaginatedListViewState<T> extends State<PaginatedListView<T>> {
  late ScrollController _scrollController;
  int _loadedItems = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _scrollController = widget.scrollController ?? ScrollController();
    _scrollController.addListener(_onScroll);
    _loadedItems = widget.itemsPerPage;
  }

  @override
  void didUpdateWidget(PaginatedListView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items.length != widget.items.length) {
      // Reset paginação quando a lista muda
      _loadedItems = widget.itemsPerPage;
    }
  }

  @override
  void dispose() {
    if (widget.scrollController == null) {
      _scrollController.dispose();
    } else {
      _scrollController.removeListener(_onScroll);
    }
    super.dispose();
  }

  void _onScroll() {
    if (_isLoading) return;
    
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      // Carrega mais itens quando o usuário está a 80% do final
      _loadMoreItems();
    }
  }

  void _loadMoreItems() {
    if (_loadedItems >= widget.items.length) return;
    
    setState(() {
      _isLoading = true;
    });

    // Simula um pequeno delay para evitar carregamento muito rápido
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        setState(() {
          _loadedItems = (_loadedItems + widget.itemsPerPage)
              .clamp(0, widget.items.length);
          _isLoading = false;
        });
      }
    });
  }

  List<T> get _visibleItems {
    return widget.items.take(_loadedItems).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return widget.emptyWidget ?? const SizedBox.shrink();
    }

    return ListView.builder(
      controller: _scrollController,
      padding: widget.padding,
      shrinkWrap: widget.shrinkWrap,
      physics: widget.physics,
      itemCount: _visibleItems.length + (_isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _visibleItems.length) {
          // Mostra indicador de carregamento
          return widget.loadingWidget ??
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              );
        }

        final item = _visibleItems[index];
        final originalIndex = widget.items.indexOf(item);
        return widget.itemBuilder(context, item, originalIndex);
      },
    );
  }
}
