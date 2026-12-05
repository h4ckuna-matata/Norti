# Backend gaps (seen from the UI)

Fields the feed design uses that `ArtworkOut` / `ArtistSummary` don't have yet. The app works without them; each line says what it does meanwhile.

| Needed by UI | Today in the app | Suggested field |
|---|---|---|
| Artwork title | first line of `description` | `title: str` |
| Work type (sketch, study, ASP assignment, training piece, in progress, finished) | hashtags, if the artist adds them | `kind: enum` |
| Medium (ink, oil, gouache…) | hashtags | `medium: str` |
| Dominant color for the background | computed in the app from a 32×32 copy of the image (`lib/feed/dominant_color.dart`) | optional `dominant_color: "#RRGGBB"`, so the color shows before the image loads |
| Artist school / year line ("ASP Kraków · II rok") | `@username` | on `ArtistSummary`: `affiliation: str` |

## Assumptions to confirm

- `image_url` is always a path under `/media`, like `artworks/<hex>.jpg` (the app builds `API_BASE_URL/media/<path>`).
- `price` is in whole złoty, not grosze.
- `GET /artworks` order (newest first) is fine for the feed; the app groups works by artist in that order.

## Chat

| Needed by UI | Today in the app | Suggested field / endpoint |
|---|---|---|
| Unread badge in the inbox and on the feed's inbox icon | none | `unread_count` on `ConversationOut` + `POST /chats/{id}/read` |
| "Seen" under own messages | none | `read_at` on `MessageOut` |
| Profile pictures | initial letter (`Avatar`); `avatar_url` format is not defined | say whether `avatar_url` is a `/media` path like `image_url` |
| Typing indicator | none | a client → server event on `/chats/ws` |
