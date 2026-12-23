# glassy_ui_ios example app

Try every widget before you add it to your own app.

```sh
cd example
flutter run
```

You need an iPhone or simulator with iOS 17 or newer. Use iOS 26 or 27 to see Liquid Glass.

## What you can do in the app

- **Travel app demo:** open it from the Widgets tab to see the layout widgets working together.
- **Widgets tab:** try the `Glass…` widgets, dialogs, sheets and toasts.
- **Catalog tab:** open any of the 90 native components.
- **Code** (`</>`): see the Dart code for a component and copy it. All of it is also in [`lib/snippets.dart`](lib/snippets.dart).
- **Customize:** change the title, icon, colors, glass and font, and watch the component update live.
- **Trigger** and **Reset:** control the component from Dart.
- **Bottom panel:** see each event the component sends to Dart.

To open one component right away:

```sh
flutter run --dart-define=COMPONENT=glass-morphing
```

Looking for short examples to paste? See [example.md](example.md).
