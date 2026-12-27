import 'watch.dart';

/// بيانات الساعة كما كتبها الأدمن، قبل الحفظ.
class WatchDraft {
  final String name;
  final String reference;
  final String details;
  final WatchCollection collection;
  final int priceCents;
  final String photo;

  const WatchDraft({
    required this.name,
    required this.reference,
    required this.details,
    required this.collection,
    required this.priceCents,
    required this.photo,
  });

  WatchDraft withPhoto(String photo) => WatchDraft(
        name: name,
        reference: reference,
        details: details,
        collection: collection,
        priceCents: priceCents,
        photo: photo,
      );
}

enum SaveWatchResult { ok, referenceTaken, failed }
