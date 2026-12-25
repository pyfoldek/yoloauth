import 'package:flutter/services.dart' show appFlavor;

const yoloVersion = '1.2.0';
const upstreamVersion = '4.4.27';

/// The offline build has no INTERNET permission, so it hides everything that
/// needs an account.
const isOfflineBuild = appFlavor == 'offline';
