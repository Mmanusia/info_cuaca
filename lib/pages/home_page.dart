import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../models/weather_model.dart';
import '../models/news_model.dart';
import '../services/weather_service.dart';
import '../services/location_service.dart';
import '../widgets/weather_card.dart';
import '../widgets/news_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late WeatherService _weatherService;
  WeatherData? _weatherData;
  List<NewsArticle> _newsList = [];
  bool _isLoadingWeather = false;
  bool _isLoadingNews = false;
  bool _isInitializing = true;
  int _currentNewsPage = 1;
  String? _errorMessage;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _weatherService = WeatherService();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
    
    // Initialize dan load data
    _initializeApp();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Initialize app: Setup Wilayah service, load cuaca & berita
  Future<void> _initializeApp() async {
    try {
      setState(() => _isInitializing = true);
      
      // 1. Initialize WilayahService (parse CSV)
      await _weatherService.initialize();
      
      // 2. Load weather & news
      if (mounted) {
        await _loadWeatherDataFromGPS();
        await _loadNewsData();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = 'Error inisialisasi: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isInitializing = false);
      }
    }
  }

  /// Load cuaca dari GPS user
  Future<void> _loadWeatherDataFromGPS() async {
    if (!mounted) return;
    
    setState(() => _isLoadingWeather = true);
    try {
      // 1. Get lokasi user
      final position = await LocationService.getCurrentPosition();
      
      // 2. Get cuaca menggunakan GPS (flow: GPS → Geocoding → CSV → BMKG)
      final weather = await _weatherService.getWeatherFromGPS(
        position.latitude,
        position.longitude,
      );
      
      if (mounted) {
        setState(() {
          _weatherData = weather;
          _errorMessage = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = 'Error mendapatkan cuaca: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingWeather = false);
      }
    }
  }

  /// Load berita
  Future<void> _loadNewsData() async {
    if (!mounted) return;
    
    setState(() => _isLoadingNews = true);
    try {
      final news = await _weatherService.getWeatherNews(page: _currentNewsPage);
      
      if (mounted) {
        setState(() => _newsList = news);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading news: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingNews = false);
      }
    }
  }

  /// Load lebih banyak berita (infinite scroll)
  Future<void> _loadMoreNews() async {
    if (_isLoadingNews) return;
    
    setState(() => _isLoadingNews = true);
    try {
      _currentNewsPage++;
      final news = await _weatherService.getWeatherNews(page: _currentNewsPage);
      
      if (mounted) {
        setState(() => _newsList.addAll(news));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingNews = false);
      }
    }
  }

  /// Listener untuk infinite scroll
  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      _loadMoreNews();
    }
  }

  /// Handler untuk membuka artikel di WebView
  void _openArticleInWebView(NewsArticle article) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ArticleWebViewPage(
          title: article.title,
          url: article.url,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Loading screen saat initialize
    if (_isInitializing) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Info Cuaca'),
          backgroundColor: Colors.blue.shade400,
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text(
                'Mempersiapkan aplikasi...',
                style: TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: const Text(
          'Info Cuaca',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.blue.shade400,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _initializeApp();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _initializeApp();
        },
        child: ListView(
          controller: _scrollController,
          children: [
            // Error message
            if (_errorMessage != null)
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  border: Border.all(color: Colors.red.shade400),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error, color: Colors.red.shade700),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(color: Colors.red.shade700),
                      ),
                    ),
                  ],
                ),
              ),

            // Weather Card
            WeatherCard(
              weather: _weatherData ?? WeatherData(
                location: '-',
                temperature: '-',
                condition: '-',
                humidity: '-',
                windSpeed: '-',
                feelsLike: '-',
                description: '-',
                iconUrl: '',
              ),
              isLoading: _isLoadingWeather,
            ),

            // Divider - Berita Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Row(
                children: [
                  const Icon(Icons.newspaper, color: Colors.blue),
                  const SizedBox(width: 8),
                  const Text(
                    'Berita Terkini',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _newsList.length.toString(),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),

            // List Berita
            if (_newsList.isEmpty && !_isLoadingNews)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(
                        Icons.newspaper_outlined,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Belum ada berita',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ..._newsList.map((article) {
                return NewsCard(
                  article: article,
                  onTap: () => _openArticleInWebView(article),
                );
              }).toList(),

            // Loading indicator untuk infinite scroll
            if (_isLoadingNews)
              const Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),

            // Bottom spacing
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

/// WebView Page untuk menampilkan artikel
class ArticleWebViewPage extends StatefulWidget {
  final String title;
  final String url;

  const ArticleWebViewPage({
    required this.title,
    required this.url,
    super.key,
  });

  @override
  State<ArticleWebViewPage> createState() => _ArticleWebViewPageState();
}

class _ArticleWebViewPageState extends State<ArticleWebViewPage> {
  late WebViewController _webViewController;

  @override
  void initState() {
    super.initState();
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        elevation: 0,
      ),
      body: WebViewWidget(controller: _webViewController),
    );
  }
}
