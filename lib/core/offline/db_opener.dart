import 'package:drift/drift.dart';

import 'db_opener_stub.dart'
    if (dart.library.io) 'db_opener_io.dart'
    if (dart.library.js_interop) 'db_opener_web.dart';

Future<QueryExecutor?> openPlatformDatabase() => openCatalystExecutor();
