import 'dart:async';

class DbChangeNotifier {
  final StreamController<Set<String>> _controller =
      StreamController<Set<String>>.broadcast();

  Stream<Set<String>> get changes => _controller.stream;

  void notify(Set<String> tables) {
    if (_controller.isClosed) return;
    _controller.add(tables);
  }

  Future<void> dispose() => _controller.close();
}
