enum SortOption { nameAsc, nameDesc, dateAsc, dateDesc }

extension SortOptionExtension on SortOption {
  String get label {
    switch (this) {
      case SortOption.nameAsc:
        return 'Name (A-Z)';
      case SortOption.nameDesc:
        return 'Name (Z-A)';
      case SortOption.dateAsc:
        return 'Date (Oldest First)';
      case SortOption.dateDesc:
        return 'Date (Newest First)';
    }
  }
}
