import 'package:artapp/feed/feed_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('adds the media mount to a relative artwork path', () {
    expect(
      artworkImageUrl('http://artapp.local:8000/', 'artworks/image.jpg'),
      'http://artapp.local:8000/media/artworks/image.jpg',
    );
  });

  test('preserves a path that already includes the media mount', () {
    expect(
      artworkImageUrl('http://artapp.local:8000', '/media/artworks/image.jpg'),
      'http://artapp.local:8000/media/artworks/image.jpg',
    );
  });

  test('normalizes a media path without a leading slash', () {
    expect(
      artworkImageUrl('http://artapp.local:8000', 'media/artworks/image.jpg'),
      'http://artapp.local:8000/media/artworks/image.jpg',
    );
  });
}
