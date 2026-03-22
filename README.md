# Usher

[日本語](README.ja.md) | **English**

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

## If the app won't open

On first launch, macOS will show a dialog saying **"Usher.app" cannot be opened**.

1. Click **Done** to dismiss the dialog
2. Open **System Settings** → **Privacy & Security** and scroll down
3. Click **Open Anyway** next to the message about Usher being blocked, then click **Open Anyway** in the dialog that appears

This is only required the first time you open the app.

## How It Works

Usher uses macOS Launch Services APIs directly to read and update file association settings.

- `LSCopyDefaultRoleHandlerForContentType` — reads the current default handler
- `LSCopyAllRoleHandlersForContentType` — lists available handlers
- `LSSetDefaultRoleHandlerForContentType` — sets a new default handler

## Credits

Based on file-open-with by Randy Miller, licensed under MIT.
Modified and maintained by soheik.
