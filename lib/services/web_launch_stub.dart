/// Non-web fallback. Mobile builds don't receive room links through the
/// process URL, so there is nothing to read or clean up.
String? roomCodeFromLaunchUrl() => null;

void clearRoomQueryFromUrl() {}
