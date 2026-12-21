enum TravelerTitle { mr, ms, mrs, mstr, miss }

extension TravelerTitleExtension on TravelerTitle {
  String get label {
    switch (this) {
      case TravelerTitle.mr:
        return 'MR';
      case TravelerTitle.ms:
        return 'MS';
      case TravelerTitle.mrs:
        return 'MRS';
      case TravelerTitle.mstr:
        return 'MASTER';
      case TravelerTitle.miss:
        return 'MISS';
    }
  }
}

