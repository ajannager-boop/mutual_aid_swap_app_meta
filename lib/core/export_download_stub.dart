/// Non-web: no file download; the caller copies to the clipboard
/// instead. Returns false so the UI can fall back.
bool downloadTextFile(String filename, String contents) => false;
