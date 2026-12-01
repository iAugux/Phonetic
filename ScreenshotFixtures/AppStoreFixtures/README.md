# App Store screenshot fixtures

These files are only read by Debug builds running in the iOS Simulator when launched with `-app-store-screenshots`. The fixture seeder writes or refreshes 14 synthetic Chinese contacts in the simulator's Contacts database, matched by their unique `example.com` emails. It never runs in Release builds or on a physical device.

The fixture launch also refreshes those reserved example contacts with pinyin, quick-search initials, and a small whitelist so the screenshots are deterministic. Capture the English set from a booted simulator with `SIMULATOR_UDID=<device-udid> SCREENSHOT_DEVICE_LABEL=<device-label> scripts/capture-app-store-screenshots.sh`. The script requires Python 3 with Pillow. Supported labels validate exact App Store dimensions: `iphone-17-pro`, `ipad-13-inch`, `duo-outer`, and `duo-inner`. For iPhone Duo, select the folded or open pose in Device Hub before each run and pass its screen ID with `SCREENSHOT_DISPLAY` (the default simulator profile uses display `1` for the outer display and `3` for the inner display). The open inner display currently captures at 2853×2007 because the app launches in landscape in that pose. The script writes six unframed, rectangular app screenshots to `fastlane/screenshots/ios/en-US/`, ignores the simulator's device mask, and rejects wrong dimensions or transparency.

The contact names, phone numbers (`202-555-01xx`), email addresses (`example.com`), employers, and job titles are fictional. The portraits are real Unsplash photos, resized and center-cropped to 180 × 180 pixels for contact thumbnails. Each source page labels its image as free to use under the Unsplash License. That license permits commercial use without attribution, but it is not a public-domain or CC0 dedication. Unsplash notes that use of a person's likeness may separately require a model release; these images are used only as fictional contact avatars in screenshots and do not imply endorsement.

## Portrait sources

| File | Photographer | Source |
| --- | --- | --- |
| `portrait-01.jpg` | Hongwei FAN | https://unsplash.com/photos/a-woman-with-long-black-hair-is-looking-away-from-the-camera-wrxw_iXaIa8 |
| `portrait-02.jpg` | Sergio Kian | https://unsplash.com/photos/a-woman-gazes-directly-into-the-camera-VtbiJKEA8L0 |
| `portrait-03.jpg` | Dynamic Wang | https://unsplash.com/photos/a-person-standing-in-front-of-a-window-wda_6NbD_VU |
| `portrait-04.jpg` | Maud Beauregard | https://unsplash.com/photos/a-woman-with-a-smile-on-her-face-opUpBPqLeYw |
| `portrait-05.jpg` | Dynamic Wang | https://unsplash.com/photos/a-woman-in-a-pink-shirt-posing-for-a-picture-_JAAQZ2wt5I |
| `portrait-06.jpg` | Su Bo | https://unsplash.com/photos/woman-in-black-long-sleeve-shirt-holding-her-face-t8tvTVwdQ54 |
| `portrait-07.jpg` | Fenghua | https://unsplash.com/photos/a-woman-in-a-black-dress-is-staring-at-the-camera-jSnwo9uuhG8 |
| `portrait-08.jpg` | Sicong Li | https://unsplash.com/photos/woman-wearing-white-sweate-07a59sBkr14 |
| `portrait-09.jpg` | Quan-You Zhang | https://unsplash.com/photos/a-woman-standing-on-a-bridge-wearing-a-scarf-ktpUhfW2e5M |
| `portrait-10.jpg` | Xu Duo | https://unsplash.com/photos/a-black-and-white-photo-of-a-woman-standing-on-a-street-pN9Z1Mx78mc |
| `portrait-11.jpg` | Anky Lau | https://unsplash.com/photos/a-man-in-a-white-shirt-looking-at-the-camera-ntLkvt6OZvQ |
| `portrait-12.jpg` | Lex Faure | https://unsplash.com/photos/rule-of-thirds-photography-of-man-u4yvBG2wU30 |
| `portrait-13.jpg` | Hongwei FAN | https://unsplash.com/photos/a-man-with-blonde-hair-wearing-a-black-jacket-Zk8jloGF3fQ |
| `portrait-14.jpg` | Hongwei FAN | https://unsplash.com/photos/a-man-with-white-hair-sitting-at-a-table-2xRcVIO5wKI |

License: https://unsplash.com/license
