# Improvement plan

Working checklist. Tick an item only when it is finished and proven. Delete this file at the very end.

## Baseline

Run on 2026-12-26 at commit `f20eb13`, Xcode, iPhone 18 Pro simulator, iOS 27.2.

| Check | Result |
|---|---|
| Unit tests | 31 passed, 0 failed (run one class at a time) |
| UI tests | 2 passed, 0 failed |
| Xcode issues | 0 |
| SwiftLint 0.65.1, strict | 0 violations (`statement_position` and `literal_expression_end_indentation` could not run on Linux) |
| Code | 40 Swift files, 1,303 lines |
| Coverage, launch time, memory | Not measured yet |

## API facts, read from real answers on 2026-12-26

- `artworks`, `agents`, `exhibitions`, `galleries` and `places` all answer `/search`.
- The documentation says 10,000 results per search. The server refuses everything after 1,000 with status 403 and a JSON error.
- `q` next to a filter only sorts: a word that doesn't exist still returns all 62,347 public domain artworks. A `bool` query with `multi_match` filters correctly.
- `galleries/search` knows 19 of the 179 galleries. The plain `galleries` list has all of them.
- `query[term][is_public_domain]=true`, `[artist_id]` and `[gallery_id]` filter artworks.
- `exhibitions` has `artwork_ids`. Its `image_url` has no licence information.
- `agents` includes organisations (`is_artist` is false for them).
- `places` can have a negative id and repeated titles.
- The firewall blocked the desktop app's browser. Requests from the app in the simulator work: search, lists and pictures.

## Phase 1: content and name
- [x] 1. Read the API documentation and one real answer for each type
- [ ] 1. Contact address for the AIC-User-Agent header (owner)
- [ ] 1. Request from the app in the simulator succeeds
- [ ] 1. Final choice of source (owner)
- [ ] 2. Name (owner)
- [ ] 3. No Marvel names, pictures, logo or sample files left

## Phase 2: bugs
- [ ] 1. Stories search ignores the text
- [ ] 2. Sample and live search differ
- [ ] 3. Raw connection messages
- [ ] 4. Home cannot refresh
- [ ] 5. Old key in the history (see phase 6)

## Phase 3: simpler and modern code
- [ ] 1. Remove pass-through layers (show the list first)
- [ ] 2. async/await, @Observable, Swift 6 mode, iOS 17
- [ ] 3. Own image loader
- [ ] 4. Missing fields and damaged items

## Phase 4: features
- [ ] 1. Home
- [ ] 2. Search while typing
- [ ] 3. Artwork details
- [ ] 4. Links between items
- [ ] 5. Favorites
- [ ] 6. Offline use
- [ ] 7. Light and dark mode
- [ ] 8. Request limit

## Phase 5: what reviewers expect
- [ ] 1. GitHub Actions
- [ ] 2. SwiftLint at zero
- [ ] 3. UI tests with recorded answers
- [ ] 4. English and Arabic
- [ ] 5. Accessibility
- [ ] 6. Privacy manifest
- [ ] 7. iPad and landscape
- [ ] 8. Saved data
- [ ] 9. Crash reports and events
- [ ] 10. Speed

## Phase 6: README and repository
- [ ] 1. One name everywhere
- [ ] 2. Clean folder and steps for a new repository
- [ ] 3. App icon
- [ ] 4. Screenshots and video
- [ ] 5. README
- [ ] 6. Museum credit and licences
- [ ] 7. Note about AI tools
- [ ] 8. Remove the team ID
- [ ] 9. MIT licence (ask for the name)
- [ ] 10. Repository description, topics and archive note

## Phase 7: release
- [ ] TestFlight preparation

## Final
- [ ] Report table and strict review
- [ ] Delete this file
