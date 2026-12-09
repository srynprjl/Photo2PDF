import '../models/selected_image.dart';

/// The draft list for the browser, kept in memory for as long as the page is
/// open. A tab that is closed starts again with nothing, which is the closest
/// thing a web page can do without asking to store megabytes of photos.
class DraftStore {
  DraftStore();

  /// The one the app uses.
  static final DraftStore instance = DraftStore();

  List<SelectedImage> _photos = const <SelectedImage>[];

  Future<List<SelectedImage>> load() async =>
      List<SelectedImage>.of(_photos);

  /// Writes the list as it stands, in order. An empty list clears the draft.
  Future<void> save(List<SelectedImage> images) async {
    _photos = List<SelectedImage>.of(images);
  }

  Future<void> clear() async {
    _photos = const <SelectedImage>[];
  }
}
