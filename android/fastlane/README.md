fastlane documentation
----

# Installation

Make sure you have the latest version of the Xcode command line tools installed:

```sh
xcode-select --install
```

For _fastlane_ installation instructions, see [Installing _fastlane_](https://docs.fastlane.tools/#installing-fastlane)

# Available Actions

## Android

### android internal

```sh
[bundle exec] fastlane android internal
```

Deploy to internal and closed testing (alpha) tracks on Google Play

### android promote_to_alpha

```sh
[bundle exec] fastlane android promote_to_alpha
```

Promote latest internal release to closed testing (alpha)

### android listing_images

```sh
[bundle exec] fastlane android listing_images
```

Upload fastlane/listing_images (screenshots and feature graphic) to every store listing language on Play

No build, no listing text. The languages come from Play, so a listing language is never guessed.

----

This README.md is auto-generated and will be re-generated every time [_fastlane_](https://fastlane.tools) is run.

More information about _fastlane_ can be found on [fastlane.tools](https://fastlane.tools).

The documentation of _fastlane_ can be found on [docs.fastlane.tools](https://docs.fastlane.tools).
