import 'package:flutter/material.dart';
import '../models/wallpaper_model.dart';
import '../services/api_service.dart';
import '../services/image_downloader.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final controller = TextEditingController();
  List<Wallpaper> wallpapers = [];
  bool loading = true, showingSearchResults = false;
  String? errorMessage;

  Future<void> search() async {
    final query = controller.text.trim();
    setState(() {
      loading = true;
      errorMessage = null;
      showingSearchResults = query.isNotEmpty;
    });
    try {
      final result = query.isEmpty
          ? await ApiService().getFeaturedWallpapers()
          : await ApiService().searchWallpaper(query);
      if (mounted) setState(() => wallpapers = result);
    } catch (_) {
      if (mounted) setState(() => errorMessage = 'Could not load pictures. Please try again.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void returnHome() {
    controller.clear();
    search();
  }

  @override
  void initState() {
    super.initState();
    search();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF101014),
        appBar: AppBar(
          leading: showingSearchResults
              ? BackButton(onPressed: returnHome)
              : null,
          title: Text(showingSearchResults ? 'Search results' : 'Wallpaper App'),
        ),
        body: Column(children: [
          if (!showingSearchResults)
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Welcome 👋', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text('Discover the perfect wallpaper for your screen.', style: TextStyle(color: Colors.white70)),
                ]),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(15),
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'Search for the best HD wallpapers...',
                filled: true,
                fillColor: const Color(0xFF202027),
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                suffixIcon: IconButton(icon: const Icon(Icons.arrow_forward), onPressed: search),
              ),
              onSubmitted: (_) => search(),
            ),
          ),
          Expanded(child: content()),
        ]),
      );

  Widget content() {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (errorMessage != null) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.cloud_off, size: 48),
        Text(errorMessage!),
        FilledButton(onPressed: search, child: const Text('Try again')),
      ]));
    }
    if (!showingSearchResults) return FeaturedCollage(wallpapers: wallpapers);
    return LayoutBuilder(builder: (_, size) {
      final count = size.maxWidth >= 900 ? 5 : size.maxWidth >= 600 ? 3 : 2;
      return GridView.builder(
        padding: EdgeInsets.zero,
        itemCount: wallpapers.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: count,
          childAspectRatio: .65,
          crossAxisSpacing: 0,
          mainAxisSpacing: 0,
        ),
        itemBuilder: (_, i) => WallpaperCard(wallpaper: wallpapers[i]),
      );
    });
  }
}

class FeaturedCollage extends StatelessWidget {
  const FeaturedCollage({required this.wallpapers, super.key});
  final List<Wallpaper> wallpapers;

  @override
  Widget build(BuildContext context) {
    if (wallpapers.isEmpty) return const Center(child: Text('No pictures available'));
    return LayoutBuilder(builder: (context, size) {
      final columns = size.maxWidth >= 1100 ? 6 : size.maxWidth >= 700 ? 4 : 3;
      const rows = 3;
      final tileRatio = (size.maxWidth / columns) / (size.maxHeight / rows);

      return Stack(fit: StackFit.expand, children: [
        GridView.builder(
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: columns * rows,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            childAspectRatio: tileRatio,
            crossAxisSpacing: 0,
            mainAxisSpacing: 0,
          ),
          itemBuilder: (_, index) => _Photo(
            url: wallpapers[index % wallpapers.length].imageUrl,
          ),
        ),
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black87],
                stops: [.55, 1],
              ),
            ),
          ),
        ),
        const Positioned(
          left: 24,
          right: 24,
          bottom: 28,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Find your next wallpaper',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              Text(
                'Search above to explore and download beautiful pictures.',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
      ]);
    });
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.url});
  final String url;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => SizedBox(
          width: constraints.maxWidth,
          height: constraints.maxHeight,
          child: Image.network(
            url,
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            fit: BoxFit.cover,
            alignment: Alignment.center,
            loadingBuilder: (_, child, loading) => loading == null
                ? child
                : const ColoredBox(color: Color(0xFF292930)),
            errorBuilder: (_, __, ___) => const ColoredBox(
              color: Color(0xFF292930),
              child: Icon(Icons.broken_image),
            ),
          ),
        ),
      );
}

class WallpaperCard extends StatefulWidget {
  const WallpaperCard({required this.wallpaper, super.key});
  final Wallpaper wallpaper;
  @override
  State<WallpaperCard> createState() => _WallpaperCardState();
}

class _WallpaperCardState extends State<WallpaperCard> {
  bool hover = false, downloading = false;
  Future<void> download() async {
    if (downloading) return;
    setState(() => downloading = true);
    final done = await downloadImage(widget.wallpaper.imageUrl);
    if (!mounted) return;
    setState(() => downloading = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(done ? 'Wallpaper download started' : 'Downloading is available in the web app')));
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => hover = true),
    onExit: (_) => setState(() => hover = false),
    child: AnimatedScale(
      scale: hover ? 1.025 : 1,
      duration: const Duration(milliseconds: 200),
      child: Stack(fit: StackFit.expand, children: [
        _Photo(url: widget.wallpaper.imageUrl),
        Positioned(right: 12, bottom: 12, child: Material(
          color: Theme.of(context).colorScheme.primaryContainer,
          elevation: 6,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: IconButton(
            tooltip: 'Download wallpaper',
            onPressed: download,
            icon: downloading
                ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.download_rounded),
          ),
        )),
      ]),
    ),
  );
}
