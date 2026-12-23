# Examples

Each example is short and ready to paste. Import the package first:

```dart
import 'package:glassy_ui_ios/glassy_ui_ios.dart';
```

## 1. A complete app

Two tabs, a glass tab bar that shrinks while you scroll, and a button that shows a native message.

```dart
import 'package:glassy_ui_ios/glassy_ui_ios.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: Home()));

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassTabScaffold(
      tabs: const [
        NativeItem.symbol('Home', 'house.fill'),
        NativeItem.symbol('Profile', 'person.fill'),
      ],
      pages: [
        Center(
          child: GlassButton(
            label: 'Say hello',
            prominent: true,
            width: 200,
            onPressed: () => NativeToast.success('Hello!', context: context),
          ),
        ),
        const Center(child: Text('Profile')),
      ],
    );
  }
}
```

## 2. Ask a question

The dialog waits for the user, then gives you `true` or `false`.

```dart
final yes = await NativeDialog.confirm(
  title: 'Log out?',
  message: 'You can log back in at any time.',
  confirmLabel: 'Log out',
  destructive: true, // shows the button in red
  context: context,
);
if (yes) logOut();
```

## 3. Change a setting

Keep the value in your `State` and update it when the user taps, as with any Flutter switch.

```dart
GlassSwitch(
  label: 'Wi-Fi',
  value: wifi,
  onChanged: (on) => setState(() => wifi = on),
)
```

## 4. Put glass behind your own widget

`GlassSurface` takes the size of whatever you put inside it.

```dart
GlassSurface(
  padding: const EdgeInsets.all(20),
  onTap: openPlayer,
  child: const Text('Now playing'),
)
```

## See everything running

The example app shows every widget and all 90 native components. Tap **Code** on a component to copy its Dart code.

```sh
git clone https://github.com/rutvikpipariya/glassy_ui_ios.git
cd glassy_ui_ios/example
flutter run
```

More: [an example for every widget](https://github.com/rutvikpipariya/glassy_ui_ios/blob/main/doc/widgets.md) · [videos and screenshots](https://github.com/rutvikpipariya/glassy_ui_ios/blob/main/doc/demo.md)
