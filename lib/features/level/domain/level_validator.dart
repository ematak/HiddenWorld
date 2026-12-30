import 'level.dart';
import 'level_catalog.dart';

/// Checks level content for mistakes that JSON parsing alone cannot catch.
///
/// Returns a list of human-readable problems; an empty list means valid.
/// Content is hand-made (and partly AI-made), so these checks are what keep
/// a broken level from reaching players.
class LevelValidator {
  const LevelValidator();

  static const int supportedSchemaVersion = 1;

  /// Ids appear in URLs and database keys, so keep them to a safe slug.
  static final RegExp _idPattern = RegExp(r'^[a-z0-9_]+$');

  static final RegExp _colorPattern = RegExp(r'^#[0-9a-fA-F]{6}$');

  List<String> validateLevel(Level level) {
    final issues = <String>[];

    if (level.schemaVersion != supportedSchemaVersion) {
      issues.add(
        'schemaVersion ${level.schemaVersion} is not supported '
        '(expected $supportedSchemaVersion)',
      );
    }
    _checkId(level.id, 'level id', issues);
    _checkId(level.worldId, 'worldId', issues);
    if (level.title.trim().isEmpty) issues.add('title is empty');

    final scene = level.scene;
    if (scene.asset.trim().isEmpty) issues.add('scene.asset is empty');
    if (scene.width <= 0 || scene.height <= 0) {
      issues.add('scene size must be positive');
    }

    if (level.objects.isEmpty) issues.add('level has no hidden objects');

    final limit = level.timeLimitSeconds;
    if (limit != null && limit <= 0) {
      issues.add('timeLimitSeconds must be positive');
    }
    final story = level.story;
    if (story != null) {
      if (story.intro.trim().isEmpty) issues.add('story.intro is empty');
      if (story.outro.trim().isEmpty) issues.add('story.outro is empty');
      final optional = {
        'outroTitle': story.outroTitle,
        'era': story.era,
        'builder': story.builder,
        'teaser': story.teaser,
        'more': story.more,
      };
      for (final MapEntry(:key, :value) in optional.entries) {
        if (value?.trim().isEmpty ?? false) issues.add('story.$key is empty');
      }
    }

    final effects = level.effects;
    if (effects != null) {
      if (effects.motes < 0) issues.add('effects.motes must not be negative');
      for (final (i, glow) in effects.glows.indexed) {
        final where = 'effects.glows[$i]';
        if (!_isNormalized(glow.x) || !_isNormalized(glow.y)) {
          issues.add('$where is outside the scene');
        }
        if (glow.radius <= 0 || glow.radius > 0.5) {
          issues.add('$where radius must be in (0, 0.5]');
        }
        if (!_colorPattern.hasMatch(glow.color)) {
          issues.add('$where color "${glow.color}" is not #rrggbb');
        }
      }
    }

    final seenIds = <String>{};
    for (final object in level.objects) {
      final where = 'object "${object.id}"';
      _checkId(object.id, '$where id', issues);
      if (!seenIds.add(object.id)) issues.add('$where is duplicated');
      if (object.name.trim().isEmpty) issues.add('$where has no name');
      if (object.clue?.trim().isEmpty ?? false) {
        issues.add('$where has an empty clue');
      }
      if (object.icon?.trim().isEmpty ?? false) {
        issues.add('$where has an empty icon');
      }
      final sprite = object.sprite;
      if (sprite != null) {
        if (sprite.asset.trim().isEmpty) {
          issues.add('$where sprite has no asset');
        }
        final fits =
            sprite.width > 0 &&
            sprite.height > 0 &&
            sprite.left >= 0 &&
            sprite.top >= 0 &&
            sprite.left + sprite.width <= 1.0001 &&
            sprite.top + sprite.height <= 1.0001;
        if (!fits) issues.add('$where sprite is outside the scene');
      }
      if (object.hitArea.length < 3) {
        issues.add('$where hitArea needs at least 3 points');
      }
      for (final point in object.hitArea) {
        if (!_isNormalized(point.x) || !_isNormalized(point.y)) {
          issues.add(
            '$where hitArea point (${point.x}, ${point.y}) '
            'is outside 0..1',
          );
        }
      }
    }
    return issues;
  }

  List<String> validateCatalog(LevelCatalog catalog) {
    final issues = <String>[];
    if (catalog.worlds.isEmpty) issues.add('catalog has no worlds');

    final worldIds = <String>{};
    final levelIds = <String>{};
    for (final world in catalog.worlds) {
      _checkId(world.id, 'world id', issues);
      if (!worldIds.add(world.id)) issues.add('world "${world.id}" duplicated');
      if (world.levels.isEmpty) issues.add('world "${world.id}" has no levels');
      for (final level in world.levels) {
        _checkId(level.id, 'level id', issues);
        if (!levelIds.add(level.id)) {
          issues.add('level "${level.id}" duplicated');
        }
        if (level.asset.trim().isEmpty) {
          issues.add('level "${level.id}" has no asset');
        }
        if ((level.kind == LevelKind.differences) !=
            (level.differences != null)) {
          issues.add('level "${level.id}" has the wrong pictures');
        }
      }
    }
    return issues;
  }

  static bool _isNormalized(double value) => value >= 0 && value <= 1;

  static void _checkId(String id, String label, List<String> issues) {
    if (!_idPattern.hasMatch(id)) {
      issues.add('$label "$id" must match ${_idPattern.pattern}');
    }
  }
}
