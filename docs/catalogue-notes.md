# What the live catalogue looks like, and where the app is guarded

Measured from `https://aktuel-vitrin.pages.dev/data/page.json` on 2026-12-24.

| | 2026-12-19 | 2026-12-24 |
|---|---|---|
| offers | 9,254 | **19,178** |
| stores | 20 | **30** |
| image hosts | 19 | **24** |
| category values | 59, raw Turkish | **21, canonical English slugs** |

## The taxonomy moved, and it got coarser

The site stopped publishing raw Turkish category values ("Bulaşık Makinesi",
"Buzdolabı", "Fırın") and now publishes 21 canonical slugs. The app already
knows every one of them with Arabic, Turkish and English labels, so this needed
no label work at all.

What it does mean: several small sections were folded into one. A shopper who
wants a dishwasher now opens `electronics` (354 offers) rather than a dishwasher
section, and `other` holds 2,393 offers. The largest sections today are
`personal-care` 6,105, `other` 2,393, `snacks` 1,713, `pantry` 1,302,
`home-living` 1,301.

That is a decision made on the site, not a defect in the app, and the app
follows it correctly. It is written down here because a shopper looking for one
appliance inside a broad category will report it as "the app cannot find
anything", not as a taxonomy ticket.

## The guards

| what | where | when it runs |
|---|---|---|
| image hosts | `tool/check_image_hosts.dart` in the analyze job | every push, against the live catalogue |
| store names and category labels | `tool/check_catalog_vocabulary.dart` in the analyze job | every push, against the live catalogue |
| store names and category mapping | `test/contract/store_catalog_contract_test.dart` | every push, against a **frozen** digest |

The image-host guard is live, so a new store CDN fails the build the day it
appears. The contract test reads `test/fixtures/live_snapshot_digest.json`,
which is a snapshot: it only ever reports what was true on the date stamped in
it. It went from 2026-12-19 to 2026-12-24 on 2026-12-24, and that refresh is
what surfaced ten stores the app had no name for.

The live equivalent of that check now exists (`tool/check_catalog_vocabulary.dart`,
run in the analyze job next to the host check), so a new store or a new category
fails the build the day it appears instead of on the next refresh. The frozen
digest stays as the record of what the catalogue looked like on a given date.
