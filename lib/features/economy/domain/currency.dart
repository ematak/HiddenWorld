/// In-game currencies. Stored by name in the database: never rename a value,
/// only add new ones.
enum Currency {
  gold,

  /// Free hints won in chests; a hint uses one of these before gold.
  hint,
}
