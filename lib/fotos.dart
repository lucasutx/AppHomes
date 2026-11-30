import 'package:flutter/material.dart';
import 'widgets/widgets.dart';
import 'app_theme.dart';

class Fotos extends StatelessWidget {
  const Fotos({super.key});

  static const photos = [
    'assets/images/01.jpg',
    'assets/images/02.jpg',
    'assets/images/03.jpg',
    'assets/images/04.jpg',
    'assets/images/05.jpg',
    'assets/images/06.jpg',
    'assets/images/07.jpg',
    'assets/images/08.JPG',
    'assets/images/09.jpg',
    'assets/images/10.jpg',
    'assets/images/11.jpg',
    'assets/images/12.jpg',
    'assets/images/13.jpg',
    'assets/images/14.jpg',
    'assets/images/15.jpg',
    'assets/images/16.jpg',
    'assets/images/17.jpg',
    'assets/images/18.jpg',
    'assets/images/20.jpg',
    'assets/images/21.jpg',
    'assets/images/22.jpg',
  ];

  void _open(BuildContext context, int initialIndex) {
    showDialog(
        context: context,
        barrierColor: Colors.black.withValues(alpha: .92),
        builder: (_) => _PhotoViewer(initialIndex: initialIndex));
  }

  @override
  Widget build(BuildContext context) => AppSliverPage(
        currentIndex: 3,
        eyebrow: 'Momentos reais',
        title: 'Galeria de eventos',
        subtitle:
            'Um pouco do nosso trabalho, da preparação ao último pedaço servido.',
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(14),
            sliver: SliverLayoutBuilder(builder: (context, constraints) {
              final count = constraints.crossAxisExtent >= 1000
                  ? 5
                  : constraints.crossAxisExtent >= 700
                      ? 4
                      : constraints.crossAxisExtent >= 430
                          ? 3
                          : 2;
              return SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: count,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8),
                delegate: SliverChildBuilderDelegate(
                    (context, index) => Semantics(
                          button: true,
                          label: 'Abrir foto ${index + 1} de ${photos.length}',
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(18),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => _open(context, index),
                              child: Hero(
                                  tag: photos[index],
                                  child: Image.asset(photos[index],
                                      fit: BoxFit.cover,
                                      semanticLabel:
                                          'Evento da Home\'s Pizzaria')),
                            ),
                          ),
                        ),
                    childCount: photos.length),
              );
            }),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 30)),
        ],
      );
}

class _PhotoViewer extends StatefulWidget {
  const _PhotoViewer({required this.initialIndex});

  final int initialIndex;

  @override
  State<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<_PhotoViewer> {
  late final PageController _controller;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _controller = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: SafeArea(
          child: Stack(children: [
            PageView.builder(
              controller: _controller,
              itemCount: Fotos.photos.length,
              onPageChanged: (index) => setState(() => _currentIndex = index),
              itemBuilder: (_, index) => Center(
                child: InteractiveViewer(
                  minScale: .8,
                  maxScale: 4,
                  child: Image.asset(
                    Fotos.photos[index],
                    fit: BoxFit.contain,
                    semanticLabel:
                        'Foto ${index + 1} de ${Fotos.photos.length}',
                  ),
                ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: IconButton.filled(
                tooltip: 'Fechar foto',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.ink,
                ),
              ),
            ),
            Positioned(
              left: 10,
              top: 0,
              bottom: 0,
              child: Center(
                child: IconButton.filled(
                  tooltip: 'Foto anterior',
                  onPressed:
                      _currentIndex > 0 ? () => _goTo(_currentIndex - 1) : null,
                  icon: const Icon(Icons.chevron_left),
                ),
              ),
            ),
            Positioned(
              right: 10,
              top: 0,
              bottom: 0,
              child: Center(
                child: IconButton.filled(
                  tooltip: 'Próxima foto',
                  onPressed: _currentIndex < Fotos.photos.length - 1
                      ? () => _goTo(_currentIndex + 1)
                      : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ),
            ),
            Positioned(
              bottom: 14,
              left: 0,
              right: 0,
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    child: Text(
                      '${_currentIndex + 1} / ${Fotos.photos.length}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
          ]),
        ),
      );
}
