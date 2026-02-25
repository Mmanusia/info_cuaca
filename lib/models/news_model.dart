class NewsArticle {
  final String id;
  final String title;
  final String source;
  final String publishedDate;
  final String imageUrl;
  final String url;
  final String content;

  NewsArticle({
    required this.id,
    required this.title,
    required this.source,
    required this.publishedDate,
    required this.imageUrl,
    required this.url,
    required this.content,
  });

  factory NewsArticle.fromJson(Map<String, dynamic> json) {
    return NewsArticle(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? 'Tidak ada judul',
      source: json['source'] ?? 'Sumber tidak diketahui',
      publishedDate: json['publishedDate'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      url: json['url'] ?? '',
      content: json['content'] ?? 'Tidak ada konten',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'source': source,
      'publishedDate': publishedDate,
      'imageUrl': imageUrl,
      'url': url,
      'content': content,
    };
  }
}
