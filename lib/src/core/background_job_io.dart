import 'dart:isolate';

Future<T> runInBackground<T>(T Function() job) => Isolate.run(job);
