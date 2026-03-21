# Usher

Usher is a macOS app for viewing and changing default file associations.
It helps you see which app is assigned to each file type and update those defaults quickly.

## Screenshot

<p align="center">
  <img src="./assets/screenshot-main.png" alt="Usher screenshot" width="750">
</p>

## Install

```bash
brew tap soheik/tap
brew install --cask usher
```

## Features
- Browse file extensions by category
- View which applications currently handle each file type
- Change the default app for a file type
- Set one app for every extension in a category with **Set all to...**
- Replace one default app with another across all associated extensions with **Replace all with...**
- Discover available apps for a wide range of file types, including developer-oriented formats
- Support for many common and developer-focused extensions, including:
  - documents
  - images
  - video
  - audio
  - archives
  - code files
  - web files
  - config files
  - data files
- Includes support for extensions such as Rust, Go, Java, C/C++, JSX, TSX, Vue, Svelte, SCSS, TOML, SQL, Terraform, and more

## How It Works

Usher uses macOS Launch Services APIs directly to read and update file association settings.

- `LSCopyDefaultRoleHandlerForContentType` — reads the current default handler
- `LSCopyAllRoleHandlersForContentType` — lists available handlers
- `LSSetDefaultRoleHandlerForContentType` — sets a new default handler

## Credits

Based on file-open-with by Randy Miller, licensed under MIT.
Modified and maintained by soheik.
