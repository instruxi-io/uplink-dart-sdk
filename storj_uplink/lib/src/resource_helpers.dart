import 'access.dart';
import 'project.dart';

/// Runs [body] with a parsed [Access], guaranteeing [Access.dispose] is called.
T withAccess<T>(String accessString, T Function(Access access) body) {
  final access = Access.parse(accessString);
  try {
    return body(access);
  } finally {
    access.dispose();
  }
}

/// Runs [body] with an open [Project], guaranteeing [Project.close] is called.
T withProject<T>(Access access, T Function(Project project) body) {
  final project = access.openProject();
  try {
    return body(project);
  } finally {
    project.close();
  }
}

/// Async variant of [withAccess].
Future<T> withAccessAsync<T>(
  String accessString,
  Future<T> Function(Access access) body,
) async {
  final access = Access.parse(accessString);
  try {
    return await body(access);
  } finally {
    access.dispose();
  }
}

/// Async variant of [withProject].
Future<T> withProjectAsync<T>(
  Access access,
  Future<T> Function(Project project) body,
) async {
  final project = access.openProject();
  try {
    return await body(project);
  } finally {
    project.close();
  }
}
