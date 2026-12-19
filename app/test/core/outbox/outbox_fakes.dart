import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// One scripted answer of [FakeSessionsApi]: a status (with an optional
/// Problem `detail`), or a dropped connection when [status] is null.
class Answer {
  const Answer.status(int this.status, {this.detail, this.errors}) : gate = null;
  const Answer.network() : status = null, detail = null, errors = null, gate = null;

  /// Answers 200 once [gate] completes (holds the request "in flight").
  const Answer.held(Completer<void> this.gate) : status = 200, detail = null, errors = null;

  final int? status;
  final String? detail;
  final Map<String, List<String>>? errors;
  final Completer<void>? gate;
}

class SentPut {
  SentPut(this.path, this.body);

  final String path;
  final Map<String, Object?> body;
}

/// Fakes `PUT /api/v1/institutions/{iid}/sessions/{id}` behind a Dio adapter.
/// Answers are taken from [script] in order; once it runs out every request
/// gets 200 with the stored session.
class FakeSessionsApi implements HttpClientAdapter {
  final List<Answer> script = [];
  final List<SentPut> puts = [];

  /// Completes each time a request reaches the fake.
  final StreamController<SentPut> received = StreamController.broadcast();

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    final body = Map<String, Object?>.from(jsonDecode(jsonEncode(options.data)) as Map);
    final put = SentPut('${options.method} ${options.path}', body);
    puts.add(put);
    received.add(put);
    final answer = script.isEmpty ? const Answer.status(200) : script.removeAt(0);
    if (answer.gate != null) await answer.gate!.future;
    if (answer.status == null) {
      throw DioException.connectionError(requestOptions: options, reason: 'offline');
    }
    final status = answer.status!;
    final json = status == 200
        ? body
        : {
            'type': 'about:blank',
            'title': 'Error',
            'status': status,
            'detail': answer.detail,
            'errors': ?answer.errors,
          };
    return ResponseBody.fromString(jsonEncode(json), status, headers: {
      Headers.contentTypeHeader: ['application/json'],
    });
  }

  @override
  void close({bool force = false}) {}
}

Dio fakeDio(FakeSessionsApi api) => Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = api;

/// A timer the test fires by hand.
class FakeTimer implements Timer {
  FakeTimer(this.duration, this.callback);

  final Duration duration;
  final void Function() callback;
  bool _active = true;

  @override
  bool get isActive => _active;

  @override
  int get tick => 0;

  @override
  void cancel() => _active = false;

  void fire() {
    if (!_active) return;
    _active = false;
    callback();
  }
}

/// A hand-driven clock and timer factory.
class FakeTime {
  FakeTime(this.now);

  DateTime now;
  final List<FakeTimer> timers = [];

  DateTime call() => now;

  Timer create(Duration d, void Function() cb) {
    final t = FakeTimer(d, cb);
    timers.add(t);
    return t;
  }

  List<FakeTimer> get active => timers.where((t) => t.isActive).toList();

  void advance(Duration d) => now = now.add(d);
}
