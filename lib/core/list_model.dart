import 'package:flutter/foundation.dart';

import 'api/api_exception.dart';

abstract class ListModel<T> extends ChangeNotifier {
  List<T> items = const [];
  ApiException? error;
  bool loading = false;
  bool alive = true;
  int _latest = 0;
  Future<void> fetch(
    Future<List<T>> Function() request, {
    void Function()? onAccepted,
  }) async {
    final ticket = ++_latest;
    loading = true;
    error = null;
    changed();
    try {
      final answer = await request();
      if (alive && ticket == _latest) {
        items = List.unmodifiable(answer);
        onAccepted?.call();
      }
    } on ApiException catch (e) {
      if (alive && ticket == _latest) error = e;
    } finally {
      if (alive && ticket == _latest) {
        loading = false;
        changed();
      }
    }
  }

  void changed() {
    if (alive) notifyListeners();
  }

  @override
  void dispose() {
    alive = false;
    super.dispose();
  }
}
